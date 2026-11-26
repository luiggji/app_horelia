-- Spec 005 (agenda and booking), migration M11: the scheduled jobs of the
-- agenda (data-model.md, "Tarefas agendadas"): deliver the notices due and
-- wake the Edge Function, the waitlist round, the automatic close with the
-- 21h summary to the salon (Q4), and the clean-up of the deliveries after
-- 90 days. Each one takes its own advisory lock and leaves if another run is
-- still going. FR-048, FR-054, SC-006; research R9, R14.

-- ---------------------------------------------------------------------------
-- Automatic close (Q4, research R9)
-- ---------------------------------------------------------------------------

-- Completed by the system what is still open and whose end fell on a local
-- day that ended a whole day ago (it closes at the midnight that starts the
-- second day after the end, in the time zone of the salon; a time that ends
-- after midnight counts by the day it ends). At 21h of each salon, the
-- notice of what was left open. Returns how many were closed.
create function private.auto_close_appointments(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row record;
  v_count int := 0;
  v_salon record;
begin
  perform private.set_audit_context('system');
  for v_row in
    select a.id
    from public.appointments a
    join public.establishments e on e.id = a.establishment_id
    where a.status in ('confirmed', 'attendance_confirmed')
      and a.ends_at < p_now
      and private.local_date(a.ends_at - interval '1 microsecond', e.timezone) + 2 <= private.local_date(p_now, e.timezone)
      and e.status <> 'closed'
    for update of a skip locked
  loop
    update public.appointments
    set status = 'completed', closed_automatically = true, closed_at = p_now, closed_by = null
    where id = v_row.id;
    v_count := v_count + 1;
  end loop;

  -- 21h in the salon: what is still open, and when it closes by itself.
  for v_salon in
    select e.id, e.timezone, count(*) as n,
      array_agg(distinct private.local_date(a.ends_at - interval '1 microsecond', e.timezone)) as days
    from public.establishments e
    join public.appointments a on a.establishment_id = e.id
    where e.status = 'approved'
      and extract(hour from p_now at time zone e.timezone) = 21
      and a.status in ('confirmed', 'attendance_confirmed')
      and a.ends_at <= p_now
    group by e.id, e.timezone
  loop
    perform private.notify(
      'establishment_unclosed_summary', v_salon.id, null, null, null, p_now,
      jsonb_build_object(
        'count', v_salon.n,
        'days_label', (select string_agg(private.format_local_day(d), ', ' order by d) from unnest(v_salon.days) as d),
        'auto_close_label', (select private.format_local_day(min(d) + 1) from unnest(v_salon.days) as d)
      ),
      'unclosed:' || v_salon.id || ':' || private.local_date(p_now, v_salon.timezone),
      p_now
    );
  end loop;
  perform private.clear_audit_context();
  return v_count;
end;
$$;

-- ---------------------------------------------------------------------------
-- Deliveries kept for 90 days (CHK036)
-- ---------------------------------------------------------------------------

create function private.purge_notification_deliveries(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  delete from public.notification_deliveries where created_at < p_now - interval '90 days';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- The notices: a read one and a cancelled one go after 90 days (the spec
-- gives no period; the same as the deliveries), and a notice of the salon
-- 90 days after its delivery. Unread notices of a client stay, and so do
-- the scheduled ones. Their deliveries go with them.
create function private.purge_old_notifications(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  delete from public.notifications n
  where (n.status = 'delivered' and n.read_at < p_now - interval '90 days')
     -- The notices of the salon have no reading in the API: by delivery.
     or (n.status = 'delivered' and n.audience = 'establishment' and n.delivered_at < p_now - interval '90 days')
     or (n.status = 'cancelled' and n.updated_at < p_now - interval '90 days');
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- Waitlist entries of a past day stay 'active' (expired is computed from the
-- day). 90 days after their day they go; an offer that pointed to one reads
-- as expired, and an appointment that named one keeps no link to it.
create function private.purge_stale_waitlist_entries(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ids uuid[];
begin
  select coalesce(array_agg(w.id), '{}') into v_ids
  from public.waitlist_entries w
  join public.establishments e on e.id = w.establishment_id
  where w.status = 'active' and w.local_date < private.local_date(p_now, e.timezone) - 90;
  update public.notifications set waitlist_entry_id = null where waitlist_entry_id = any (v_ids);
  -- An appointment keeps its history, without the link to the entry.
  perform private.set_audit_context('system');
  update public.appointments set waitlist_entry_id = null where waitlist_entry_id = any (v_ids);
  perform private.clear_audit_context();
  delete from public.waitlist_entries where id = any (v_ids);
  return cardinality(v_ids);
end;
$$;

-- ---------------------------------------------------------------------------
-- Deliveries left in 'sending' (the function died between the claim and the
-- finish): back to the queue after 15 minutes, as one attempt. The
-- idempotency key of the provider is the delivery id, so a sending that did
-- go out is not sent twice; on the sixth attempt it ends as failed.
-- ---------------------------------------------------------------------------

create function private.reap_stuck_deliveries(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  update public.notification_deliveries d
  set attempts = d.attempts + 1,
    last_error_code = 'stuck_sending',
    status = case when d.attempts + 1 >= 6 then 'failed'::public.delivery_status else 'queued'::public.delivery_status end,
    next_attempt_at = p_now
  where d.status = 'sending' and d.updated_at < p_now - interval '15 minutes';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- ---------------------------------------------------------------------------
-- The jobs: one advisory lock each, so two runs never overlap
-- ---------------------------------------------------------------------------

create function private.job_lock(p_name text)
returns boolean
language sql
security definer
set search_path = ''
as $$
  select pg_try_advisory_xact_lock(hashtextextended('agenda:job:' || p_name, 0));
$$;

create function private.run_agenda_job(p_name text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.job_lock(p_name) then
    return 'skipped: still running';
  end if;
  case p_name
    when 'deliver-notifications' then
      perform private.reap_stuck_deliveries(now());
      perform private.deliver_due_notifications(now());
      perform private.kick_notification_dispatch();
    when 'waitlist-openings' then
      perform private.process_agenda_openings(now());
    when 'auto-close' then
      perform private.auto_close_appointments(now());
    when 'purge-deliveries' then
      -- Each purge on its own: one that fails is logged (its code only) and
      -- the others still run.
      begin
        perform private.purge_notification_deliveries(now());
      exception when others then
        raise warning 'agenda job purge-deliveries: deliveries failed with %', sqlstate;
      end;
      begin
        perform private.purge_old_notifications(now());
      exception when others then
        raise warning 'agenda job purge-deliveries: notifications failed with %', sqlstate;
      end;
      begin
        perform private.purge_stale_waitlist_entries(now());
      exception when others then
        raise warning 'agenda job purge-deliveries: waitlist failed with %', sqlstate;
      end;
    else
      raise exception 'unknown_job';
  end case;
  return 'done';
end;
$$;

select cron.schedule('agenda-deliver-notifications', '* * * * *', $$select private.run_agenda_job('deliver-notifications')$$);
select cron.schedule('agenda-waitlist-openings', '* * * * *', $$select private.run_agenda_job('waitlist-openings')$$);
select cron.schedule('agenda-auto-close', '7 * * * *', $$select private.run_agenda_job('auto-close')$$);
select cron.schedule('agenda-purge-deliveries', '23 4 * * *', $$select private.run_agenda_job('purge-deliveries')$$);

-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M7: the trial and the summary (data-model.md, "Teste e
-- plano (migration 7)"; research R12). The 30 days of trial start on the
-- first approval, on the day of the salon; Horélia activates the plan or
-- extends the trial, with a reason; Horélia's inbox hears 7 days before the
-- end and the day after, once each; nothing stops at the end (FR-033). The
-- owner (and the admin) read the summary of the month. The trial has no
-- limit of professionals (owner, 07/12/2026): the limit of the plan holds
-- before the trial (spec 004), after it and once the plan is activated.
-- FR-021, FR-031 to FR-034.

alter table public.subscriptions
  add column trial_starts_on date,
  add column trial_ends_on date,
  add column activated_at timestamptz;
alter table public.subscriptions add constraint subscriptions_trial_pair
  check ((trial_starts_on is null) = (trial_ends_on is null) and (trial_ends_on is null or trial_ends_on > trial_starts_on));

-- ---------------------------------------------------------------------------
-- The trial starts on the first approval (choice 5): the day of the salon,
-- once; an approval after a suspension does not start it again.
-- ---------------------------------------------------------------------------

create function private.start_trial_on_approval()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_subscription public.subscriptions;
  v_today date := private.local_date(now(), new.timezone);
begin
  if new.status <> 'approved' or old.status <> 'pending_review' then
    return null;
  end if;
  select * into v_subscription from public.subscriptions s where s.establishment_id = new.id for update;
  if v_subscription.id is null then
    -- The salon with no plan yet gets the plan of the start (Botão),
    -- assigned by who approves.
    if v_actor is null then
      return null;
    end if;
    insert into public.subscriptions (establishment_id, plan_id, assigned_by)
    select new.id, p.id, v_actor from public.plans p where p.code = 'botao'
    returning * into v_subscription;
  end if;
  if v_subscription.trial_starts_on is not null or v_subscription.activated_at is not null then
    return null;
  end if;
  update public.subscriptions
  set trial_starts_on = v_today, trial_ends_on = v_today + 30
  where id = v_subscription.id;
  perform private.write_audit(
    new.id, 'subscription.trial_started', 'subscriptions', v_subscription.id, null,
    jsonb_build_object('trial_starts_on', v_today, 'trial_ends_on', v_today + 30)
  );
  return null;
end;
$$;

create trigger establishments_start_trial
  after update of status on public.establishments
  for each row execute function private.start_trial_on_approval();

-- approve_establishment: recreated from M4 with the end of the trial in the
-- e-mail of the approval (testdata/README.md of spec 010).
create or replace function public.approve_establishment(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.admin_change_status(p_establishment_id, 'pending_review', 'approved', null, false, true);
  perform private.enqueue_review_email(
    p_establishment_id, 'establishment_approved',
    jsonb_build_object('trial_ends_on', (
      select s.trial_ends_on from public.subscriptions s where s.establishment_id = p_establishment_id
    ))
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- No limit of the plan while the trial runs (owner, 07/12/2026). Recreated
-- from spec 004.
-- ---------------------------------------------------------------------------

create or replace function private.enforce_staff_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_plan public.plans;
begin
  if not new.active or (tg_op = 'UPDATE' and old.active) then
    return new;
  end if;
  perform 1 from public.establishments e where e.id = new.establishment_id for update;
  -- Spec 010 (owner, 07/12/2026): no limit while the trial runs.
  if exists (
    select 1 from public.subscriptions s
    join public.establishments e on e.id = s.establishment_id
    where s.establishment_id = new.establishment_id and s.activated_at is null
      and private.local_date(now(), e.timezone) between s.trial_starts_on and s.trial_ends_on
  ) then
    return new;
  end if;
  v_plan := private.establishment_plan(new.establishment_id);
  if v_plan.max_active_staff is not null and (
    select count(*) from public.staff_members s
    where s.establishment_id = new.establishment_id and s.active and s.id <> new.id
  ) >= v_plan.max_active_staff then
    raise exception 'staff_limit_reached' using detail = coalesce(private.next_plan_code(v_plan), '');
  end if;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- The admin activates the plan or extends the trial (FR-032)
-- ---------------------------------------------------------------------------

create function public.admin_activate_plan(p_establishment_id uuid, p_plan_code text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin uuid := (select auth.uid());
  v_plan uuid;
  v_subscription uuid;
begin
  perform private.require_platform_admin();
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select p.id into v_plan from public.plans p where p.code = p_plan_code and p.active;
  if v_plan is null then
    raise exception 'plan_not_found';
  end if;
  perform private.set_audit_context('platform_admin');
  insert into public.subscriptions (establishment_id, plan_id, assigned_by, activated_at)
  values (p_establishment_id, v_plan, v_admin, now())
  on conflict (establishment_id) do update
    set plan_id = excluded.plan_id, assigned_by = excluded.assigned_by,
      activated_at = coalesce(public.subscriptions.activated_at, excluded.activated_at)
  returning id into v_subscription;
  perform private.write_audit(
    p_establishment_id, 'subscription.activated', 'subscriptions', v_subscription, null,
    jsonb_build_object('plan', p_plan_code)
  );
  perform private.clear_audit_context();
end;
$$;

create function public.admin_extend_trial(p_establishment_id uuid, p_days int, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_subscription public.subscriptions;
begin
  perform private.require_platform_admin();
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required';
  end if;
  if p_days is null or p_days not between 1 and 90 then
    raise exception 'invalid_request';
  end if;
  select * into v_subscription from public.subscriptions s where s.establishment_id = p_establishment_id for update;
  -- Only a trial that started and was not turned into a plan.
  if v_subscription.trial_ends_on is null or v_subscription.activated_at is not null then
    raise exception 'invalid_status_transition';
  end if;
  perform private.set_audit_context('platform_admin', btrim(p_reason));
  update public.subscriptions set trial_ends_on = trial_ends_on + p_days where id = v_subscription.id;
  perform private.write_audit(
    p_establishment_id, 'subscription.trial_extended', 'subscriptions', v_subscription.id,
    jsonb_build_object('trial_ends_on', v_subscription.trial_ends_on),
    jsonb_build_object('trial_ends_on', v_subscription.trial_ends_on + p_days)
  );
  perform private.clear_audit_context();
end;
$$;

-- ---------------------------------------------------------------------------
-- The summary (FR-031, FR-034): the plan, the active professionals, the
-- trial and the numbers of the month (a rate is null with no attendance
-- finished). The owner and the admin only.
-- ---------------------------------------------------------------------------

create function public.get_salon_summary(p_establishment_id uuid, p_year int, p_month int)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_plan public.plans;
  v_subscription public.subscriptions;
  v_active int;
  v_today date;
begin
  if not private.is_platform_admin() and private.salon_door(p_establishment_id) is distinct from 'owner' then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_month is null or p_month not between 1 and 12 or p_year is null or p_year not between 2000 and 2200 then
    raise exception 'invalid_month';
  end if;
  v_plan := private.establishment_plan(p_establishment_id);
  select * into v_subscription from public.subscriptions s where s.establishment_id = p_establishment_id;
  select count(*)::int into v_active from public.staff_members s where s.establishment_id = p_establishment_id and s.active;
  select private.local_date(now(), e.timezone) into v_today from public.establishments e where e.id = p_establishment_id;
  return jsonb_build_object(
    'plan', jsonb_build_object('code', v_plan.code, 'name', v_plan.name, 'max_active_staff', v_plan.max_active_staff),
    'active_staff', v_active,
    'over_limit', v_plan.max_active_staff is not null and v_active > v_plan.max_active_staff,
    'trial', jsonb_build_object(
      'starts_on', v_subscription.trial_starts_on,
      'ends_on', v_subscription.trial_ends_on,
      'activated', v_subscription.activated_at is not null,
      'days_left', case when v_subscription.trial_ends_on is not null and v_subscription.activated_at is null
        then greatest(v_subscription.trial_ends_on - v_today, 0) end,
      'ending_soon', v_subscription.trial_ends_on is not null and v_subscription.activated_at is null
        and v_subscription.trial_ends_on - v_today between 0 and 7,
      'ended', v_subscription.trial_ends_on is not null and v_subscription.activated_at is null
        and v_today > v_subscription.trial_ends_on
    ),
    'metrics', private.attendance_metrics(p_establishment_id, p_year, p_month)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- The notices of the trial to Horélia (FR-032): 7 days before the end and
-- the day after, once each (the key of the queue holds the date of the end,
-- so an extended trial is told again). Daily, 11:37 UTC (8:37 in São Paulo).
-- ---------------------------------------------------------------------------

create function private.queue_trial_notices(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row record;
  v_kind public.notification_kind;
  v_count int := 0;
begin
  for v_row in
    select s.establishment_id, s.trial_ends_on, e.name, private.local_date(p_now, e.timezone) as today
    from public.subscriptions s
    join public.establishments e on e.id = s.establishment_id
    where s.trial_ends_on is not null and s.activated_at is null and e.status <> 'closed'
  loop
    v_kind := case
      when v_row.today > v_row.trial_ends_on then 'trial_ended'::public.notification_kind
      when v_row.today >= v_row.trial_ends_on - 7 then 'trial_ending'::public.notification_kind
    end;
    if v_kind is null then
      continue;
    end if;
    insert into public.notifications (establishment_id, audience, kind, deliver_at, payload, dedupe_key)
    values (
      v_row.establishment_id, 'platform', v_kind, p_now,
      jsonb_build_object('establishment_id', v_row.establishment_id, 'establishment_name', v_row.name,
        'trial_ends_on', v_row.trial_ends_on),
      v_kind || ':' || v_row.establishment_id || ':' || v_row.trial_ends_on
    )
    on conflict (dedupe_key) do nothing;
    if found then
      v_count := v_count + 1;
    end if;
  end loop;
  return v_count;
end;
$$;

select cron.schedule('subscriptions-trial-notices', '37 11 * * *', $$select private.queue_trial_notices()$$);

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function private.start_trial_on_approval() from public, anon, authenticated, service_role;
revoke execute on function private.enforce_staff_limit() from public, anon, authenticated, service_role;
revoke execute on function private.queue_trial_notices(timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.approve_establishment(uuid) from public, anon, service_role;
revoke execute on function public.admin_activate_plan(uuid, text) from public, anon, service_role;
revoke execute on function public.admin_extend_trial(uuid, int, text) from public, anon, service_role;
revoke execute on function public.get_salon_summary(uuid, int, int) from public, anon, service_role;

grant execute on function public.approve_establishment(uuid) to authenticated;
grant execute on function public.admin_activate_plan(uuid, text) to authenticated;
grant execute on function public.admin_extend_trial(uuid, int, text) to authenticated;
grant execute on function public.get_salon_summary(uuid, int, int) to authenticated;

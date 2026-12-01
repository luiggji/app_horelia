-- Spec 006 (push on Android and preferences), migration M4: what a deleted
-- account does to her devices, the summary of the deletion and the copy of
-- her data (CLAUDE.md, section 7, rule 12), and the daily job that forgets
-- devices not seen for 90 days.
-- US-062; FR-022, FR-039, FR-040, FR-045; SC-007; research R13, R14.

-- ---------------------------------------------------------------------------
-- A deleted account: her devices go in the same transaction as
-- private.erase_account, at the same moment as profiles_erase_agenda of
-- spec 005. A delivery still queued for her goes with her notices (spec 005,
-- in cascade); the claim refuses a push to a deleted account anyway.
-- ---------------------------------------------------------------------------

create function private.erase_push_devices_of_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.push_devices d where d.profile_id = new.id;
  return null;
end;
$$;

create trigger profiles_erase_push_devices
  after update of deleted_at on public.profiles
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.erase_push_devices_of_profile();

-- ---------------------------------------------------------------------------
-- The summary of the deletion (CLI-64) gains push_devices: how many devices
-- receive push today. The rest as in spec 003.
-- ---------------------------------------------------------------------------

create or replace function public.get_account_deletion_summary()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_profile from public.profiles p where p.id = v_uid;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_profile.deleted_at is not null then
    raise exception 'account_deleted';
  end if;

  return jsonb_build_object(
    'first_name', nullif(split_part(coalesce(v_profile.full_name, ''), ' ', 1), ''),
    'upcoming_appointments', private.count_upcoming_appointments(v_uid),
    'blocking_establishments', (
      select coalesce(jsonb_agg(s.name order by s.name, s.establishment_id), '[]'::jsonb)
      from private.sole_owner_establishments(v_uid) s
      where s.status in ('pending_review', 'approved', 'suspended')
    ),
    'drafts_to_close', (
      select coalesce(jsonb_agg(s.name order by s.name, s.establishment_id), '[]'::jsonb)
      from private.sole_owner_establishments(v_uid) s
      where s.status = 'draft'
    ),
    'push_devices', (select count(*)::int from public.push_devices d where d.profile_id = v_uid)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- The copy of the data (private.account_data_export reads this): the key
-- reminder_lead becomes notification_preferences, with the four choices,
-- and push_devices comes in without the code and without the id (FR-045).
-- ---------------------------------------------------------------------------

create or replace function private.export_agenda_data(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'appointments', coalesce((
      select jsonb_agg(jsonb_build_object(
        'establishment', e.name,
        'starts_at', a.starts_at,
        'ends_at', a.ends_at,
        'status', a.status,
        'services', (select jsonb_agg(i.service_name order by i.position) from public.appointment_items i where i.appointment_id = a.id),
        'total_cents', a.total_cents,
        'note', a.note,
        'cancellation_reason', a.cancellation_reason,
        'created_at', a.created_at
      ) order by a.starts_at)
      from public.appointments a
      join public.establishments e on e.id = a.establishment_id
      where a.client_profile_id = p_profile_id
    ), '[]'::jsonb),
    'waitlist', coalesce((
      select jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'local_date', w.local_date, 'periods', to_jsonb(w.periods),
        'status', w.status, 'created_at', w.created_at
      ) order by w.created_at)
      from public.waitlist_entries w
      join public.establishments e on e.id = w.establishment_id
      where w.client_profile_id = p_profile_id
    ), '[]'::jsonb),
    'notifications', coalesce((
      select jsonb_agg(jsonb_build_object(
        'kind', n.kind, 'title', n.title, 'body', n.body, 'delivered_at', n.delivered_at, 'read_at', n.read_at
      ) order by n.delivered_at)
      from public.notifications n
      where n.recipient_profile_id = p_profile_id and n.status = 'delivered'
    ), '[]'::jsonb),
    'notification_preferences', private.notification_preferences_of(p_profile_id),
    'push_devices', coalesce((
      select jsonb_agg(jsonb_build_object(
        'platform', d.platform, 'app_flavor', d.app_flavor, 'created_at', d.created_at, 'last_seen_at', d.last_seen_at
      ) order by d.created_at, d.last_seen_at)
      from public.push_devices d
      where d.profile_id = p_profile_id
    ), '[]'::jsonb)
  );
$$;

-- ---------------------------------------------------------------------------
-- The daily job (UTC): devices not seen for 90 days (research R13).
-- ---------------------------------------------------------------------------

select cron.schedule('push-purge-devices', '41 4 * * *', $$select private.purge_stale_push_devices(now())$$);

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.erase_push_devices_of_profile() from public, anon, authenticated, service_role;
revoke execute on function private.export_agenda_data(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.get_account_deletion_summary() from public, anon;

grant execute on function public.get_account_deletion_summary() to authenticated;

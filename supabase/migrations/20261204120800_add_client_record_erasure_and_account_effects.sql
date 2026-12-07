-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M9: what the deletion of an account does with what this
-- spec keeps of a person, the owner erasing the data of a record without an
-- account, and the copy of the data (research R15; CLAUDE.md, 7.12). FR-021,
-- FR-038, FR-039; US-087.
--
-- The deletion of an account (private.erase_account, step 12, under
-- horelia.erasure), next to the triggers of specs 005, 007 and 009: the notes
-- of the records of the account, the internal notes of her appointments and
-- her merge requests go; the pointers of this spec to that person (who
-- created or erased a record, who booked an appointment, who wrote a note,
-- who asked a merge) go to null. Her records stay for the numbers of the
-- salon, without name nor contact (profiles is anonymized), out of the list
-- and the search. Records without an account are never touched. The summary
-- of the deletion does not change: its count of future times already holds
-- the ones the salon booked for her.

-- ---------------------------------------------------------------------------
-- The deletion of an account
-- ---------------------------------------------------------------------------

create function private.erase_client_records_of_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- What the salons kept about her.
  delete from public.client_notes n
  where n.client_id in (select c.id from public.clients c where c.profile_id = new.id);
  update public.appointments set staff_note = null where client_profile_id = new.id and staff_note is not null;
  delete from public.client_merge_requests where profile_id = new.id;

  -- The pointers of this spec to her as a person of a team.
  update public.clients set created_by = null where created_by = new.id;
  update public.clients set erased_by = null where erased_by = new.id;
  update public.appointments set booked_by = null where booked_by = new.id;
  update public.client_notes set updated_by = null where updated_by = new.id;
  update public.client_merge_requests set requested_by = null where requested_by = new.id;
  return null;
end;
$$;

create trigger profiles_erase_client_records
  after update of deleted_at on public.profiles
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.erase_client_records_of_profile();

-- ---------------------------------------------------------------------------
-- erase_salon_client: the owner erases the data of a record without an
-- account (US-087). The future times are cancelled by the salon with the
-- reason client_data_erased (no notice: there is no account), the internal
-- notes of the record and its note go, the open merge request is cancelled,
-- and the record keeps no name nor phone. What was done stays, without a
-- name. Each future time cancelled signals the agenda (FR-030), as any
-- cancel.
-- ---------------------------------------------------------------------------

create function private.erase_salon_client_at(p_client_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.client_record_access(p_client_id);
  v_client public.clients;
  v_row record;
  v_cancelled int := 0;
begin
  if v_ctx.role <> 'owner' then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  perform private.lock_client_record(p_client_id);
  perform private.lock_salon_share(v_ctx.establishment_id);
  select * into v_client from public.clients c where c.id = p_client_id for update;
  if v_client.profile_id is not null then
    raise exception 'client_has_account';
  end if;
  if v_client.erased_at is not null or v_client.merged_into_client_id is not null then
    raise exception 'client_unavailable';
  end if;

  perform private.set_audit_context('owner', 'client_data_erased');
  for v_row in
    select a.id from public.appointments a
    where a.client_id = v_client.id and a.status in ('confirmed', 'attendance_confirmed') and a.starts_at > p_now
    order by a.starts_at, a.id
    for update
  loop
    perform private.release_appointment_blocks(v_row.id, p_now);
    update public.appointments
    set status = 'cancelled_by_establishment', cancelled_at = p_now, cancelled_by = (select auth.uid())
    where id = v_row.id;
    v_cancelled := v_cancelled + 1;
  end loop;
  update public.appointments set staff_note = null where client_id = v_client.id and staff_note is not null;
  delete from public.client_notes where client_id = v_client.id;
  if exists (select 1 from public.client_merge_requests r where r.unlinked_client_id = v_client.id and r.status = 'pending') then
    update public.client_merge_requests set status = 'cancelled' where unlinked_client_id = v_client.id and status = 'pending';
    perform private.write_audit(v_client.establishment_id, 'client.merge_cancelled', 'clients', v_client.id, null, '{}'::jsonb);
  end if;
  update public.clients
  set full_name = null, phone_e164 = null, erased_at = p_now, erased_by = (select auth.uid())
  where id = v_client.id;
  perform private.clear_audit_context();
  return jsonb_build_object('cancelled_appointments', v_cancelled);
end;
$$;

create function public.erase_salon_client(p_client_id uuid)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.erase_salon_client_at(p_client_id, now());
$$;

-- ---------------------------------------------------------------------------
-- The copy of the data (choice 8): per salon, the name and the phone the
-- salon sees (those of the account), since when, the note and when it
-- changed. Records without an account are in nobody's copy; the internal
-- note of the team is a record of the salon and stays out.
-- ---------------------------------------------------------------------------

create function private.export_salon_records(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'establishment', e.name,
      'name', p.full_name,
      'whatsapp_e164', p.phone_e164,
      'since', c.first_booked_at,
      'note', n.body,
      'note_updated_at', n.updated_at
    ) order by c.first_booked_at, e.name), '[]'::jsonb)
  from public.clients c
  join public.establishments e on e.id = c.establishment_id
  join public.profiles p on p.id = c.profile_id
  left join public.client_notes n on n.client_id = c.id
  where c.profile_id = p_profile_id;
$$;

-- The agenda in the copy (spec 006): each appointment says who booked it
-- (source), never the internal note.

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
        'source', a.source,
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

-- The copy of the data (spec 007; spec 009): plus salon_records.

create or replace function private.account_data_export(p_profile_id uuid)
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
declare
  v_result jsonb;
begin
  if not exists (select 1 from public.profiles p where p.id = p_profile_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  select jsonb_build_object(
    'generated_at', now(),
    'profile', (
      select jsonb_build_object(
        'id', p.id,
        'full_name', p.full_name,
        'phone_e164', p.phone_e164,
        'created_at', p.created_at,
        'terms_version', p.terms_version,
        'terms_accepted_at', p.terms_accepted_at,
        'privacy_version', p.privacy_version,
        'privacy_accepted_at', p.privacy_accepted_at,
        'deleted_at', p.deleted_at
      )
      from public.profiles p
      where p.id = p_profile_id
    ),
    'account', (
      select jsonb_build_object(
        'email', u.email,
        'created_at', u.created_at,
        'last_sign_in_at', u.last_sign_in_at,
        'sign_in_methods', (
          select coalesce(jsonb_agg(distinct i.provider), '[]'::jsonb)
          from auth.identities i
          where i.user_id = u.id
        )
      )
      from auth.users u
      where u.id = p_profile_id
    ),
    'memberships', (
      select coalesce(
        jsonb_agg(
          jsonb_build_object(
            'establishment', e.name,
            'role', m.role,
            'status', m.status,
            'since', m.created_at
          )
          order by m.created_at
        ),
        '[]'::jsonb
      )
      from public.memberships m
      join public.establishments e on e.id = m.establishment_id
      where m.profile_id = p_profile_id
    ),
    'platform_roles', (
      select coalesce(
        jsonb_agg(
          jsonb_build_object('role', r.role, 'since', r.created_at, 'revoked_at', r.revoked_at)
          order by r.created_at
        ),
        '[]'::jsonb
      )
      from public.platform_roles r
      where r.profile_id = p_profile_id
    ),
    'data_copy_requests', (
      select coalesce(
        jsonb_agg(
          jsonb_build_object('status', d.status, 'requested_at', d.requested_at, 'fulfilled_at', d.fulfilled_at)
          order by d.requested_at
        ),
        '[]'::jsonb
      )
      from private.data_copy_requests d
      where d.profile_id = p_profile_id
    ),
    'agenda', private.export_agenda_data(p_profile_id)
  )
  into v_result;
  -- Spec 007: the places she keeps and her reviews. Spec 009: her
  -- professional profiles. Spec 008: her records in the salons.
  return v_result || private.export_review_data(p_profile_id)
    || jsonb_build_object('staff_profiles', private.export_staff_data(p_profile_id))
    || jsonb_build_object('salon_records', private.export_salon_records(p_profile_id));
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function private.erase_client_records_of_profile() from public, anon, authenticated, service_role;
revoke execute on function private.erase_salon_client_at(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.export_salon_records(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.erase_salon_client(uuid) from public, anon, service_role;
grant execute on function public.erase_salon_client(uuid) to authenticated;

-- Spec 009 (Horélia Negócios: catalog and team by the salon), migration M6:
-- the professional profile of an account in the copy of her data and in the
-- summary of her deletion (rule 7.12 of CLAUDE.md; research R8). US-096,
-- US-098; FR-044, FR-047.
--
-- The deletion itself (private.erase_account) and the unlink of her records
-- (private.detach_staff_records, spec 004) do not change: the record stays
-- in the salon without the link, and the owner may erase its data (M2).

-- Her professional profiles, one per salon: the salon, the name shown, the
-- specialties, the presentation, the situation and how many photos (the
-- files themselves are not copied).
create function private.export_staff_data(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'establishment', e.name,
    'display_name', s.display_name,
    'role_short', s.role_short,
    'role_long', s.role_long,
    'bio', s.bio,
    'active', s.active,
    'photos', (
      select count(*)::int from public.catalog_photos p
      where p.staff_member_id = s.id and p.kind in ('staff', 'portfolio') and p.deleted_at is null
    )
  ) order by e.name, s.id), '[]'::jsonb)
  from public.staff_members s
  join public.establishments e on e.id = s.establishment_id
  where s.profile_id = p_profile_id;
$$;

-- The summary of the deletion (CLI-64): the version of spec 007 (M8) with
-- staff_profiles.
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
    'push_devices', (select count(*)::int from public.push_devices d where d.profile_id = v_uid),
    -- Spec 007: her live reviews stay without her name; her photos go.
    'live_reviews', (select count(*)::int from public.reviews r where r.author_profile_id = v_uid and r.status = 'published'),
    'review_photos', (
      select count(*)::int from public.review_photos p join public.reviews r on r.id = p.review_id
      where r.author_profile_id = v_uid
    ),
    -- Spec 009: the salons where her professional profile stays after the
    -- deletion, which the owner may erase (FR-044).
    'staff_profiles', (
      select coalesce(jsonb_agg(e.name order by e.name, e.id), '[]'::jsonb)
      from public.staff_members s
      join public.establishments e on e.id = s.establishment_id
      where s.profile_id = v_uid and e.status <> 'closed'
    )
  );
end;
$$;

-- The copy of her data: the version of spec 007 (M8) with staff_profiles.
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
  -- professional profiles.
  return v_result || private.export_review_data(p_profile_id)
    || jsonb_build_object('staff_profiles', private.export_staff_data(p_profile_id));
end;
$$;

-- Grants: the same as before for each function recreated.
revoke execute on function private.export_staff_data(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.account_data_export(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.get_account_deletion_summary() from public, anon, service_role;
grant execute on function public.get_account_deletion_summary() to authenticated;

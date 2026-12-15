-- Pre-beta security audit (F105): the copy of the data (spec 003) also
-- brings five records of the person that it left out, with only her own
-- fields and, of a salon, only its name:
--   - client_merge_requests: the requests to join her history in a salon
--     that she answers (status and dates; not who asked nor the records);
--   - review_reports: the reports of a review she made as a member of a
--     salon (reason, her note, status and dates; not the review nor the
--     decision text of Horélia);
--   - review_photo_authorizations: her statement for the photos of her
--     reviews (version, number of photos, date);
--   - store_review_prompts: the last time the app asked her to rate it;
--   - onboarding_skips: the first steps she skipped in the panel.
-- account_data_export recreated from 20261205120800 (the newest), adding
-- one call; the rest is as it was. The deletion already erases or detaches
-- these rows (20261202120700, 20261204120800, 20261205121200).
-- Refs: 003 FR (copy of the data); CLAUDE.md section 7 rule 12; audit F105.

create function private.export_audit_extras(p_profile_id uuid)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    'client_merge_requests', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'establishment', e.name,
          'status', r.status,
          'requested_at', r.requested_at,
          'expires_at', r.expires_at,
          'responded_at', r.responded_at
        ) order by r.requested_at, r.id), '[]'::jsonb)
      from public.client_merge_requests r
      join public.establishments e on e.id = r.establishment_id
      where r.profile_id = p_profile_id
    ),
    'review_reports', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'establishment', e.name,
          'reason', r.reason,
          'note', r.note,
          'status', r.status,
          'created_at', r.created_at,
          'decided_at', r.decided_at
        ) order by r.created_at, r.id), '[]'::jsonb)
      from public.review_reports r
      join public.establishments e on e.id = r.establishment_id
      where r.requested_by = p_profile_id
    ),
    'review_photo_authorizations', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'establishment', e.name,
          'statement_version', a.statement_version,
          'photo_count', a.photo_count,
          'declared_at', a.declared_at
        ) order by a.declared_at, a.id), '[]'::jsonb)
      from public.review_photo_authorizations a
      join public.establishments e on e.id = a.establishment_id
      where a.declared_by = p_profile_id
    ),
    'store_review_prompt', (
      select jsonb_build_object('last_prompted_at', s.last_prompted_at)
      from public.store_review_prompts s
      where s.profile_id = p_profile_id
    ),
    'onboarding_skips', (
      select coalesce(jsonb_agg(
        jsonb_build_object(
          'establishment', e.name,
          'item', o.item,
          'skipped_at', o.skipped_at
        ) order by o.skipped_at, o.item), '[]'::jsonb)
      from public.onboarding_skips o
      join public.establishments e on e.id = o.establishment_id
      where o.profile_id = p_profile_id
    )
  );
$$;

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
    || jsonb_build_object('salon_records', private.export_salon_records(p_profile_id))
    -- Spec 010: the access to the panel.
    || jsonb_build_object('negocios_access', private.export_access_data(p_profile_id))
    -- Audit F105: the rest of what is hers.
    || private.export_audit_extras(p_profile_id);
end;
$$;


revoke execute on function private.export_audit_extras(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.account_data_export(uuid) from public, anon, authenticated, service_role;

-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M6: the terms of the establishment (data-model.md, "Termos
-- do estabelecimento (migration 6)"; research R13). The owner accepts the
-- terms of the establishment and the privacy policy in force, per salon,
-- with the version, the date and who accepted it; a new version is asked
-- again with the summary of what changed. With no version published,
-- nothing is asked (the key is the lawyer's text). The rest of the team
-- accepts the terms of the account of spec 003.
-- FR-006, FR-007, FR-022.

create table public.establishment_terms_acceptances (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  -- On the deletion of the account it keeps pointing to the anonymized
  -- profile: the proof of the acceptance (data-model.md, migration 9).
  profile_id uuid not null references public.profiles (id),
  document_kind text not null,
  document_version text not null,
  accepted_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint establishment_terms_acceptances_kind check (document_kind in ('establishment_terms', 'privacy')),
  constraint establishment_terms_acceptances_version_length check (char_length(document_version) between 1 and 40),
  constraint establishment_terms_acceptances_key unique (establishment_id, profile_id, document_kind, document_version)
);

create index establishment_terms_acceptances_profile_idx on public.establishment_terms_acceptances (profile_id);

create trigger establishment_terms_acceptances_set_updated_at
  before update on public.establishment_terms_acceptances
  for each row execute function private.set_updated_at();

-- Read and written only by the functions below.
alter table public.establishment_terms_acceptances enable row level security;
revoke all on public.establishment_terms_acceptances from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- The versions in force
-- ---------------------------------------------------------------------------

-- The terms of the establishment in force, with the privacy in force and
-- the summary of what changed; nothing while no version is published.
create function private.current_establishment_terms()
returns table (terms_version text, privacy_version text, change_summary text)
language sql
stable
security definer
set search_path = ''
as $$
  select t.version, p.version, t.change_summary
  from (
    select v.version, v.change_summary from private.legal_document_versions v
    where v.kind = 'establishment_terms' and v.published_at <= now()
    order by v.published_at desc, v.created_at desc limit 1
  ) t
  left join lateral (
    select v.version from private.legal_document_versions v
    where v.kind = 'privacy' and v.published_at <= now()
    order by v.published_at desc, v.created_at desc limit 1
  ) p on true;
$$;

-- What a person has to accept to use a salon (FR-006, FR-007): the owner,
-- the terms of the establishment and the privacy of that salon; the rest of
-- the team, the terms and the privacy of the account (spec 003).
create function private.terms_state(p_establishment_id uuid, p_profile_id uuid, p_role public.membership_role)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_current record;
  v_profile public.profiles;
  v_terms text;
  v_privacy text;
  v_summary text;
begin
  if p_role = 'owner' then
    select * into v_current from private.current_establishment_terms();
    if v_current.terms_version is null then
      return jsonb_build_object('terms', 'ok', 'terms_version', null, 'privacy_version', null, 'change_summary', null);
    end if;
    return jsonb_build_object(
      'terms', case when exists (
          select 1 from public.establishment_terms_acceptances a
          where a.establishment_id = p_establishment_id and a.profile_id = p_profile_id
            and a.document_kind = 'establishment_terms' and a.document_version = v_current.terms_version
        ) and (v_current.privacy_version is null or exists (
          select 1 from public.establishment_terms_acceptances a
          where a.establishment_id = p_establishment_id and a.profile_id = p_profile_id
            and a.document_kind = 'privacy' and a.document_version = v_current.privacy_version
        )) then 'ok' else 'accept' end,
      'terms_version', v_current.terms_version,
      'privacy_version', v_current.privacy_version,
      'change_summary', v_current.change_summary
    );
  end if;
  select * into v_profile from public.profiles p where p.id = p_profile_id;
  select c.version into v_terms from private.current_legal_versions() c where c.kind = 'terms';
  select c.version into v_privacy from private.current_legal_versions() c where c.kind = 'privacy';
  select v.change_summary into v_summary from private.legal_document_versions v
  where v.kind = 'terms' and v.version = v_terms;
  return jsonb_build_object(
    'terms', case when (v_terms is null or v_profile.terms_version is not distinct from v_terms)
        and (v_privacy is null or v_profile.privacy_version is not distinct from v_privacy) then 'ok' else 'accept' end,
    'terms_version', v_terms,
    'privacy_version', v_privacy,
    'change_summary', v_summary
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- The acceptance of the owner (FR-006): refused when the version changed
-- between opening and accepting.
-- ---------------------------------------------------------------------------

create function public.accept_establishment_terms(
  p_establishment_id uuid,
  p_terms_version text,
  p_privacy_version text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_role public.membership_role := private.salon_door(p_establishment_id);
  v_current record;
  v_new int := 0;
  v_rows int;
begin
  if v_role is distinct from 'owner' then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if exists (select 1 from public.establishments e where e.id = p_establishment_id and e.status = 'closed') then
    raise exception 'establishment_closed';
  end if;
  select * into v_current from private.current_establishment_terms();
  if v_current.terms_version is null
    or p_terms_version is distinct from v_current.terms_version
    or p_privacy_version is distinct from v_current.privacy_version then
    raise exception 'terms_version_outdated';
  end if;
  insert into public.establishment_terms_acceptances (establishment_id, profile_id, document_kind, document_version)
  values (p_establishment_id, v_uid, 'establishment_terms', v_current.terms_version)
  on conflict (establishment_id, profile_id, document_kind, document_version) do nothing;
  get diagnostics v_new = row_count;
  if v_current.privacy_version is not null then
    insert into public.establishment_terms_acceptances (establishment_id, profile_id, document_kind, document_version)
    values (p_establishment_id, v_uid, 'privacy', v_current.privacy_version)
    on conflict (establishment_id, profile_id, document_kind, document_version) do nothing;
    get diagnostics v_rows = row_count;
    v_new := v_new + v_rows;
  end if;
  -- Accepting again what she already accepted writes nothing new.
  if v_new > 0 then
    perform private.set_audit_context('owner');
    perform private.write_audit(
      p_establishment_id, 'establishment_terms.accepted', 'establishments', p_establishment_id, null,
      jsonb_build_object('terms_version', v_current.terms_version, 'privacy_version', v_current.privacy_version)
    );
    perform private.clear_audit_context();
  end if;
  return private.terms_state(p_establishment_id, v_uid, 'owner');
end;
$$;

-- Horélia publishes a new version (research R13): the terms of the account,
-- the privacy or the terms of the establishment; from then on it is asked.
create function public.admin_publish_legal_version(p_kind text, p_version text, p_change_summary text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_platform_admin();
  if p_kind is null or p_kind not in ('terms', 'privacy', 'establishment_terms')
    or nullif(btrim(p_version), '') is null or char_length(btrim(p_version)) > 40
    or nullif(btrim(p_change_summary), '') is null or char_length(btrim(p_change_summary)) > 600 then
    raise exception 'invalid_request';
  end if;
  if exists (select 1 from private.legal_document_versions v where v.kind = p_kind and v.version = btrim(p_version)) then
    raise exception 'invalid_request' using detail = 'version';
  end if;
  insert into private.legal_document_versions (kind, version, published_at, change_summary)
  values (p_kind, btrim(p_version), now(), btrim(p_change_summary));
end;
$$;

-- ---------------------------------------------------------------------------
-- get_my_access: recreated from M5 with the terms.
-- ---------------------------------------------------------------------------

create or replace function public.get_my_access(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_membership public.memberships;
  v_salon public.establishments;
  v_terms jsonb;
begin
  select * into v_membership from public.memberships m
  where m.establishment_id = p_establishment_id and m.profile_id = v_uid;
  if v_membership.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select * into v_salon from public.establishments e where e.id = p_establishment_id;
  v_terms := private.terms_state(p_establishment_id, v_uid, v_membership.role);
  return jsonb_build_object(
    'role', v_membership.role,
    'active', v_membership.status = 'active',
    'staff_member_id', (
      select s.id from public.staff_members s
      where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.active
    ),
    'second_step', private.second_step_state(v_membership.role),
    'session', case when private.session_is_live() then 'ok' else 'ended' end,
    'client', case when private.client_build_ok() then 'ok' else 'outdated' end,
    'min_build', (select c.min_build from private.app_compatibility c where c.app = 'negocios'),
    'terms', v_terms ->> 'terms',
    'terms_version', v_terms -> 'terms_version',
    'privacy_version', v_terms -> 'privacy_version',
    'change_summary', v_terms -> 'change_summary',
    'establishment_status', v_salon.status,
    'suspension_reason', case when v_membership.role = 'owner' and v_salon.status = 'suspended' then (
      select a.reason from public.audit_log a
      where a.establishment_id = p_establishment_id and a.action = 'establishment.status_changed'
        and a.new_data ->> 'status' = 'suspended'
      order by a.created_at desc, a.id desc limit 1
    ) end
  );
end;
$$;

revoke execute on function private.current_establishment_terms() from public, anon, authenticated, service_role;
revoke execute on function private.terms_state(uuid, uuid, public.membership_role) from public, anon, authenticated, service_role;
revoke execute on function public.accept_establishment_terms(uuid, text, text) from public, anon, service_role;
revoke execute on function public.admin_publish_legal_version(text, text, text) from public, anon, service_role;
revoke execute on function public.get_my_access(uuid) from public, anon, service_role;

grant execute on function public.accept_establishment_terms(uuid, text, text) to authenticated;
grant execute on function public.admin_publish_legal_version(text, text, text) to authenticated;
grant execute on function public.get_my_access(uuid) to authenticated;

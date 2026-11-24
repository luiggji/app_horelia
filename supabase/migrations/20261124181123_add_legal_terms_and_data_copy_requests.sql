-- Spec 003 (conta e acesso), migration 11: versioned Terms of Use and
-- Privacy Policy with the acceptance on the profile (FR-007, research R20,
-- P7), and the request for a copy of the account data (FR-037, Q3c,
-- research R21, P5). Both tables live in `private`: no API role reads them;
-- the app only calls the two functions below.

-- ---------------------------------------------------------------------------
-- Legal documents
-- ---------------------------------------------------------------------------

-- Each published version of the Terms and of the Policy. A new version
-- enters by migration; the current one is the latest already published.
create table private.legal_document_versions (
  id uuid primary key default gen_random_uuid(),
  kind text not null,
  version text not null,
  published_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint legal_document_versions_kind check (kind in ('terms', 'privacy')),
  constraint legal_document_versions_version_length check (char_length(version) between 1 and 40),
  constraint legal_document_versions_kind_version_key unique (kind, version)
);

comment on table private.legal_document_versions is
  'Published versions of the Terms of Use and the Privacy Policy (spec 003).';

create trigger legal_document_versions_set_updated_at
  before update on private.legal_document_versions
  for each row execute function private.set_updated_at();

alter table private.legal_document_versions enable row level security;
revoke all on table private.legal_document_versions from anon, authenticated, service_role;

-- The draft versions, until the lawyer approves the texts (ROADMAP, phase 5).
insert into private.legal_document_versions (kind, version, published_at)
values
  ('terms', '2026-11-rascunho', '2026-11-24 00:00:00+00'),
  ('privacy', '2026-11-rascunho', '2026-11-24 00:00:00+00');

-- The version in force of each document: the latest already published.
create function private.current_legal_versions()
returns table (kind text, version text)
language sql
stable
set search_path = ''
as $$
  select distinct on (v.kind) v.kind, v.version
  from private.legal_document_versions v
  where v.published_at <= now()
  order by v.kind, v.published_at desc, v.created_at desc;
$$;

-- Records on the caller's profile the versions in force and when she
-- accepted them. The app calls it after each sign-in on the entry screen,
-- where the "ao continuar, você aceita" text is. Calling again with the
-- same versions changes nothing, so the first acceptance time stays.
create function public.accept_legal_terms()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_deleted_at timestamptz;
  v_terms text;
  v_privacy text;
  v_result jsonb;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select p.deleted_at into v_deleted_at from public.profiles p where p.id = v_uid for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_deleted_at is not null then
    raise exception 'account_deleted';
  end if;

  select c.version into v_terms from private.current_legal_versions() c where c.kind = 'terms';
  select c.version into v_privacy from private.current_legal_versions() c where c.kind = 'privacy';

  update public.profiles p
  set terms_version = coalesce(v_terms, p.terms_version),
    terms_accepted_at = case
      when v_terms is not null and p.terms_version is distinct from v_terms then now()
      else p.terms_accepted_at
    end,
    privacy_version = coalesce(v_privacy, p.privacy_version),
    privacy_accepted_at = case
      when v_privacy is not null and p.privacy_version is distinct from v_privacy then now()
      else p.privacy_accepted_at
    end
  where p.id = v_uid
    and (
      (v_terms is not null and p.terms_version is distinct from v_terms)
      or (v_privacy is not null and p.privacy_version is distinct from v_privacy)
    );

  select jsonb_build_object('terms_version', p.terms_version, 'privacy_version', p.privacy_version)
  into v_result
  from public.profiles p
  where p.id = v_uid;
  return v_result;
end;
$$;

grant execute on function public.accept_legal_terms() to authenticated;

-- ---------------------------------------------------------------------------
-- Requests for a copy of the account data (LGPD, art. 19: 15 days)
-- ---------------------------------------------------------------------------

-- The owner answers by hand in the beta (P5): a saved query in the panel
-- lists the pending ones, and private.account_data_export builds the copy.
create table private.data_copy_requests (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  status text not null default 'pending',
  requested_at timestamptz not null default now(),
  fulfilled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint data_copy_requests_status check (status in ('pending', 'fulfilled', 'cancelled')),
  constraint data_copy_requests_fulfilled_pair check ((status = 'fulfilled') = (fulfilled_at is not null))
);

comment on table private.data_copy_requests is
  'Requests for a copy of the account data (spec 003, FR-037). Answered by hand within 15 days.';

-- One open request per account: asking again returns the same one.
create unique index data_copy_requests_one_pending_key
  on private.data_copy_requests (profile_id)
  where status = 'pending';

create trigger data_copy_requests_set_updated_at
  before update on private.data_copy_requests
  for each row execute function private.set_updated_at();

alter table private.data_copy_requests enable row level security;
revoke all on table private.data_copy_requests from anon, authenticated, service_role;

-- Records the request, or returns the one already open. Only for an account
-- with the sign-up complete (name and phone), the only one that sees the
-- Privacy screen: profile_incomplete otherwise, the code spec 005 also uses.
create function public.request_data_copy()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles;
  v_requested_at timestamptz;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The lock on the profile makes two taps at the same time return the same
  -- request.
  select * into v_profile from public.profiles p where p.id = v_uid for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_profile.deleted_at is not null then
    raise exception 'account_deleted';
  end if;
  if v_profile.full_name is null or v_profile.phone_e164 is null then
    raise exception 'profile_incomplete';
  end if;

  select r.requested_at into v_requested_at
  from private.data_copy_requests r
  where r.profile_id = v_uid and r.status = 'pending';
  if found then
    return jsonb_build_object('requested_at', v_requested_at, 'already_requested', true);
  end if;

  insert into private.data_copy_requests (profile_id)
  values (v_uid)
  returning requested_at into v_requested_at;
  return jsonb_build_object('requested_at', v_requested_at, 'already_requested', false);
end;
$$;

grant execute on function public.request_data_copy() to authenticated;

-- What the agenda keeps about the person (appointments, waiting list,
-- notices) for the copy of the data. An empty object until spec 005, whose
-- migration replaces this function (spec 005, research R20).
create function private.export_agenda_data(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select '{}'::jsonb;
$$;

-- What Horélia keeps about an account, as one JSON, for the owner to answer
-- a request in the SQL Editor (research R21). No API role executes it. Each
-- later spec that stores data about the person adds it here (FR-034).
create function private.account_data_export(p_profile_id uuid)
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
  return v_result;
end;
$$;

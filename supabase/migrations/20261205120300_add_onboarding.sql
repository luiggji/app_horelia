-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M4: the first steps and the review (data-model.md,
-- "Primeiros passos e análise (migration 4)"; research R6). The database
-- says what is ready and what is missing; the "skip" of a recommended item
-- is the owner's own; sending, approving and returning tell by e-mail; the
-- admin no longer lists a salon in the owner's name (end of the exception
-- of spec 004, FR-059; the refusal of the import already came in M2).
-- FR-003, FR-008 to FR-013.

-- ---------------------------------------------------------------------------
-- The skips of the recommended items, per owner (FR-010)
-- ---------------------------------------------------------------------------

create table public.onboarding_skips (
  establishment_id uuid not null,
  profile_id uuid not null,
  item text not null,
  skipped_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint onboarding_skips_pkey primary key (establishment_id, profile_id, item),
  constraint onboarding_skips_item check (item in ('invite_team', 'web_notifications', 'install', 'agenda_rules')),
  constraint onboarding_skips_membership_fkey foreign key (establishment_id, profile_id)
    references public.memberships (establishment_id, profile_id)
);

create index onboarding_skips_profile_idx on public.onboarding_skips (profile_id);

create trigger onboarding_skips_set_updated_at
  before update on public.onboarding_skips
  for each row execute function private.set_updated_at();

-- Read and written only by the functions below.
alter table public.onboarding_skips enable row level security;
revoke all on public.onboarding_skips from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- What a recommended item looks like done, from the database (research R6).
-- "web_notifications" learns about the subscriptions in M8; "install" is
-- invisible to the database (the panel marks it with a skip); "agenda_rules"
-- has no record of a check in spec 009, so it goes only by "skip".
-- ---------------------------------------------------------------------------

create function private.onboarding_recommended_done(p_establishment_id uuid, p_profile_id uuid, p_item text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select case p_item
    when 'invite_team' then exists (
      select 1 from public.memberships m
      where m.establishment_id = p_establishment_id and m.profile_id <> p_profile_id and m.status = 'active'
    ) or exists (
      select 1 from public.invitations i
      where i.establishment_id = p_establishment_id
        and ((i.status = 'pending' and i.expires_at > now()) or i.status = 'awaiting_confirmation')
    )
    else false
  end;
$$;

-- The last return of the salon by Horélia, while it is back in draft: the
-- reason the owner reads on top of the list (FR-012).
create function private.onboarding_return_reason(p_establishment_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select a.reason
  from public.audit_log a
  join public.establishments e on e.id = a.establishment_id
  where a.establishment_id = p_establishment_id
    and a.action = 'establishment.status_changed'
    and a.old_data ->> 'status' = 'pending_review'
    and a.new_data ->> 'status' = 'draft'
    and e.status = 'draft'
  order by a.created_at desc, a.id desc
  limit 1;
$$;

create function private.onboarding_status_at(p_establishment_id uuid, p_status text)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select max(a.created_at)
  from public.audit_log a
  where a.establishment_id = p_establishment_id
    and a.action = 'establishment.status_changed'
    and a.new_data ->> 'status' = p_status;
$$;

-- ---------------------------------------------------------------------------
-- get_onboarding_state (FR-008 to FR-013): the owner sees the eleven keys of
-- missing_requirements in four groups, the recommended items, the return
-- reason and the dates; the rest of the team sees only the status.
-- ---------------------------------------------------------------------------

create function public.get_onboarding_state(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_salon public.establishments;
  v_missing text[];
  v_required jsonb;
begin
  select * into v_salon from public.establishments e where e.id = p_establishment_id;
  if v_salon.id is null
    or p_establishment_id not in (select private.establishment_ids_for('{owner,manager,professional}')) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    return jsonb_build_object('status', v_salon.status);
  end if;

  v_missing := private.missing_requirements(p_establishment_id);
  select jsonb_object_agg(g.grp, g.items) into v_required
  from (
    select x.grp, jsonb_agg(jsonb_build_object('key', x.key, 'done', not (x.key = any (v_missing))) order by x.ord) as items
    from (values
      ('registration', 'name', 1), ('registration', 'document', 2), ('registration', 'address', 3),
      ('registration', 'location', 4), ('registration', 'whatsapp', 5), ('registration', 'contact_email', 6),
      ('registration', 'timezone', 7), ('catalog', 'service', 8), ('hours', 'business_hours', 9),
      ('identity', 'cover', 10), ('identity', 'accent_color', 11)
    ) as x (grp, key, ord)
    group by x.grp
  ) g;

  return jsonb_build_object(
    'status', v_salon.status,
    'required', v_required,
    'required_total', 11,
    'required_done', 11 - cardinality(v_missing),
    'missing', to_jsonb(v_missing),
    'recommended', (
      select jsonb_agg(jsonb_build_object(
        'item', r.item,
        'done', private.onboarding_recommended_done(p_establishment_id, v_uid, r.item),
        'skipped', exists (
          select 1 from public.onboarding_skips s
          where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.item = r.item
        )
      ) order by r.ord)
      from (values ('invite_team', 1), ('web_notifications', 2), ('install', 3), ('agenda_rules', 4)) as r (item, ord)
    ),
    'return_reason', private.onboarding_return_reason(p_establishment_id),
    'submitted_at', private.onboarding_status_at(p_establishment_id, 'pending_review'),
    'approved_at', private.onboarding_status_at(p_establishment_id, 'approved'),
    'listed', v_salon.listed
  );
end;
$$;

-- "Pular por enquanto" and back (FR-010): for this owner only.
create function public.skip_onboarding_item(p_establishment_id uuid, p_item text, p_skip boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id)
    or p_establishment_id not in (select private.establishment_ids_for('{owner,manager,professional}')) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_item is null or p_item not in ('invite_team', 'web_notifications', 'install', 'agenda_rules') or p_skip is null then
    raise exception 'invalid_request';
  end if;
  if p_skip then
    insert into public.onboarding_skips (establishment_id, profile_id, item)
    values (p_establishment_id, v_uid, p_item)
    on conflict (establishment_id, profile_id, item) do nothing;
  else
    delete from public.onboarding_skips
    where establishment_id = p_establishment_id and profile_id = v_uid and item = p_item;
  end if;
  return public.get_onboarding_state(p_establishment_id);
end;
$$;

-- ---------------------------------------------------------------------------
-- The e-mails of the review (FR-011, FR-012), through the queue of spec 005
-- with the fields of dispatch-notifications: to Horélia when the owner
-- sends; to the contact e-mail of the salon when Horélia approves or
-- returns it (the reason as `return_reason`).
-- ---------------------------------------------------------------------------

create function private.enqueue_review_email(
  p_establishment_id uuid,
  p_kind public.notification_kind,
  p_payload jsonb
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
begin
  select e.name into v_name from public.establishments e where e.id = p_establishment_id;
  insert into public.notifications (establishment_id, audience, kind, deliver_at, payload, dedupe_key)
  values (
    p_establishment_id,
    case when p_kind = 'establishment_submitted' then 'platform' else 'establishment' end::public.notification_audience,
    p_kind, now(),
    jsonb_build_object('establishment_id', p_establishment_id, 'establishment_name', v_name) || coalesce(p_payload, '{}'::jsonb),
    p_kind || ':' || p_establishment_id || ':' || (extract(epoch from clock_timestamp()) * 1000000)::bigint
  );
end;
$$;

-- submit_establishment_for_review: recreated from spec 001. Also tells
-- Horélia and writes establishment.submitted; still refuses an incomplete
-- salon with the keys and a second sending.
create or replace function public.submit_establishment_for_review(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.establishment_status;
  v_missing text[];
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status
  from public.establishments e
  where e.id = p_establishment_id
  for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status <> 'draft' then
    raise exception 'invalid_status_transition';
  end if;
  v_missing := private.missing_requirements(p_establishment_id);
  if cardinality(v_missing) > 0 then
    raise exception 'establishment_incomplete' using detail = array_to_string(v_missing, ',');
  end if;

  perform private.set_audit_context('owner');
  update public.establishments set status = 'pending_review' where id = p_establishment_id;
  perform private.write_audit(
    p_establishment_id, 'establishment.submitted', 'establishments', p_establishment_id,
    jsonb_build_object('status', v_status), jsonb_build_object('status', 'pending_review')
  );
  perform private.enqueue_review_email(p_establishment_id, 'establishment_submitted', null);
  perform private.clear_audit_context();
end;
$$;

-- approve_establishment and return_establishment_to_draft: recreated from
-- spec 001 with the e-mail to the salon. The start of the trial on the
-- first approval comes in M7, which recreates the approval with its date.
create or replace function public.approve_establishment(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.admin_change_status(p_establishment_id, 'pending_review', 'approved', null, false, true);
  perform private.enqueue_review_email(p_establishment_id, 'establishment_approved', null);
end;
$$;

create or replace function public.return_establishment_to_draft(p_establishment_id uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.admin_change_status(p_establishment_id, 'pending_review', 'draft', p_reason, true);
  perform private.enqueue_review_email(
    p_establishment_id, 'establishment_returned', jsonb_build_object('return_reason', btrim(p_reason))
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- admin_set_listed: recreated from spec 004 for moderation only (FR-003,
-- FR-058): Horélia takes any salon out of the search, with a reason;
-- putting it in the search is the owner's (set_establishment_listed, M3).
-- ---------------------------------------------------------------------------

create or replace function public.admin_set_listed(p_establishment_id uuid, p_listed boolean, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_listed boolean;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select e.listed into v_listed from public.establishments e where e.id = p_establishment_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required';
  end if;
  if coalesce(p_listed, true) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_listed then
    perform private.set_audit_context('platform_admin', btrim(p_reason));
    update public.establishments set listed = false where id = p_establishment_id;
    perform private.write_audit(
      p_establishment_id, 'establishment.listed_changed', 'establishments', p_establishment_id,
      jsonb_build_object('listed', true), jsonb_build_object('listed', false)
    );
    perform private.clear_audit_context();
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function private.onboarding_recommended_done(uuid, uuid, text) from public, anon, authenticated, service_role;
revoke execute on function private.onboarding_return_reason(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.onboarding_status_at(uuid, text) from public, anon, authenticated, service_role;
revoke execute on function private.enqueue_review_email(uuid, public.notification_kind, jsonb) from public, anon, authenticated, service_role;
revoke execute on function public.get_onboarding_state(uuid) from public, anon, service_role;
revoke execute on function public.skip_onboarding_item(uuid, text, boolean) from public, anon, service_role;
revoke execute on function public.submit_establishment_for_review(uuid) from public, anon, service_role;
revoke execute on function public.approve_establishment(uuid) from public, anon, service_role;
revoke execute on function public.return_establishment_to_draft(uuid, text) from public, anon, service_role;
revoke execute on function public.admin_set_listed(uuid, boolean, text) from public, anon, service_role;

grant execute on function public.get_onboarding_state(uuid) to authenticated;
grant execute on function public.skip_onboarding_item(uuid, text, boolean) to authenticated;
grant execute on function public.submit_establishment_for_review(uuid) to authenticated;
grant execute on function public.approve_establishment(uuid) to authenticated;
grant execute on function public.return_establishment_to_draft(uuid, text) to authenticated;
grant execute on function public.admin_set_listed(uuid, boolean, text) to authenticated;

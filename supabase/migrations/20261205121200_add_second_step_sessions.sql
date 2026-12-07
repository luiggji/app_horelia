-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), security review F94, M1 and B3: the lock of 5 errors (FR-025) could
-- be bypassed by calling the verify of Auth straight, as any token aal2 with
-- a totp in its amr passed. Now the second step of a session is the one the
-- function second-step recorded after a right code (of the app or a
-- recovery code): private.second_step_ok asks, besides the aal2 with a
-- recent totp, a mark for the session of the token and the caller. The mark
-- goes when she signs out everywhere, when her factor is zeroed (B3: the
-- sessions aal2 already issued stop passing) and with her account (rule 12,
-- in the summary and in the copy of her data); a daily job removes the
-- marks of sessions Auth no longer has. The contract (names and columns) is
-- shared with the front of the functions (F95).
-- FR-023, FR-025, FR-026, FR-029, FR-050.

-- ---------------------------------------------------------------------------
-- The table (no access by the API; written only by the function below)
-- ---------------------------------------------------------------------------

create table private.second_step_sessions (
  session_id uuid primary key,
  profile_id uuid not null references public.profiles (id),
  verified_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index second_step_sessions_profile_idx on private.second_step_sessions (profile_id);
alter table private.second_step_sessions enable row level security;
revoke all on private.second_step_sessions from public, anon, authenticated, service_role;
create trigger second_step_sessions_set_updated_at
  before update on private.second_step_sessions
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- The mark, by the function second-step (service role) after each right
-- code: only a session of that account, alive in Auth.
-- ---------------------------------------------------------------------------

create function public.record_second_step_session(p_profile_id uuid, p_session_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_profile_id is null or p_session_id is null then
    raise exception 'invalid_request';
  end if;
  perform private.assert_profile_active(p_profile_id);
  if not exists (select 1 from auth.sessions s where s.id = p_session_id and s.user_id = p_profile_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  insert into private.second_step_sessions (session_id, profile_id, verified_at)
  values (p_session_id, p_profile_id, now())
  on conflict (session_id) do update set verified_at = excluded.verified_at
  where private.second_step_sessions.profile_id = excluded.profile_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- The second step (FR-023, FR-025): aal2, a TOTP of less than 30 days in the
-- amr of the token, and the mark of the function for this session. Recreated
-- from M5.
-- ---------------------------------------------------------------------------

create or replace function private.second_step_ok()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select auth.jwt()) ->> 'aal', '') = 'aal2'
    and exists (
      select 1
      from jsonb_array_elements(case when jsonb_typeof((select auth.jwt()) -> 'amr') = 'array'
        then (select auth.jwt()) -> 'amr' else '[]'::jsonb end) a
      where a ->> 'method' = 'totp'
        and a ->> 'timestamp' ~ '^[0-9]+$'
        and to_timestamp((a ->> 'timestamp')::bigint) > now() - interval '30 days'
    )
    and exists (
      select 1 from private.second_step_sessions m
      where m.profile_id = (select auth.uid())
        and (select auth.jwt()) ->> 'session_id' ~ '^[0-9a-f-]{36}$'
        and m.session_id = ((select auth.jwt()) ->> 'session_id')::uuid
    );
$$;

-- ---------------------------------------------------------------------------
-- The marks go: "Sair de todos os lugares" (recreated from M5), the factor
-- zeroed (B3; recreated from M5) and the account deleted (recreated from
-- 20261205121100).
-- ---------------------------------------------------------------------------

create or replace function public.sign_out_everywhere()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  insert into private.account_sign_outs (profile_id, signed_out_at)
  values (v_uid, clock_timestamp())
  on conflict (profile_id) do update set signed_out_at = excluded.signed_out_at;
  update private.shared_device_sessions set ended_at = now() where profile_id = v_uid and ended_at is null;
  delete from private.second_step_sessions where profile_id = v_uid;
  perform private.set_audit_context('self');
  perform private.write_audit(null, 'session.signed_out_everywhere', 'profiles', v_uid, null, null);
  perform private.clear_audit_context();
end;
$$;

create or replace function private.reset_second_factor(p_profile_id uuid, p_reason text, p_actor uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request uuid;
begin
  if p_profile_id is null then
    raise exception 'invalid_request';
  end if;
  delete from private.second_factor_recovery_codes where profile_id = p_profile_id;
  delete from private.second_factor_attempts where profile_id = p_profile_id;
  -- B3: no session of hers keeps the second step done before the reset.
  delete from private.second_step_sessions where profile_id = p_profile_id;
  select r.id into v_request from private.second_factor_reset_requests r
  where r.profile_id = p_profile_id and r.done_at is null
  order by r.created_at desc limit 1
  for update;
  insert into public.audit_log (establishment_id, actor_id, actor_capacity, action, table_name, record_id, old_data, new_data, reason)
  values (
    null, p_actor,
    case when v_request is not null and p_actor is distinct from p_profile_id then 'platform_admin' else 'self' end,
    'second_factor.reset', 'profiles', p_profile_id, null, null,
    left(nullif(btrim(coalesce(p_reason, '')), ''), 300)
  );
  if v_request is not null and p_actor is distinct from p_profile_id then
    update private.second_factor_reset_requests set done_at = now()
    where profile_id = p_profile_id and done_at is null;
    insert into public.notifications (establishment_id, audience, recipient_profile_id, kind, deliver_at, payload, dedupe_key)
    values (null, 'invitee', p_profile_id, 'second_factor_reset', now(), '{}'::jsonb, 'second_factor_reset:' || v_request);
  end if;
end;
$$;

create or replace function private.erase_access_of_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from private.second_factor_recovery_codes where profile_id = new.id;
  delete from private.second_factor_attempts where profile_id = new.id;
  delete from private.second_factor_reset_requests where profile_id = new.id;
  delete from private.shared_device_sessions where profile_id = new.id;
  delete from private.account_sign_outs where profile_id = new.id;
  delete from private.second_step_sessions where profile_id = new.id;
  delete from public.web_push_subscriptions where profile_id = new.id;
  delete from public.onboarding_skips where profile_id = new.id;

  -- Spec 010: the invitations she made go on in the name of the salon.
  update public.notifications n
  set payload = n.payload || jsonb_build_object('invited_by_name', null),
    body = case when n.body is null then null else (
      select t.body from private.notification_text(
        n.kind, n.payload || jsonb_build_object('invited_by_name', null),
        (select e.timezone from public.establishments e where e.id = n.establishment_id)) as t
    ) end
  where n.kind = 'invitation_sent'
    and nullif(n.payload ->> 'invitation_id', '')::uuid in (
      select i.id from public.invitations i where i.invited_by = new.id
    );
  update public.invitations set invited_by = null where invited_by = new.id;
  return null;
end;
$$;

-- The summary of the deletion (recreated from 20261205121100): the second
-- factor that goes with the account counts her marks of the second step.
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
    ),
    -- Spec 010: her second factor (the factor, the recovery codes and the
    -- marks of the second step) and the browsers with notices of the panel
    -- go with the account.
    'second_factor', exists (
      select 1 from auth.mfa_factors f where f.user_id = v_uid and f.factor_type = 'totp' and f.status = 'verified'
    ) or exists (select 1 from private.second_factor_recovery_codes c where c.profile_id = v_uid)
      or exists (select 1 from private.second_step_sessions m where m.profile_id = v_uid),
    'web_push_devices', (select count(*)::int from public.web_push_subscriptions w where w.profile_id = v_uid),
    -- Spec 010: the invitations she made that go on in the name of the salon.
    'kept_invitations', (
      select count(*)::int from public.invitations i
      join public.establishments e on e.id = i.establishment_id
      where i.invited_by = v_uid
        and (i.status = 'awaiting_confirmation' or (i.status = 'pending' and i.expires_at > now()))
        and e.status <> 'closed'
        and exists (
          select 1 from public.memberships m
          where m.establishment_id = i.establishment_id and m.profile_id <> v_uid
            and m.role = 'owner' and m.status = 'active'
        )
    )
  );
end;
$$;

-- The copy of her data (recreated from M9): when she did the second step,
-- by session date only (no id of a session).
create or replace function private.export_access_data(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'invitations_sent', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'role', i.role, 'email', i.email_masked, 'status', i.status, 'created_at', i.created_at
      ) order by i.created_at, i.id), '[]'::jsonb)
      from public.invitations i join public.establishments e on e.id = i.establishment_id
      where i.invited_by = p_profile_id
    ),
    'invitations_received', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'role', i.role, 'email', i.email_masked, 'status', i.status, 'created_at', i.created_at
      ) order by i.created_at, i.id), '[]'::jsonb)
      from public.invitations i join public.establishments e on e.id = i.establishment_id
      where i.accepted_by = p_profile_id
        or (i.email is not null and i.email = (select lower(u.email) from auth.users u where u.id = p_profile_id))
    ),
    'establishment_terms', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'document', a.document_kind, 'version', a.document_version, 'accepted_at', a.accepted_at
      ) order by a.accepted_at, a.id), '[]'::jsonb)
      from public.establishment_terms_acceptances a join public.establishments e on e.id = a.establishment_id
      where a.profile_id = p_profile_id
    ),
    'web_push_devices', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'label', w.device_label, 'created_at', w.created_at, 'last_success_at', w.last_success_at
      ) order by w.created_at, w.id), '[]'::jsonb)
      from public.web_push_subscriptions w
      where w.profile_id = p_profile_id
    ),
    'second_factor', exists (
      select 1 from auth.mfa_factors f where f.user_id = p_profile_id and f.factor_type = 'totp' and f.status = 'verified'
    ),
    'second_step_sessions', (
      select coalesce(jsonb_agg(jsonb_build_object('verified_at', m.verified_at) order by m.verified_at), '[]'::jsonb)
      from private.second_step_sessions m
      where m.profile_id = p_profile_id
    )
  );
$$;

-- ---------------------------------------------------------------------------
-- The daily cleaning: the marks of sessions Auth no longer has. Daily,
-- 05:41 UTC.
-- ---------------------------------------------------------------------------

create function private.purge_second_step_sessions()
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  delete from private.second_step_sessions m
  where not exists (select 1 from auth.sessions s where s.id = m.session_id and s.user_id = m.profile_id);
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

select cron.schedule('second-step-sessions-purge', '41 5 * * *', $$select private.purge_second_step_sessions()$$);

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function public.record_second_step_session(uuid, uuid) from public, anon, authenticated;
grant execute on function public.record_second_step_session(uuid, uuid) to service_role;
revoke execute on function private.second_step_ok() from public, anon, authenticated, service_role;
revoke execute on function private.reset_second_factor(uuid, text, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.erase_access_of_profile() from public, anon, authenticated, service_role;
revoke execute on function private.export_access_data(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.purge_second_step_sessions() from public, anon, authenticated, service_role;
revoke execute on function public.sign_out_everywhere() from public, anon, service_role;
grant execute on function public.sign_out_everywhere() to authenticated;
revoke execute on function public.get_account_deletion_summary() from public, anon, service_role;
grant execute on function public.get_account_deletion_summary() to authenticated;

-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), security review F94, M3 (the part of the database), B1 and M2 for
-- this function: the subscription of a browser is accepted only for an
-- address https of the known push services (fcm.googleapis.com,
-- updates.push.services.mozilla.com, web.push.apple.com and the hosts that
-- end in .notify.windows.com), with no user, port other than 443 or other
-- trick in the host (refused with invalid_push_endpoint); at most 10 per
-- person, the oldest leaving; an address already of another person changes
-- of owner only with the same keys (p256dh and auth) as kept, else
-- push_subscription_taken; and only from a live session (session_ended).
-- The function dispatch-notifications checks the host and the redirects on
-- its side (F95).
-- FR-043, FR-044, FR-046.

-- Whether an address is of a known push service.
create function private.is_known_push_endpoint(p_endpoint text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select coalesce(
    (select x.host in ('fcm.googleapis.com', 'updates.push.services.mozilla.com', 'web.push.apple.com')
        or (x.host ~ '^[a-z0-9-]+(\.[a-z0-9-]+)*\.notify\.windows\.com$')
     from (select lower(substring(p_endpoint from '^https://([A-Za-z0-9.-]+)(?::443)?/')) as host) as x),
    false);
$$;

-- The subscription of this browser (US-107). Recreated from M8.
create or replace function public.register_web_push_subscription(
  p_endpoint text,
  p_p256dh text,
  p_auth text,
  p_device_label text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_row public.web_push_subscriptions;
  v_id uuid;
begin
  if exists (select 1 from public.profiles p where p.id = v_uid and p.deleted_at is not null) then
    raise exception 'account_deleted';
  end if;
  -- M2: a session ended by "Sair de todos os lugares" registers nothing.
  if not private.session_is_live() then
    raise exception 'session_ended';
  end if;
  if p_endpoint is null or p_endpoint !~ '^https://' or char_length(p_endpoint) > 2048
    or coalesce(p_p256dh, '') !~ '^[A-Za-z0-9_-]{40,140}={0,2}$'
    or coalesce(p_auth, '') !~ '^[A-Za-z0-9_-]{8,64}={0,2}$'
    or char_length(btrim(p_device_label)) > 60 then
    raise exception 'invalid_request';
  end if;
  -- M3: only the known push services.
  if not private.is_known_push_endpoint(p_endpoint) then
    raise exception 'invalid_push_endpoint';
  end if;

  select * into v_row from public.web_push_subscriptions w where w.endpoint = p_endpoint for update;
  if v_row.id is not null then
    -- B1: another person in the same browser takes the address only with
    -- the same keys (the browser of both); else it is not hers.
    if v_row.profile_id <> v_uid and (v_row.p256dh <> p_p256dh or v_row.auth_secret <> p_auth) then
      raise exception 'push_subscription_taken';
    end if;
    update public.web_push_subscriptions
    set profile_id = v_uid, p256dh = p_p256dh, auth_secret = p_auth,
      device_label = nullif(btrim(p_device_label), ''), failure_count = 0
    where id = v_row.id
    returning id into v_id;
  else
    insert into public.web_push_subscriptions (profile_id, endpoint, p256dh, auth_secret, device_label)
    values (v_uid, p_endpoint, p_p256dh, p_auth, nullif(btrim(p_device_label), ''))
    returning id into v_id;
  end if;

  -- At most 10 browsers per person: the oldest leave.
  delete from public.web_push_subscriptions w
  where w.profile_id = v_uid and w.id in (
    select x.id from public.web_push_subscriptions x
    where x.profile_id = v_uid
    order by x.created_at desc, x.id desc
    offset 10
  ) and w.id <> v_id;
  return jsonb_build_object('id', v_id);
end;
$$;

revoke execute on function private.is_known_push_endpoint(text) from public, anon, authenticated, service_role;
revoke execute on function public.register_web_push_subscription(text, text, text, text) from public, anon, service_role;
grant execute on function public.register_web_push_subscription(text, text, text, text) to authenticated;

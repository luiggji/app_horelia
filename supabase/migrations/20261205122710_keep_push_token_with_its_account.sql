-- Pre-beta security audit (F105): the code of a phone (the Firebase
-- registration token) no longer changes owner when another account sends
-- it. A code of another active account is refused with push_token_taken,
-- as the browsers of the panel already are (push_subscription_taken,
-- 20261205121400); the code of a deleted account still moves. The app of
-- the client deletes its code when an account signs out (spec 006, R5), so
-- the next account on the same phone gets a new one and never meets this
-- refusal. Changes spec 006 FR-019 ("the same code with another account
-- moves to her"). Recreated from 20261201120000, the only definition; the
-- check sits in the same statement as the write, so two accounts sending
-- the same code at once cannot both take it.
-- Refs: 006 FR-019, FR-022; audit F105.

create or replace function public.register_push_device(p_token text, p_flavor text, p_app_version text default null)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_version text := case when p_app_version ~ '^[0-9A-Za-z.+-]{1,32}$' then p_app_version end;
  v_id uuid;
begin
  perform private.assert_profile_active(v_uid);
  if p_token is null or p_token !~ '^[A-Za-z0-9_:-]+$' or char_length(p_token) not between 20 and 4096 then
    raise exception 'invalid_push_token';
  end if;
  if p_flavor is null or p_flavor not in ('dev', 'stg', 'prod') then
    raise exception 'invalid_push_flavor';
  end if;

  -- One registration of an account at a time, so the limit of 10 holds.
  perform pg_advisory_xact_lock(hashtextextended('push_devices:' || v_uid, 0));

  insert into public.push_devices as d (profile_id, token, platform, app_flavor, app_version, last_seen_at)
  values (v_uid, p_token, 'android', p_flavor, v_version, now())
  on conflict (token) do update
  set id = case when d.profile_id = excluded.profile_id then d.id else gen_random_uuid() end,
    created_at = case when d.profile_id = excluded.profile_id then d.created_at else now() end,
    profile_id = excluded.profile_id,
    app_flavor = excluded.app_flavor,
    app_version = excluded.app_version,
    last_seen_at = excluded.last_seen_at
  -- The code moves only from a deleted account; one of another active
  -- account stays hers (audit F105).
  where d.profile_id = excluded.profile_id
    or exists (select 1 from public.profiles p where p.id = d.profile_id and p.deleted_at is not null)
  returning d.id into v_id;
  if v_id is null then
    raise exception 'push_token_taken';
  end if;

  delete from public.push_devices x
  where x.id in (
    select y.id from public.push_devices y
    where y.profile_id = v_uid
    order by (y.id = v_id) desc, y.last_seen_at desc, y.created_at desc, y.id
    offset 10
  );

  return jsonb_build_object('device_id', v_id);
end;
$$;

revoke execute on function public.register_push_device(text, text, text) from public, anon, service_role;
grant execute on function public.register_push_device(text, text, text) to authenticated;

-- Spec 006 (push on Android and preferences), migration M1: the devices that
-- receive push. The device code (the Firebase registration token) is a
-- secret: no API role reads the table, not even the account that owns the
-- row; everything goes through the functions below (contracts/policies.md).
-- Forgetting a device is deleting its row (research R4).
-- US-062; FR-019, FR-022, FR-023, FR-024, FR-046; research R4, R5, R13.

-- ---------------------------------------------------------------------------
-- push_devices: one row per install of the app with an account signed in and
-- notifications allowed. Of the account, like profiles: no establishment_id.
-- ---------------------------------------------------------------------------

create table public.push_devices (
  -- Goes in each push, so the phone shows only what belongs to the account
  -- signed in there (research R5). A new id when the code moves to another
  -- account.
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  token text not null,
  platform text not null,
  app_flavor text not null,
  app_version text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  constraint push_devices_token_key unique (token),
  -- The format of a Firebase registration code (security review, finding 2).
  constraint push_devices_token_format check (token ~ '^[A-Za-z0-9_:-]+$' and char_length(token) between 20 and 4096),
  constraint push_devices_platform check (platform = 'android'),
  constraint push_devices_app_flavor check (app_flavor in ('dev', 'stg', 'prod')),
  constraint push_devices_app_version_format check (app_version ~ '^[0-9A-Za-z.+-]{1,32}$')
);

comment on table public.push_devices is
  'Devices of an account that receive push (spec 006). The token is a secret: '
  'no API role reads it; only the functions of this spec write it and only the '
  'service role gets it, through claim_notification_deliveries.';

create index push_devices_profile_idx on public.push_devices (profile_id);
create index push_devices_last_seen_idx on public.push_devices (last_seen_at);

create trigger push_devices_set_updated_at
  before update on public.push_devices
  for each row execute function private.set_updated_at();

-- RLS on, no policy and no grant to anon or authenticated, like
-- notification_deliveries (FR-023).
alter table public.push_devices enable row level security;

-- ---------------------------------------------------------------------------
-- For the app of the client (authenticated)
-- ---------------------------------------------------------------------------

-- Called at each opening of the app with an account signed in and
-- notifications allowed, and right after signing in (FR-019, FR-022). The
-- same code with the same account keeps its id; the same code with another
-- account moves to her with a new id, in the same statement. Up to 10
-- devices per account: the one not seen for longest goes. Never returns the
-- code. A code outside the Firebase format (letters, digits, '_', '-' and
-- ':', 20 to 4096 characters) is refused; an app version outside
-- '0.1.0+1'-like text (up to 32 characters) is kept as null.
create function public.register_push_device(p_token text, p_flavor text, p_app_version text default null)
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
  returning d.id into v_id;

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

-- Called before "Sair da conta", when the permission is gone from the phone
-- and when she turns everything off on the device. Deletes only a device of
-- the caller; one of another account or one that does not exist changes
-- nothing and says nothing. A deleted account may call it (it gives access
-- to nothing).
create function public.unregister_push_device(p_device_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  delete from public.push_devices d where d.id = p_device_id and d.profile_id = v_uid;
end;
$$;

-- ---------------------------------------------------------------------------
-- For the sending function (service role)
-- ---------------------------------------------------------------------------

-- Firebase answered that the code no longer exists (FR-022, SC-007).
create function public.forget_push_device(p_device_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.push_devices d where d.id = p_device_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Internal: devices not seen for 90 days (research R13). M4 schedules it.
-- ---------------------------------------------------------------------------

create function private.purge_stale_push_devices(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  delete from public.push_devices d where d.last_seen_at < p_now - interval '90 days';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke all on public.push_devices from anon, authenticated;

revoke execute on function public.register_push_device(text, text, text) from public, anon;
revoke execute on function public.unregister_push_device(uuid) from public, anon;
revoke execute on function public.forget_push_device(uuid) from public, anon, authenticated;
revoke execute on function private.purge_stale_push_devices(timestamptz) from public, anon, authenticated, service_role;

grant execute on function public.register_push_device(text, text, text) to authenticated;
grant execute on function public.unregister_push_device(uuid) to authenticated;
grant execute on function public.forget_push_device(uuid) to service_role;

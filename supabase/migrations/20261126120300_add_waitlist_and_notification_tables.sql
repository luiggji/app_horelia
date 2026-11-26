-- Spec 005 (agenda and booking), migration M4: the waitlist, the default
-- reminder lead of an account, the notices and their deliveries per outside
-- channel, the channels switched on (Q2) and the pgmq queue of the openings
-- of the agenda (research R16). The functions come in M6, M8 and M9.
-- FR-040, FR-045, FR-049, FR-050; research R14, R16, R18.

-- ---------------------------------------------------------------------------
-- waitlist_entries: one entry per day; "expired" is computed (research R16)
-- ---------------------------------------------------------------------------

create table public.waitlist_entries (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  client_profile_id uuid not null references public.profiles (id),
  -- The day, in the time zone of the salon.
  local_date date not null,
  periods public.day_period[] not null,
  -- The request, in the format of p_lines (contracts/rpc-cliente.md).
  lines jsonb not null,
  status public.waitlist_status not null default 'active',
  last_offered_at timestamptz,
  last_offered_slots timestamptz[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint waitlist_entries_periods_required check (cardinality(periods) between 1 and 3),
  constraint waitlist_entries_lines_shape check (
    jsonb_typeof(lines) = 'array' and jsonb_array_length(lines) between 1 and 5
  )
);

comment on table public.waitlist_entries is
  'Waitlist of a client in a salon, one entry per local day (spec 005, research R16).';

create unique index waitlist_entries_active_key
  on public.waitlist_entries (client_profile_id, establishment_id, local_date) where status = 'active';
create index waitlist_entries_establishment_date_idx
  on public.waitlist_entries (establishment_id, local_date) where status = 'active';

create trigger waitlist_entries_guard_open
  before insert or update on public.waitlist_entries
  for each row execute function private.guard_establishment_open();
create trigger waitlist_entries_set_updated_at
  before update on public.waitlist_entries
  for each row execute function private.set_updated_at();

-- An active entry whose day already ended in the time zone of the salon.
create function private.waitlist_is_expired(p_entry public.waitlist_entries, p_now timestamptz)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_entry.status = 'active'
    and p_entry.local_date < (
      select private.local_date(p_now, e.timezone) from public.establishments e where e.id = p_entry.establishment_id
    );
$$;

alter table public.appointments
  add constraint appointments_waitlist_entry_fkey foreign key (waitlist_entry_id) references public.waitlist_entries (id);

-- ---------------------------------------------------------------------------
-- profile_notification_preferences: of the account, like profiles (CLI-62)
-- ---------------------------------------------------------------------------

create table public.profile_notification_preferences (
  profile_id uuid primary key references public.profiles (id),
  reminder_lead public.reminder_lead not null default 'hours_24',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger profile_notification_preferences_set_updated_at
  before update on public.profile_notification_preferences
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- notifications: each notice once, whatever the channel (research R14). No
-- closed-salon guard: the notices of a closing must still go out.
-- ---------------------------------------------------------------------------

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  audience public.notification_audience not null,
  recipient_profile_id uuid references public.profiles (id),
  kind public.notification_kind not null,
  appointment_id uuid references public.appointments (id),
  waitlist_entry_id uuid references public.waitlist_entries (id),
  deliver_at timestamptz not null,
  status public.notification_status not null default 'scheduled',
  delivered_at timestamptz,
  read_at timestamptz,
  -- Written on delivery, in pt-BR (research R17).
  title text,
  body text,
  -- The data of the text: no note, no data of another client.
  payload jsonb not null default '{}',
  dedupe_key text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint notifications_dedupe_key unique (dedupe_key),
  constraint notifications_recipient check ((audience = 'client') = (recipient_profile_id is not null)),
  constraint notifications_delivered_pair check ((status = 'delivered') = (delivered_at is not null)),
  constraint notifications_read_after_delivery check (read_at is null or delivered_at is not null)
);

create index notifications_recipient_delivered_idx
  on public.notifications (recipient_profile_id, delivered_at desc) where status = 'delivered';
create index notifications_scheduled_idx
  on public.notifications (status, deliver_at) where status = 'scheduled';
create index notifications_appointment_idx on public.notifications (appointment_id);
create index notifications_waitlist_entry_idx on public.notifications (waitlist_entry_id);

create trigger notifications_set_updated_at
  before update on public.notifications
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- notification_deliveries: each sending by an outside channel. No address,
-- text or name (FR-050): the sending function reads the address at the
-- moment. Kept for 90 days. No API role reads it.
-- ---------------------------------------------------------------------------

create table public.notification_deliveries (
  -- The idempotency key sent to the provider.
  id uuid primary key default gen_random_uuid(),
  notification_id uuid not null references public.notifications (id) on delete cascade,
  establishment_id uuid not null references public.establishments (id),
  channel public.delivery_channel not null,
  status public.delivery_status not null default 'queued',
  attempts smallint not null default 0,
  next_attempt_at timestamptz not null default now(),
  provider_message_id text,
  last_error_code text,
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint notification_deliveries_channel_key unique (notification_id, channel),
  constraint notification_deliveries_attempts_range check (attempts between 0 and 6),
  constraint notification_deliveries_error_code_format check (last_error_code ~ '^[a-z0-9_]{1,40}$'),
  constraint notification_deliveries_provider_id_length check (char_length(provider_message_id) <= 200)
);

create index notification_deliveries_pending_idx on public.notification_deliveries (status, next_attempt_at);
create index notification_deliveries_created_idx on public.notification_deliveries (created_at);

create trigger notification_deliveries_set_updated_at
  before update on public.notification_deliveries
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- private.notification_channels: which channels are on (Q2, research R18).
-- The owner switches one with private.set_notification_channel (M8).
-- ---------------------------------------------------------------------------

create table private.notification_channels (
  channel text primary key,
  enabled boolean not null default false,
  daily_cap int,
  enabled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint notification_channels_channel check (channel in ('in_app', 'email', 'whatsapp', 'push')),
  constraint notification_channels_in_app_always check (channel <> 'in_app' or enabled),
  constraint notification_channels_daily_cap check (daily_cap > 0)
);

insert into private.notification_channels (channel, enabled, daily_cap, enabled_at)
values ('in_app', true, null, now()), ('email', false, 80, null), ('whatsapp', false, null, null), ('push', false, null, null);

create trigger notification_channels_set_updated_at
  before update on private.notification_channels
  for each row execute function private.set_updated_at();

alter table private.notification_channels enable row level security;

-- ---------------------------------------------------------------------------
-- The queue of the openings of the agenda (research R16): written by
-- triggers, read by the waitlist job (M9). In the pgmq schema, out of the API.
-- ---------------------------------------------------------------------------

select pgmq.create('agenda_openings');

-- ---------------------------------------------------------------------------
-- RLS (contracts/policies.md)
-- ---------------------------------------------------------------------------

alter table public.waitlist_entries enable row level security;
alter table public.profile_notification_preferences enable row level security;
alter table public.notifications enable row level security;
alter table public.notification_deliveries enable row level security;

create policy waitlist_entries_select_own on public.waitlist_entries
  for select to authenticated
  using (client_profile_id = (select auth.uid()));

create policy notification_preferences_select_own on public.profile_notification_preferences
  for select to authenticated
  using (profile_id = (select auth.uid()));

-- The notices for the salon have no read through the API (e-mail only).
create policy notifications_select_own on public.notifications
  for select to authenticated
  using (audience = 'client' and recipient_profile_id = (select auth.uid()) and status = 'delivered');

grant select on public.waitlist_entries to authenticated;
grant select on public.profile_notification_preferences to authenticated;
grant select on public.notifications to authenticated;
-- notification_deliveries: no grant to any API role; only the functions of
-- the service role read it (M8).

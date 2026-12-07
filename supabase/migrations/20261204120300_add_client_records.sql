-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M4: the note of the salon on a record, the table of the
-- merge requests (its functions come in M8), who sees which record, and the
-- functions of the record in Negócios: list and search, the record with its
-- numbers and history, creating a record without an account, correcting it
-- and saving the note (contracts/rpc-salao.md, "Fichas"; research R11, R14,
-- R16). FR-015 to FR-020, FR-022, FR-034; US-084.
--
-- Never a function here looks for accounts of Horélia (choice 5): a phone
-- leads only to a record the salon already has, so an account that never
-- booked in the salon answers as any phone (SC-006).

-- ---------------------------------------------------------------------------
-- Tables (RLS on, no policy, no grant: only the functions read and write
-- them, contracts/policies.md)
-- ---------------------------------------------------------------------------

create table public.client_notes (
  client_id uuid primary key,
  establishment_id uuid not null references public.establishments (id),
  body text not null,
  -- Who changed it last; goes to null with the deletion of that account (M9).
  updated_by uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint client_notes_client_fkey foreign key (establishment_id, client_id)
    references public.clients (establishment_id, id),
  constraint client_notes_body_length check (char_length(body) >= 1)
);

comment on table public.client_notes is
  'The note of the salon on a client record (spec 008, US-084). Up to 500 characters when edited (a merge may join two). '
  'Read and written only by functions; the text never goes to the history.';

create table public.client_merge_requests (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  unlinked_client_id uuid not null,
  linked_client_id uuid not null,
  -- The account that answers (the account of linked_client_id).
  profile_id uuid not null references public.profiles (id),
  status public.client_merge_status not null default 'pending',
  -- Goes to null with the deletion of that account (M9).
  requested_by uuid,
  requested_at timestamptz not null default now(),
  expires_at timestamptz not null,
  responded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint client_merge_requests_unlinked_fkey foreign key (establishment_id, unlinked_client_id)
    references public.clients (establishment_id, id),
  constraint client_merge_requests_linked_fkey foreign key (establishment_id, linked_client_id)
    references public.clients (establishment_id, id),
  constraint client_merge_requests_pair check (unlinked_client_id <> linked_client_id),
  constraint client_merge_requests_expiry check (expires_at = requested_at + interval '7 days'),
  constraint client_merge_requests_responded check ((status in ('accepted', 'declined')) = (responded_at is not null))
);

comment on table public.client_merge_requests is
  'Requests of a salon to join a record without an account to the record of an account (spec 008, US-086). '
  '"Expired" is a pending request past expires_at. Read and written only by functions.';

-- One open request per record without an account.
create unique index client_merge_requests_one_open on public.client_merge_requests (unlinked_client_id)
  where status = 'pending';
create index client_merge_requests_linked_idx on public.client_merge_requests (linked_client_id, requested_at desc);
create index client_merge_requests_unlinked_idx on public.client_merge_requests (unlinked_client_id, requested_at desc);
create index client_merge_requests_profile_idx on public.client_merge_requests (profile_id);

alter table public.client_notes enable row level security;
alter table public.client_merge_requests enable row level security;

create trigger client_notes_guard_open
  before insert or update on public.client_notes
  for each row execute function private.guard_establishment_open();
create trigger client_notes_set_updated_at
  before update on public.client_notes
  for each row execute function private.set_updated_at();
create trigger client_merge_requests_guard_open
  before insert or update on public.client_merge_requests
  for each row execute function private.guard_establishment_open();
create trigger client_merge_requests_set_updated_at
  before update on public.client_merge_requests
  for each row execute function private.set_updated_at();

-- History of the note: that it changed, never the text (FR-031).
create function private.audit_client_notes()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.client_notes := case when tg_op = 'DELETE' then old else new end;
begin
  if tg_op = 'UPDATE' and new.body is not distinct from old.body then
    return null;
  end if;
  perform private.write_audit(
    v_row.establishment_id, 'client.note_changed', 'clients', v_row.client_id, null,
    jsonb_build_object('fields', jsonb_build_array('note'), 'deleted', tg_op = 'DELETE')
  );
  return null;
end;
$$;

create trigger client_notes_audit
  after insert or update or delete on public.client_notes
  for each row execute function private.audit_client_notes();

-- ---------------------------------------------------------------------------
-- Limits of what comes in (the lesson of the review of spec 009: every text
-- and every list that comes in has a size)
-- ---------------------------------------------------------------------------

create function private.client_record_limits(
  out name_max_length int,
  out note_max_length int,
  out query_max_length int,
  out list_max_limit int,
  out history_page int
)
returns record
language sql
immutable
set search_path = ''
as $$
  select 80, 500, 100, 50, 50;
$$;

-- ---------------------------------------------------------------------------
-- Who sees a record (research R16): owner and manager every record of the
-- salon; a professional the records with at least one appointment with a
-- service of hers, in any status (the rule of my_client_ids_as_staff of spec
-- 005). A merged record is seen through the record it went to (its
-- appointments moved there). An unknown record, a record of another salon
-- and a record out of the reach of the professional answer not_found, the
-- same.
-- ---------------------------------------------------------------------------

create function private.client_record_access(
  p_client_id uuid,
  out establishment_id uuid,
  out role text,
  out staff_member_id uuid
)
returns record
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_client public.clients;
begin
  select * into v_client from public.clients c where c.id = p_client_id;
  if v_client.id is not null then
    select m.role::text into role from public.memberships m
    where m.establishment_id = v_client.establishment_id and m.profile_id = v_uid and m.status = 'active';
  end if;
  if role is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  establishment_id := v_client.establishment_id;
  select s.id into staff_member_id from public.staff_members s
  where s.establishment_id = v_client.establishment_id and s.profile_id = v_uid and s.active;
  if role = 'professional' and (staff_member_id is null or not exists (
    select 1 from public.appointments a
    join public.appointment_items i on i.appointment_id = a.id
    where a.establishment_id = v_client.establishment_id
      and a.client_id = coalesce(v_client.merged_into_client_id, v_client.id)
      and i.staff_member_id = client_record_access.staff_member_id
  )) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Pieces of the answers
-- ---------------------------------------------------------------------------

-- A record as the screens show it (get_salon_client -> client).
create function private.client_json(p_client_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', c.id,
    'establishment_id', c.establishment_id,
    'timezone', e.timezone,
    'name', k ->> 'name',
    'whatsapp_e164', k ->> 'whatsapp_e164',
    'has_app', c.profile_id is not null,
    'account_deleted', (k ->> 'account_deleted')::boolean,
    'since', c.first_booked_at
  )
  from public.clients c
  join public.establishments e on e.id = c.establishment_id
  cross join lateral private.client_contact(c.id) as k
  where c.id = p_client_id;
$$;

-- The note as the screens show it, or null.
create function private.client_note_json(p_client_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'body', n.body,
    'updated_at', n.updated_at,
    'updated_by_name', (select p.full_name from public.profiles p where p.id = n.updated_by)
  )
  from public.client_notes n
  where n.client_id = p_client_id;
$$;

-- The alive record of the salon whose phone is p_phone: a record without
-- an account with that phone, or the record of an account whose current
-- phone it is (never an account without a record in the salon).
create function private.client_by_phone(p_establishment_id uuid, p_phone text)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select x.id from (
    select c.id, 1 as rank, c.created_at from public.clients c
    where c.establishment_id = p_establishment_id and c.profile_id is null and c.phone_e164 = p_phone
      and c.erased_at is null and c.merged_into_client_id is null
    union all
    select c.id, 2, c.created_at from public.clients c
    join public.profiles p on p.id = c.profile_id
    where c.establishment_id = p_establishment_id and p.phone_e164 = p_phone and p.deleted_at is null
  ) as x
  order by x.rank, x.created_at, x.id
  limit 1;
$$;

-- The suggested pair of a record (choice 3): in the same salon, one record
-- without an account and one with, the phone of the first equal to the
-- current phone of the account. Null when there is none.
create function private.client_merge_pair(p_client_id uuid, out unlinked_client_id uuid, out linked_client_id uuid)
returns record
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_client public.clients;
  v_phone text;
begin
  select * into v_client from public.clients c where c.id = p_client_id;
  if v_client.id is null or v_client.erased_at is not null or v_client.merged_into_client_id is not null then
    return;
  end if;
  if v_client.profile_id is null then
    select c.id into linked_client_id
    from public.clients c join public.profiles p on p.id = c.profile_id
    where c.establishment_id = v_client.establishment_id and p.phone_e164 = v_client.phone_e164 and p.deleted_at is null
    order by c.created_at, c.id limit 1;
    if linked_client_id is not null then
      unlinked_client_id := v_client.id;
    end if;
  else
    select p.phone_e164 into v_phone from public.profiles p where p.id = v_client.profile_id and p.deleted_at is null;
    select c.id into unlinked_client_id
    from public.clients c
    where c.establishment_id = v_client.establishment_id and c.profile_id is null and c.phone_e164 = v_phone
      and c.erased_at is null and c.merged_into_client_id is null;
    if unlinked_client_id is not null then
      linked_client_id := v_client.id;
    end if;
  end if;
end;
$$;

-- The state of a request as shown (data-model.md): a pending request past
-- its expires_at is expired; nothing changes it in the table.
create function private.merge_request_state(p_request public.client_merge_requests, p_now timestamptz)
returns text
language sql
stable
set search_path = ''
as $$
  select case
    when p_request.status = 'pending' and p_now >= p_request.expires_at then 'expired'
    else p_request.status::text
  end;
$$;

-- When the same pair may be asked again: 30 days after a refusal or an
-- expiry (research R13).
create function private.merge_next_request_at(p_request public.client_merge_requests)
returns timestamptz
language sql
immutable
set search_path = ''
as $$
  select greatest(coalesce(p_request.responded_at, p_request.expires_at), p_request.expires_at) + interval '30 days';
$$;

-- The merge block of the record (owner and manager): suggested, pending,
-- expired, declined, accepted or none, with the other record and the dates.
create function private.client_merge_json(p_client_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_request public.client_merge_requests;
  v_state text;
  v_pair record := private.client_merge_pair(p_client_id);
  v_other uuid;
begin
  select * into v_request from public.client_merge_requests r
  where r.unlinked_client_id = p_client_id or r.linked_client_id = p_client_id
  order by r.requested_at desc, r.id desc limit 1;
  if v_request.id is not null then
    v_state := private.merge_request_state(v_request, p_now);
    v_other := case when v_request.unlinked_client_id = p_client_id then v_request.linked_client_id else v_request.unlinked_client_id end;
    if v_state = 'pending' or v_state = 'accepted'
      or (v_state in ('expired', 'declined') and p_now < private.merge_next_request_at(v_request)) then
      return jsonb_build_object(
        'state', v_state,
        'other_client_id', v_other,
        'other_name', private.client_contact(v_other) ->> 'name',
        'expires_at', case when v_state in ('pending', 'expired') then v_request.expires_at end,
        'next_request_at', case when v_state in ('expired', 'declined') then private.merge_next_request_at(v_request) end
      );
    end if;
  end if;
  v_other := case when v_pair.unlinked_client_id = p_client_id then v_pair.linked_client_id else v_pair.unlinked_client_id end;
  return jsonb_build_object(
    'state', case when v_other is null then 'none' else 'suggested' end,
    'other_client_id', v_other,
    'other_name', private.client_contact(v_other) ->> 'name',
    'expires_at', null,
    'next_request_at', null
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- list_salon_clients: the alive records of the salon, the last visit first
-- (without a visit at the end, by name), with search by a piece of the name
-- without accents and capitals, or by the digits of the phone, from 2
-- characters. The cursor carries the last visit, the id and, for the records
-- without a visit, the folded name it was ordered by.
-- ---------------------------------------------------------------------------

create function public.list_salon_clients(
  p_establishment_id uuid,
  p_query text default null,
  p_cursor jsonb default null,
  p_limit int default 30
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.require_salon_member(p_establishment_id, '{owner,manager,professional}');
  v_limit int := coalesce(p_limit, 30);
  v_query text := btrim(p_query);
  v_fold text;
  v_digits text;
  v_cursor_visit timestamptz;
  v_cursor_id uuid;
  v_cursor_name text;
  v_has_cursor boolean := p_cursor is not null and p_cursor <> 'null'::jsonb;
  v_rows jsonb;
  v_count int;
begin
  if v_limit < 1 or v_limit > (private.client_record_limits()).list_max_limit
    or char_length(p_query) > (private.client_record_limits()).query_max_length then
    raise exception 'invalid_request';
  end if;
  if v_has_cursor then
    begin
      if jsonb_typeof(p_cursor) <> 'object' then
        raise exception 'invalid_request';
      end if;
      v_cursor_visit := (p_cursor ->> 'last_visit_at')::timestamptz;
      v_cursor_id := (p_cursor ->> 'client_id')::uuid;
      v_cursor_name := coalesce(p_cursor ->> 'name', '');
    exception when others then
      raise exception 'invalid_request';
    end;
    if v_cursor_id is null or char_length(v_cursor_name) > 200 then
      raise exception 'invalid_request';
    end if;
  end if;
  if char_length(v_query) >= 2 then
    v_fold := private.search_fold(v_query);
    v_digits := nullif(regexp_replace(v_query, '[^0-9]', '', 'g'), '');
    if char_length(v_digits) < 2 then
      v_digits := null;
    end if;
  end if;

  with records as (
    select c.id, c.profile_id, c.phone_e164 as own_phone,
      k ->> 'name' as name, k ->> 'whatsapp_e164' as whatsapp,
      coalesce(private.search_fold(k ->> 'name'), '') as fold_name,
      (
        select max(a.starts_at) from public.appointments a
        where a.establishment_id = c.establishment_id and a.client_id = c.id and a.status = 'completed'
          and (v_ctx.role <> 'professional' or exists (
            select 1 from public.appointment_items i where i.appointment_id = a.id and i.staff_member_id = v_ctx.staff_member_id))
      ) as last_visit_at
    from public.clients c
    left join public.profiles p on p.id = c.profile_id
    cross join lateral private.client_contact(c.id) as k
    where c.establishment_id = p_establishment_id
      and c.erased_at is null and c.merged_into_client_id is null
      and (c.profile_id is null or p.deleted_at is null)
      and (v_ctx.role <> 'professional' or (v_ctx.staff_member_id is not null and c.id in (
        select a.client_id from public.appointments a
        join public.appointment_items i on i.appointment_id = a.id
        where a.establishment_id = p_establishment_id and i.staff_member_id = v_ctx.staff_member_id)))
  ),
  matched as (
    select r.* from records r
    where (v_fold is null and v_digits is null)
      or (v_fold is not null and strpos(r.fold_name, v_fold) > 0)
      or (v_digits is not null and strpos(regexp_replace(coalesce(r.whatsapp, ''), '[^0-9]', '', 'g'), v_digits) > 0)
  ),
  page as (
    select m.* from matched m
    where not v_has_cursor
      or (v_cursor_visit is not null and (
            m.last_visit_at < v_cursor_visit
            or (m.last_visit_at = v_cursor_visit and m.id > v_cursor_id)
            or m.last_visit_at is null))
      or (v_cursor_visit is null and m.last_visit_at is null and (m.fold_name, m.id) > (v_cursor_name, v_cursor_id))
    order by m.last_visit_at desc nulls last, case when m.last_visit_at is null then m.fold_name end, m.id
    limit v_limit + 1
  )
  select
    jsonb_agg(jsonb_build_object(
      'client_id', g.id,
      'name', g.name,
      'whatsapp_e164', g.whatsapp,
      'has_app', g.profile_id is not null,
      'last_visit_at', g.last_visit_at,
      'possible_duplicate', v_ctx.role in ('owner', 'manager')
        and (private.client_merge_pair(g.id)).unlinked_client_id is not null,
      '_name', g.fold_name
    ) order by g.last_visit_at desc nulls last, case when g.last_visit_at is null then g.fold_name end, g.id),
    count(*)
  into v_rows, v_count
  from page g;

  v_rows := coalesce(v_rows, '[]'::jsonb);
  return jsonb_build_object(
    'items', (
      select coalesce(jsonb_agg(x - '_name' order by n), '[]'::jsonb)
      from jsonb_array_elements(v_rows) with ordinality as t (x, n) where n <= v_limit
    ),
    'next_cursor', case when v_count > v_limit then (
      select jsonb_build_object('last_visit_at', x -> 'last_visit_at', 'client_id', x -> 'client_id', 'name', x -> '_name')
      from jsonb_array_elements(v_rows) with ordinality as t (x, n) where n = v_limit
    ) end
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- get_salon_client: the record, its numbers, the note, a page of 50
-- appointments, the merge block and the actions (regra 17). A merged record
-- answers the record it went to; an erased one, client_unavailable. The
-- professional gets the numbers and the appointments of her services only,
-- no merge block, and can neither correct, ask a merge nor erase.
-- ---------------------------------------------------------------------------

create function private.salon_client_at(p_client_id uuid, p_before timestamptz, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.client_record_access(p_client_id);
  v_client public.clients;
  v_status public.establishment_status;
  v_deleted boolean;
  v_alive boolean;
  v_page int := (private.client_record_limits()).history_page;
  v_items jsonb;
  v_count int;
  v_upcoming int;
  v_merge jsonb;
begin
  select * into v_client from public.clients c where c.id = p_client_id;
  if v_client.merged_into_client_id is not null then
    return jsonb_build_object('merged_into_client_id', v_client.merged_into_client_id);
  end if;
  if v_client.erased_at is not null then
    raise exception 'client_unavailable';
  end if;
  select e.status into v_status from public.establishments e where e.id = v_client.establishment_id;
  v_deleted := coalesce((private.client_contact(v_client.id) ->> 'account_deleted')::boolean, false);
  v_alive := not v_deleted;

  -- The appointments of the record (of her services, for the professional),
  -- newest first, 50 per page.
  with mine as (
    select a.* from public.appointments a
    where a.establishment_id = v_client.establishment_id and a.client_id = v_client.id
      and (v_ctx.role <> 'professional' or exists (
        select 1 from public.appointment_items i where i.appointment_id = a.id and i.staff_member_id = v_ctx.staff_member_id))
  ),
  page as (
    select m.* from mine m
    where p_before is null or m.starts_at < p_before
    order by m.starts_at desc, m.id
    limit v_page + 1
  )
  select jsonb_agg(jsonb_build_object(
      'appointment_id', g.id,
      'starts_at', g.starts_at,
      'status', g.status,
      'display_status', private.display_status(g, p_now),
      'services', (
        select coalesce(jsonb_agg(i.service_name order by i.position), '[]'::jsonb) from public.appointment_items i
        where i.appointment_id = g.id and (v_ctx.role <> 'professional' or i.staff_member_id = v_ctx.staff_member_id)),
      'staff_display_names', (
        select coalesce(jsonb_agg(distinct s.display_name), '[]'::jsonb)
        from public.appointment_items i join public.staff_members s on s.id = i.staff_member_id
        where i.appointment_id = g.id and (v_ctx.role <> 'professional' or i.staff_member_id = v_ctx.staff_member_id)),
      'source', g.source,
      'fit_in', g.fit_in
    ) order by g.starts_at desc, g.id),
    count(*)
  into v_items, v_count
  from page g;

  select count(*)::int into v_upcoming from public.appointments a
  where a.establishment_id = v_client.establishment_id and a.client_id = v_client.id
    and a.status in ('confirmed', 'attendance_confirmed') and a.starts_at > p_now
    and (v_ctx.role <> 'professional' or exists (
      select 1 from public.appointment_items i where i.appointment_id = a.id and i.staff_member_id = v_ctx.staff_member_id));

  if v_ctx.role in ('owner', 'manager') then
    v_merge := private.client_merge_json(v_client.id, p_now);
  end if;

  return jsonb_build_object(
    'client', private.client_json(v_client.id),
    'stats', (
      select jsonb_build_object(
        'completed', count(*) filter (where a.status = 'completed'),
        'no_show', count(*) filter (where a.status = 'no_show'),
        'cancelled_by_client', count(*) filter (where a.status = 'cancelled_by_client'),
        'cancelled_by_establishment', count(*) filter (where a.status = 'cancelled_by_establishment'),
        'last_visit_at', max(a.starts_at) filter (where a.status = 'completed')
      )
      from public.appointments a
      where a.establishment_id = v_client.establishment_id and a.client_id = v_client.id
        and (v_ctx.role <> 'professional' or exists (
          select 1 from public.appointment_items i where i.appointment_id = a.id and i.staff_member_id = v_ctx.staff_member_id))
    ),
    'note', private.client_note_json(v_client.id),
    'appointments', coalesce((
      select jsonb_agg(x order by n) from jsonb_array_elements(v_items) with ordinality as t (x, n) where n <= v_page
    ), '[]'::jsonb),
    'next_before', case when v_count > v_page then (
      select (x ->> 'starts_at')::timestamptz from jsonb_array_elements(v_items) with ordinality as t (x, n) where n = v_page
    ) end,
    'merge', v_merge,
    'actions', jsonb_build_object(
      'can_book', v_alive and v_status = 'approved'
        and (v_ctx.role in ('owner', 'manager') or v_ctx.staff_member_id is not null),
      'can_edit_contact', v_alive and v_status <> 'closed' and v_ctx.role in ('owner', 'manager') and v_client.profile_id is null,
      'can_edit_note', v_alive and v_status <> 'closed',
      'can_request_merge', v_alive and v_status <> 'closed' and v_ctx.role in ('owner', 'manager')
        and v_merge ->> 'state' = 'suggested',
      'can_erase', v_alive and v_status <> 'closed' and v_ctx.role = 'owner' and v_client.profile_id is null,
      'upcoming_count', v_upcoming
    )
  );
end;
$$;

create function public.get_salon_client(p_client_id uuid, p_before timestamptz default null)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.salon_client_at(p_client_id, p_before, now());
$$;

-- ---------------------------------------------------------------------------
-- create_salon_client: a record without an account (US-081). A phone already
-- on an alive record of the salon (without an account, or the current phone
-- of an account with a record here) answers that record and writes nothing;
-- the professional who does not see it gets only its id and name (answer
-- P3A). The same request again lands on the record created (the phone is
-- unique), so no request id is needed.
-- ---------------------------------------------------------------------------

create function private.valid_client_name(p_full_name text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_name text := btrim(p_full_name);
begin
  if v_name is null or char_length(p_full_name) > 200 or char_length(v_name) < 1
    or char_length(v_name) > (private.client_record_limits()).name_max_length then
    raise exception 'invalid_client_name';
  end if;
  return v_name;
end;
$$;

create function private.valid_client_phone(p_phone_e164 text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_phone text := btrim(p_phone_e164);
begin
  if char_length(p_phone_e164) > 32 or not private.is_valid_client_phone(v_phone) then
    raise exception 'invalid_phone';
  end if;
  return v_phone;
end;
$$;

create function public.create_salon_client(p_establishment_id uuid, p_full_name text, p_phone_e164 text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.require_salon_member(p_establishment_id, '{owner,manager,professional}');
  v_name text := private.valid_client_name(p_full_name);
  v_phone text := private.valid_client_phone(p_phone_e164);
  v_existing uuid;
  v_id uuid;
  v_sees boolean;
begin
  -- The salon first (FOR SHARE), the order of every writer of the salon: a
  -- closing being committed makes this wait and then meet the guard of
  -- closed salons.
  perform private.lock_salon_share(p_establishment_id);

  v_existing := private.client_by_phone(p_establishment_id, v_phone);
  if v_existing is null then
    begin
      insert into public.clients (establishment_id, profile_id, full_name, phone_e164, created_by, first_booked_at)
      values (p_establishment_id, null, v_name, v_phone, (select auth.uid()), now())
      returning id into v_id;
      return jsonb_build_object(
        'client', jsonb_build_object('id', v_id, 'name', v_name, 'whatsapp_e164', v_phone, 'has_app', false),
        'existing', false
      );
    exception when unique_violation then
      -- Another person of the salon created it in the same instant.
      v_existing := private.client_by_phone(p_establishment_id, v_phone);
    end;
  end if;

  v_sees := v_ctx.role in ('owner', 'manager') or (v_ctx.staff_member_id is not null and exists (
    select 1 from public.appointments a join public.appointment_items i on i.appointment_id = a.id
    where a.establishment_id = p_establishment_id and a.client_id = v_existing and i.staff_member_id = v_ctx.staff_member_id));
  return jsonb_build_object(
    'client', case when v_sees then
        (select jsonb_build_object('id', v_existing, 'name', k ->> 'name', 'whatsapp_e164', k ->> 'whatsapp_e164',
           'has_app', (select c.profile_id is not null from public.clients c where c.id = v_existing))
         from private.client_contact(v_existing) as k)
      else jsonb_build_object('id', v_existing, 'name', private.client_contact(v_existing) ->> 'name') end,
    'existing', true
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- update_salon_client: owner and manager correct the name and the phone of a
-- record without an account.
-- ---------------------------------------------------------------------------

create function public.update_salon_client(p_client_id uuid, p_full_name text, p_phone_e164 text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.client_record_access(p_client_id);
  v_name text;
  v_phone text;
  v_client public.clients;
  v_other uuid;
begin
  if v_ctx.role not in ('owner', 'manager') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  v_name := private.valid_client_name(p_full_name);
  v_phone := private.valid_client_phone(p_phone_e164);

  perform private.lock_salon_share(v_ctx.establishment_id);
  select * into v_client from public.clients c where c.id = p_client_id for update;
  if v_client.profile_id is not null then
    raise exception 'client_has_account';
  end if;
  if v_client.erased_at is not null or v_client.merged_into_client_id is not null then
    raise exception 'client_unavailable';
  end if;

  v_other := private.client_by_phone(v_client.establishment_id, v_phone);
  if v_other is not null and v_other <> v_client.id then
    raise exception 'phone_in_use'
      using detail = jsonb_build_object('client_id', v_other, 'name', private.client_contact(v_other) ->> 'name')::text;
  end if;
  begin
    update public.clients set full_name = v_name, phone_e164 = v_phone where id = v_client.id;
  exception when unique_violation then
    v_other := private.client_by_phone(v_client.establishment_id, v_phone);
    raise exception 'phone_in_use'
      using detail = jsonb_build_object('client_id', v_other, 'name', private.client_contact(v_other) ->> 'name')::text;
  end;
  return jsonb_build_object('client', private.client_json(v_client.id));
end;
$$;

-- ---------------------------------------------------------------------------
-- save_client_note: owner and manager, and the professional on the records
-- of her clients (choice 4). Saved only over the version the screen read
-- (p_expected_updated_at, null when there was none); else note_changed with
-- the current one. Empty erases it.
-- ---------------------------------------------------------------------------

create function public.save_client_note(p_client_id uuid, p_body text, p_expected_updated_at timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.client_record_access(p_client_id);
  v_body text := nullif(btrim(p_body), '');
  v_client public.clients;
  v_note public.client_notes;
begin
  if char_length(v_body) > (private.client_record_limits()).note_max_length then
    raise exception 'note_too_long' using detail = (private.client_record_limits()).note_max_length::text;
  end if;

  perform private.lock_salon_share(v_ctx.establishment_id);
  -- The record row serializes the writers of its note (there may be no note
  -- row to lock yet).
  select * into v_client from public.clients c where c.id = p_client_id for update;
  if v_client.erased_at is not null or v_client.merged_into_client_id is not null
    or coalesce((private.client_contact(v_client.id) ->> 'account_deleted')::boolean, false) then
    raise exception 'client_unavailable';
  end if;

  select * into v_note from public.client_notes n where n.client_id = v_client.id;
  if v_note.updated_at is distinct from p_expected_updated_at then
    raise exception 'note_changed' using detail = coalesce(private.client_note_json(v_client.id), 'null'::jsonb)::text;
  end if;

  if v_body is null then
    delete from public.client_notes where client_id = v_client.id;
  elsif v_note.client_id is null then
    insert into public.client_notes (client_id, establishment_id, body, updated_by)
    values (v_client.id, v_client.establishment_id, v_body, (select auth.uid()));
  elsif v_note.body is distinct from v_body then
    update public.client_notes set body = v_body, updated_by = (select auth.uid()) where client_id = v_client.id;
  end if;
  return jsonb_build_object('note', private.client_note_json(v_client.id));
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md): the helpers for nobody; the functions of
-- the record for signed-in people, each checking the role in the salon of
-- the record.
-- ---------------------------------------------------------------------------

revoke execute on function private.audit_client_notes() from public, anon, authenticated, service_role;
revoke execute on function private.client_record_limits() from public, anon, authenticated, service_role;
revoke execute on function private.client_record_access(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.client_json(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.client_note_json(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.client_by_phone(uuid, text) from public, anon, authenticated, service_role;
revoke execute on function private.client_merge_pair(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.merge_request_state(public.client_merge_requests, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.merge_next_request_at(public.client_merge_requests) from public, anon, authenticated, service_role;
revoke execute on function private.client_merge_json(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.salon_client_at(uuid, timestamptz, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.valid_client_name(text) from public, anon, authenticated, service_role;
revoke execute on function private.valid_client_phone(text) from public, anon, authenticated, service_role;

revoke execute on function public.list_salon_clients(uuid, text, jsonb, int) from public, anon, service_role;
revoke execute on function public.get_salon_client(uuid, timestamptz) from public, anon, service_role;
revoke execute on function public.create_salon_client(uuid, text, text) from public, anon, service_role;
revoke execute on function public.update_salon_client(uuid, text, text) from public, anon, service_role;
revoke execute on function public.save_client_note(uuid, text, timestamptz) from public, anon, service_role;
grant execute on function public.list_salon_clients(uuid, text, jsonb, int) to authenticated;
grant execute on function public.get_salon_client(uuid, timestamptz) to authenticated;
grant execute on function public.create_salon_client(uuid, text, text) to authenticated;
grant execute on function public.update_salon_client(uuid, text, text) to authenticated;
grant execute on function public.save_client_note(uuid, text, timestamptz) to authenticated;

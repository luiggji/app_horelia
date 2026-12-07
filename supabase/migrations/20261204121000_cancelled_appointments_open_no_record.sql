-- Spec 008 (Horélia Negócios), after the security review of its database
-- (finding B1): a professional reached the record of any client of the salon
-- by fitting her in on her own agenda and cancelling it at once, because the
-- rule of who sees a record counted appointments in any status. By FR-019 and
-- choice 4 a professional sees the clients she attended or will attend: a
-- cancelled appointment no longer opens the record (every other status, a no
-- show included, still does). The same rule everywhere it is written: the
-- access to a record (record, note, correction refusals), the list, the
-- answer of create_salon_client (answer P3A keeps only the id and the name
-- for a record she does not see) and private.my_client_ids_as_staff of spec
-- 005 (the policy clients_select_staff and can_open_record). Each function is
-- recreated with `create or replace` from its newest version, keeping its
-- signature and grants.


-- Who sees a record (M4): a cancelled appointment does not count.

create or replace function private.client_record_access(p_client_id uuid, out establishment_id uuid, out role text, out staff_member_id uuid)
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
      and a.status not in ('cancelled_by_client', 'cancelled_by_establishment')
  )) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
end;
$$;


-- The list (M4): the records of her clients, by the same rule.

create or replace function public.list_salon_clients(p_establishment_id uuid, p_query text default null, p_cursor jsonb default null, p_limit integer default 30)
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
        where a.establishment_id = p_establishment_id and i.staff_member_id = v_ctx.staff_member_id
          and a.status not in ('cancelled_by_client', 'cancelled_by_establishment'))))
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


-- Creating a record (M4): the whole record only for a client she sees.

create or replace function public.create_salon_client(p_establishment_id uuid, p_full_name text, p_phone_e164 text)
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
    where a.establishment_id = p_establishment_id and a.client_id = v_existing and i.staff_member_id = v_ctx.staff_member_id
      and a.status not in ('cancelled_by_client', 'cancelled_by_establishment')));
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


-- The policy helper of spec 005 (clients_select_staff, can_open_record).

create or replace function private.my_client_ids_as_staff()
returns SETOF uuid
language sql
stable
security definer
set search_path = ''
as $$
  select distinct a.client_id
  from public.appointments a
  where a.id in (select private.my_appointment_ids_as_staff())
    and a.status not in ('cancelled_by_client', 'cancelled_by_establishment');
$$;

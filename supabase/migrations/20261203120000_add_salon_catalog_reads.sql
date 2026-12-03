-- Spec 009 (Horélia Negócios: catalog and team by the salon), migration M1:
-- one read per screen of the salon (contracts/rpc.md, "Leituras novas";
-- research R2), each one checking the bond with the salon before reading and
-- answering what the screen may do (can_edit, can_manage_time_off), so the
-- app never decides a role (FR-008, flow rule 17). Plus the plan in use
-- (spec 010 reuses it) and the color suggestion of the identity screen
-- (FR-035). US-090 to US-096; FR-005 to FR-009, FR-018, FR-019, FR-031,
-- FR-033, FR-035, FR-040, FR-041.
--
-- Nothing here writes. No table is born; no API role gains a privilege on a
-- table.

-- ---------------------------------------------------------------------------
-- Who reads a salon (policies.md, section 1)
-- ---------------------------------------------------------------------------

-- The person reading a salon and what she may do there. An active member
-- reads as her role; Horélia support with an open access and the platform
-- admin read with can_edit = false. Anyone else, an unknown salon included,
-- gets not_found: the ids of other salons cannot be probed. A closed salon
-- is read and never written (FR-040).
create function private.salon_viewer(
  p_establishment_id uuid,
  out role text,
  out staff_member_id uuid,
  out status public.establishment_status,
  out timezone text,
  out can_edit boolean,
  out can_manage_time_off boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  select e.status, e.timezone into status, timezone from public.establishments e where e.id = p_establishment_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select m.role::text into role
  from public.memberships m
  where m.establishment_id = p_establishment_id and m.profile_id = v_uid and m.status = 'active';
  if role is not null then
    select s.id into staff_member_id
    from public.staff_members s
    where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.active;
  elsif private.has_support_access(p_establishment_id) then
    role := 'support';
  elsif private.is_platform_admin() then
    role := 'admin';
  else
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  can_edit := role = 'owner' and status <> 'closed';
  can_manage_time_off := status <> 'closed' and (
    role in ('owner', 'manager') or (role = 'professional' and staff_member_id is not null)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- Small shared pieces
-- ---------------------------------------------------------------------------

-- A local time of the salon as the screens send it: "HH:MM", "24:00" at the
-- end of the day.
create function private.hhmm(p_time time)
returns text
language sql
immutable
set search_path = ''
as $$
  select case when p_time = '24:00'::time then '24:00' else to_char(p_time, 'HH24:MI') end;
$$;

-- A photo as the screens of the salon read it: both files and, when the
-- admin took it down, when and why (the owner reads the reason, FR-036).
create function private.salon_photo_json(p_photo public.catalog_photos)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select case when p_photo.id is null then null else jsonb_build_object(
    'id', p_photo.id,
    'path', p_photo.path,
    'small_path', private.small_path(p_photo.path),
    'description', p_photo.description,
    'title', p_photo.title,
    'tag', p_photo.tag,
    'service_id', p_photo.service_id,
    'position', p_photo.position,
    'taken_down', case when p_photo.taken_down_at is null then null
      else jsonb_build_object('at', p_photo.taken_down_at, 'reason', p_photo.taken_down_reason) end
  ) end;
$$;

-- The single photo of a kind (logo, cover, service, staff): the live one,
-- else the last one the admin took down, so the owner sees why it is gone.
create function private.salon_single_photo(
  p_establishment_id uuid,
  p_kind public.photo_kind,
  p_service_id uuid default null,
  p_staff_member_id uuid default null
)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.salon_photo_json(p)
  from public.catalog_photos p
  where p.establishment_id = p_establishment_id
    and p.kind = p_kind
    and p.deleted_at is null
    and (p_service_id is null or p.service_id = p_service_id)
    and (p_staff_member_id is null or p.staff_member_id = p_staff_member_id)
  order by p.taken_down_at is not null, p.taken_down_at desc nulls first, p.created_at desc
  limit 1;
$$;

-- The plan of the salon with the active professionals it counts and the
-- next plan with more room (spec 010 reuses it in the summary). A smaller
-- plan may leave more active than the limit ("4 de 3"): nobody is
-- deactivated (FR-019).
create function private.plan_usage(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_plan public.plans := private.establishment_plan(p_establishment_id);
  v_next public.plans;
begin
  select * into v_next from public.plans p where p.code = private.next_plan_code(v_plan);
  return jsonb_build_object(
    'code', v_plan.code,
    'name', v_plan.name,
    'max_active_staff', v_plan.max_active_staff,
    'active_staff', (
      select count(*)::int from public.staff_members s
      where s.establishment_id = p_establishment_id and s.active
    ),
    'next', case when v_next.id is null then null else jsonb_build_object(
      'code', v_next.code, 'name', v_next.name, 'max_active_staff', v_next.max_active_staff
    ) end
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- Services (NGW-07, NGW-08)
-- ---------------------------------------------------------------------------

-- What may keep a service away from the clients, calculated in the
-- database: nobody active does it, or whoever does it has no work schedule
-- on any day.
create function private.service_warnings(p_service_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when not exists (
      select 1 from public.staff_services ss
      join public.staff_members s on s.id = ss.staff_member_id
      where ss.service_id = p_service_id and s.active
    ) then '["no_staff"]'::jsonb
    when not exists (
      select 1 from public.staff_services ss
      join public.staff_members s on s.id = ss.staff_member_id
      join public.work_schedules w on w.staff_member_id = s.id
      where ss.service_id = p_service_id and s.active
    ) then '["no_schedule"]'::jsonb
    else '[]'::jsonb
  end;
$$;

-- A service as the list of the salon shows it.
create function private.salon_service_json(p_service public.services)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_service.id,
    'name', p_service.name,
    'service_type', (
      select jsonb_build_object('id', t.id, 'name', t.name) from public.service_types t
      where t.id = p_service.service_type_id
    ),
    'status', p_service.status,
    'taken_down', case when p_service.taken_down_at is null then null
      else jsonb_build_object('at', p_service.taken_down_at, 'reason', p_service.taken_down_reason) end,
    'price_mode', p_service.price_mode,
    'price_cents', p_service.price_cents,
    'price_from_cents', private.service_price_from(p_service.id),
    'duration_minutes', p_service.duration_minutes,
    'position', p_service.position,
    'photo', private.salon_single_photo(p_service.establishment_id, 'service', p_service.id),
    'staff', coalesce((
      select jsonb_agg(jsonb_build_object('id', s.id, 'display_name', s.display_name, 'active', s.active)
        order by s.position, s.id)
      from public.staff_services ss
      join public.staff_members s on s.id = ss.staff_member_id
      where ss.service_id = p_service.id
    ), '[]'::jsonb),
    'warnings', private.service_warnings(p_service.id)
  );
$$;

-- The services of the salon by category, in the order the client sees, with
-- the paused and taken down ones; deleted ones never come. With
-- p_service_id, the whole service for the form: options, add-ons,
-- description, "Antes de vir", cleaning interval and maintenance cycle.
create function public.get_salon_services(p_establishment_id uuid, p_service_id uuid default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
  v_service public.services;
  v_head jsonb;
begin
  v_head := jsonb_build_object(
    'establishment', jsonb_build_object(
      'id', p_establishment_id, 'status', v_viewer.status, 'timezone', v_viewer.timezone
    ),
    'can_edit', v_viewer.can_edit
  );

  if p_service_id is not null then
    select * into v_service from public.services s
    where s.id = p_service_id and s.establishment_id = p_establishment_id and s.deleted_at is null;
    if not found then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    return v_head || jsonb_build_object(
      'service', private.salon_service_json(v_service) || jsonb_build_object(
        'niche', (
          select jsonb_build_object('id', n.id, 'name', n.name, 'slug', n.code)
          from public.niches n where n.id = v_service.niche_id
        ),
        'description', v_service.description,
        'preparation_note', v_service.preparation_note,
        'options_title', v_service.options_title,
        'buffer_after_minutes', v_service.buffer_after_minutes,
        'maintenance_cycle_days', v_service.maintenance_cycle_days,
        'variants', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', v.id, 'name', v.name, 'duration_minutes', v.duration_minutes,
            'price_cents', v.price_cents, 'position', v.position
          ) order by v.position, v.id)
          from public.service_variants v where v.service_id = v_service.id and v.deleted_at is null
        ), '[]'::jsonb),
        'addons', coalesce((
          select jsonb_agg(jsonb_build_object(
            'id', a.id, 'name', a.name, 'duration_minutes', a.duration_minutes,
            'price_cents', a.price_cents, 'position', a.position
          ) order by a.position, a.id)
          from public.service_addons a where a.service_id = v_service.id and a.deleted_at is null
        ), '[]'::jsonb)
      )
    );
  end if;

  return v_head || jsonb_build_object(
    'categories', coalesce((
      select jsonb_agg(jsonb_build_object(
        'niche', jsonb_build_object('id', c.niche_id, 'name', c.name, 'slug', c.code),
        'services', c.services
      ) order by c.salon_position nulls last, c.niche_position, c.niche_id)
      from (
        select n.id as niche_id, n.name, n.code, en.position as salon_position, n.position as niche_position,
          jsonb_agg(private.salon_service_json(s) order by s.position, s.id) as services
        from public.services s
        join public.niches n on n.id = s.niche_id
        left join public.establishment_niches en
          on en.establishment_id = s.establishment_id and en.niche_id = s.niche_id
        where s.establishment_id = p_establishment_id and s.deleted_at is null
        group by n.id, n.name, n.code, en.position, n.position
      ) as c
    ), '[]'::jsonb)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- Team (NGW-09, NGW-10)
-- ---------------------------------------------------------------------------

-- The login of a record: none (no account), linked (account with an active
-- membership in the salon) or no_access (the account lost the membership,
-- or was deleted).
create function private.staff_access(p_staff public.staff_members)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when p_staff.profile_id is null then 'none'
    when exists (
      select 1 from public.memberships m
      join public.profiles p on p.id = m.profile_id
      where m.establishment_id = p_staff.establishment_id and m.profile_id = p_staff.profile_id
        and m.status = 'active' and p.deleted_at is null
    ) then 'linked'
    else 'no_access'
  end;
$$;

-- A record as the team screens show it. A professional reading a colleague
-- gets what the client sees: no long presentation and no portfolio.
create function private.salon_staff_json(p_staff public.staff_members, p_viewer_role text, p_full boolean)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_staff.id,
    'display_name', p_staff.display_name,
    'role_short', p_staff.role_short,
    'role_long', p_staff.role_long,
    'bio', case when p_full then p_staff.bio end,
    'active', p_staff.active,
    'position', p_staff.position,
    'access', private.staff_access(p_staff),
    'is_me', p_staff.profile_id is not null and p_staff.profile_id = (select auth.uid()),
    'can_edit_profile', p_viewer_role is not null and (
      (p_viewer_role = 'owner')
      or (p_staff.active and p_staff.id in (select private.my_staff_member_ids()))
    ) and exists (
      select 1 from public.establishments e where e.id = p_staff.establishment_id and e.status <> 'closed'
    ),
    'photo', private.salon_single_photo(p_staff.establishment_id, 'staff', null, p_staff.id),
    'service_ids', coalesce((
      select jsonb_agg(ss.service_id order by ss.service_id)
      from public.staff_services ss
      join public.services sv on sv.id = ss.service_id
      where ss.staff_member_id = p_staff.id and sv.deleted_at is null
    ), '[]'::jsonb),
    'portfolio_count', case when p_full then (
      select count(*)::int from public.catalog_photos p
      where p.staff_member_id = p_staff.id and p.kind = 'portfolio' and p.deleted_at is null
    ) end,
    -- Filled by migration M2, which adds the column.
    'data_erased_at', null
  );
$$;

-- The team of the salon in its order, with the plan in use ("3 de 3 ativas
-- no plano Flor"). With p_staff_member_id, that record only, with the photos
-- of its portfolio.
create function public.get_salon_team(p_establishment_id uuid, p_staff_member_id uuid default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
  v_staff public.staff_members;
  v_full boolean;
  v_head jsonb;
begin
  v_head := jsonb_build_object(
    'can_edit', v_viewer.can_edit,
    'can_manage_time_off', v_viewer.can_manage_time_off,
    'plan', private.plan_usage(p_establishment_id)
  );

  if p_staff_member_id is not null then
    select * into v_staff from public.staff_members s
    where s.id = p_staff_member_id and s.establishment_id = p_establishment_id;
    if not found then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    v_full := v_viewer.role <> 'professional' or v_staff.id is not distinct from v_viewer.staff_member_id;
    return v_head || jsonb_build_object(
      'staff', private.salon_staff_json(v_staff, v_viewer.role, v_full) || jsonb_build_object(
        'portfolio', case when v_full then coalesce((
          select jsonb_agg(private.salon_photo_json(p) order by p.position, p.created_at, p.id)
          from public.catalog_photos p
          where p.staff_member_id = v_staff.id and p.kind = 'portfolio' and p.deleted_at is null
        ), '[]'::jsonb) end
      )
    );
  end if;

  return v_head || jsonb_build_object(
    'staff', coalesce((
      select jsonb_agg(private.salon_staff_json(
        s, v_viewer.role, v_viewer.role <> 'professional' or s.id is not distinct from v_viewer.staff_member_id
      ) order by s.position, s.id)
      from public.staff_members s
      where s.establishment_id = p_establishment_id
    ), '[]'::jsonb)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- Hours, schedules, closures, holidays and time off (NGW-11, NGW-12)
-- ---------------------------------------------------------------------------

-- The ranges of a week, as the screens send them back.
create function private.week_ranges_json(p_establishment_id uuid, p_staff_member_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'weekday', x.weekday, 'starts_at', private.hhmm(x.starts_at), 'ends_at', private.hhmm(x.ends_at)
  ) order by x.weekday, x.starts_at), '[]'::jsonb)
  from (
    select b.weekday, b.starts_at, b.ends_at from public.business_hours b
    where p_staff_member_id is null and b.establishment_id = p_establishment_id
    union all
    select w.weekday, w.starts_at, w.ends_at from public.work_schedules w
    where p_staff_member_id is not null and w.staff_member_id = p_staff_member_id
  ) as x;
$$;

-- The hours of the salon, the schedules, the closures ahead, the holidays
-- of this year and the next with the choice to open, and the time off ahead
-- or under way, read in the time zone of the salon. The reason of a time
-- off only for the owner, the manager and the professional herself (spec
-- 004, FR-052); the professional gets her own schedule and time off only.
create function public.get_salon_schedule(p_establishment_id uuid, p_staff_member_id uuid default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
  v_now timestamptz := now();
  v_today date := private.local_date(now(), v_viewer.timezone);
  v_scope uuid[];
  v_reasons boolean := v_viewer.role in ('owner', 'manager');
begin
  if v_viewer.role = 'professional' then
    if p_staff_member_id is not null and p_staff_member_id is distinct from v_viewer.staff_member_id then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    v_scope := case when v_viewer.staff_member_id is null then '{}'::uuid[] else array[v_viewer.staff_member_id] end;
  elsif p_staff_member_id is not null then
    if not exists (
      select 1 from public.staff_members s where s.id = p_staff_member_id and s.establishment_id = p_establishment_id
    ) then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    v_scope := array[p_staff_member_id];
  else
    select coalesce(array_agg(s.id), '{}') into v_scope
    from public.staff_members s where s.establishment_id = p_establishment_id;
  end if;

  return jsonb_build_object(
    'timezone', v_viewer.timezone,
    'can_edit', v_viewer.can_edit,
    'can_manage_time_off', v_viewer.can_manage_time_off,
    'business_hours', private.week_ranges_json(p_establishment_id, null),
    'work_schedules', coalesce((
      select jsonb_agg(jsonb_build_object(
        'staff_member_id', s.id, 'display_name', s.display_name, 'active', s.active,
        'ranges', private.week_ranges_json(p_establishment_id, s.id)
      ) order by s.position, s.id)
      from public.staff_members s
      where s.id = any (v_scope)
    ), '[]'::jsonb),
    'closures', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', c.id, 'starts_on', c.starts_on, 'ends_on', c.ends_on, 'note', c.note
      ) order by c.starts_on, c.id)
      from public.establishment_closures c
      where c.establishment_id = p_establishment_id and c.deleted_at is null and c.ends_on >= v_today
    ), '[]'::jsonb),
    'holidays', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', h.id, 'date', h.holiday_date, 'name', h.name,
        'opens', exists (
          select 1 from public.establishment_holiday_openings o
          where o.establishment_id = p_establishment_id and o.holiday_id = h.id
        )
      ) order by h.holiday_date)
      from public.holidays h
      where h.active
        and extract(year from h.holiday_date) between extract(year from v_today) and extract(year from v_today) + 1
    ), '[]'::jsonb),
    'time_off', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', t.id, 'staff_member_id', t.staff_member_id, 'kind', t.kind,
        'starts_at', t.starts_at, 'ends_at', t.ends_at, 'all_day', t.all_day,
        'reason', case when v_reasons or t.staff_member_id is not distinct from v_viewer.staff_member_id
          then t.reason end,
        'started', t.starts_at <= v_now
      ) order by t.starts_at, t.id)
      from public.staff_time_off t
      where t.establishment_id = p_establishment_id
        and t.staff_member_id = any (v_scope)
        and t.deleted_at is null
        and t.ends_at > v_now
    ), '[]'::jsonb)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- Identity and photos (NGW-14, NGW-15)
-- ---------------------------------------------------------------------------

-- The identity and the public profile of the salon, with the initials the
-- name suggests and the photos of the gallery with their situation. The
-- registration data (address, document, WhatsApp, time zone) belong to spec
-- 010 and do not come here.
create function public.get_salon_identity(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
  v_establishment public.establishments;
begin
  select * into v_establishment from public.establishments e where e.id = p_establishment_id;
  return jsonb_build_object(
    'can_edit', v_viewer.can_edit,
    'name', v_establishment.name,
    'status', v_establishment.status,
    'accent_color', v_establishment.accent_color,
    'tagline', v_establishment.tagline,
    'initials', v_establishment.initials,
    'suggested_initials', private.suggest_initials(v_establishment.name),
    'description', v_establishment.description,
    'instagram_handle', v_establishment.instagram_handle,
    'amenities', to_jsonb(v_establishment.amenities),
    'payment_methods', to_jsonb(v_establishment.payment_methods),
    'goes_to_client', v_establishment.goes_to_client,
    'logo', private.salon_single_photo(p_establishment_id, 'logo'),
    'cover', private.salon_single_photo(p_establishment_id, 'cover'),
    'photos', jsonb_build_object(
      'gallery', coalesce((
        select jsonb_agg(private.salon_photo_json(p) order by p.position, p.created_at, p.id)
        from public.catalog_photos p
        where p.establishment_id = p_establishment_id and p.kind = 'gallery' and p.deleted_at is null
      ), '[]'::jsonb),
      'limits', jsonb_build_object('gallery', 12, 'portfolio', 30, 'service', 1)
    )
  );
end;
$$;

-- The color the owner picked and, when it gives no reading on the light
-- background, the darkened tone that passes the same rule the database keeps
-- (private.is_valid_accent_color). Pure read: the rule stays in one place.
create function public.suggest_accent_color(p_color text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_color text := upper(btrim(p_color));
  v_r int;
  v_g int;
  v_b int;
  v_factor numeric := 1;
  v_try text;
begin
  perform private.require_signed_in();
  if v_color is null or v_color !~ '^#[0-9A-F]{6}$' then
    raise exception 'invalid_accent_color';
  end if;
  if private.is_valid_accent_color(v_color) then
    return jsonb_build_object('chosen', v_color, 'valid', true, 'suggested', v_color);
  end if;
  v_r := ('x' || substr(v_color, 2, 2))::bit(8)::int;
  v_g := ('x' || substr(v_color, 4, 2))::bit(8)::int;
  v_b := ('x' || substr(v_color, 6, 2))::bit(8)::int;
  -- Darkens in steps of 2%, keeping the hue, until the contrast passes; black
  -- always passes, so the loop ends.
  loop
    v_factor := v_factor - 0.02;
    v_try := '#' || upper(
      lpad(to_hex(greatest(0, floor(v_r * v_factor))::int), 2, '0')
      || lpad(to_hex(greatest(0, floor(v_g * v_factor))::int), 2, '0')
      || lpad(to_hex(greatest(0, floor(v_b * v_factor))::int), 2, '0')
    );
    exit when private.is_valid_accent_color(v_try) or v_factor <= 0;
  end loop;
  return jsonb_build_object('chosen', v_color, 'valid', false, 'suggested', v_try);
end;
$$;

-- ---------------------------------------------------------------------------
-- Booking rules (NGW-13)
-- ---------------------------------------------------------------------------

-- The defaults and the limits of each rule, read from the table itself (the
-- column defaults and the range checks), so they are written in one place.
create function private.booking_rules_catalog()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'defaults', (
      select jsonb_object_agg(a.attname, pg_catalog.pg_get_expr(d.adbin, d.adrelid)::jsonb)
      from pg_catalog.pg_attribute a
      join pg_catalog.pg_attrdef d on d.adrelid = a.attrelid and d.adnum = a.attnum
      where a.attrelid = 'public.establishment_booking_rules'::regclass
        and a.attname in (
          'min_advance_minutes', 'horizon_days', 'slot_step_minutes', 'free_cancel_hours',
          'late_tolerance_minutes', 'max_future_bookings_per_client', 'no_preference_enabled'
        )
    ),
    'limits', (
      select jsonb_object_agg(m[1], jsonb_build_array(m[2]::int, m[3]::int))
      from pg_catalog.pg_constraint c
      cross join lateral regexp_match(
        pg_catalog.pg_get_constraintdef(c.oid),
        '\(\((\w+) >= (\d+)\) AND \(\w+ <= (\d+)\)\)'
      ) as m
      where c.conrelid = 'public.establishment_booking_rules'::regclass
        and c.contype = 'c'
        and m is not null
    )
  );
$$;

create function public.get_booking_rules(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
  v_rules public.establishment_booking_rules;
begin
  select * into v_rules from public.establishment_booking_rules r where r.establishment_id = p_establishment_id;
  return jsonb_build_object(
    'can_edit', v_viewer.can_edit,
    'rules', private.booking_rules_values(v_rules)
  ) || private.booking_rules_catalog();
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (policies.md, section 3): the reads for signed-in people only; the
-- helpers for nobody.
-- ---------------------------------------------------------------------------

revoke execute on function private.salon_viewer(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.hhmm(time) from public, anon, authenticated, service_role;
revoke execute on function private.salon_photo_json(public.catalog_photos) from public, anon, authenticated, service_role;
revoke execute on function private.salon_single_photo(uuid, public.photo_kind, uuid, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.plan_usage(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.service_warnings(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.salon_service_json(public.services) from public, anon, authenticated, service_role;
revoke execute on function private.staff_access(public.staff_members) from public, anon, authenticated, service_role;
revoke execute on function private.salon_staff_json(public.staff_members, text, boolean) from public, anon, authenticated, service_role;
revoke execute on function private.week_ranges_json(uuid, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.booking_rules_catalog() from public, anon, authenticated, service_role;

revoke execute on function public.get_salon_services(uuid, uuid) from public, anon, service_role;
revoke execute on function public.get_salon_team(uuid, uuid) from public, anon, service_role;
revoke execute on function public.get_salon_schedule(uuid, uuid) from public, anon, service_role;
revoke execute on function public.get_salon_identity(uuid) from public, anon, service_role;
revoke execute on function public.suggest_accent_color(text) from public, anon, service_role;
revoke execute on function public.get_booking_rules(uuid) from public, anon, service_role;

grant execute on function public.get_salon_services(uuid, uuid) to authenticated;
grant execute on function public.get_salon_team(uuid, uuid) to authenticated;
grant execute on function public.get_salon_schedule(uuid, uuid) to authenticated;
grant execute on function public.get_salon_identity(uuid) to authenticated;
grant execute on function public.suggest_accent_color(text) to authenticated;
grant execute on function public.get_booking_rules(uuid) to authenticated;

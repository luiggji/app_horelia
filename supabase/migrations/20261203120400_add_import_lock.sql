-- Spec 009 (Horélia Negócios: catalog and team by the salon), migration M5:
-- the lock of the admin import once the salon edits through Negócios
-- (choice 8A, research R9) and the time off and blocks a deactivation in
-- the sheet releases, in the summary of the import (R10). US-099; FR-045,
-- FR-046, FR-048.
--
-- admin_import_catalog (spec 004) is not recreated: it only loses EXECUTE
-- for authenticated. The tool calls admin_import_salon_catalog, which sets
-- the confirmation of the transaction and calls it. The lock itself is a
-- trigger on catalog_imports, the row the import writes last, so it holds
-- on any road and a refusal leaves nothing written.

-- ---------------------------------------------------------------------------
-- private.salon_catalog_edits (data-model.md, 2.2): when someone of the
-- salon last changed what the import also writes, and who. Not what. RLS on,
-- no policy and no privilege for any API role: only functions read it.
-- ---------------------------------------------------------------------------

create table private.salon_catalog_edits (
  establishment_id uuid primary key references public.establishments (id),
  last_edited_at timestamptz not null,
  last_edited_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table private.salon_catalog_edits is
  'Last edit of the catalog by someone of the salon (spec 009, choice 8A). Read only by functions.';

create index salon_catalog_edits_last_edited_by_idx on private.salon_catalog_edits (last_edited_by);

alter table private.salon_catalog_edits enable row level security;
revoke all on private.salon_catalog_edits from public, anon, authenticated, service_role;

create trigger salon_catalog_edits_set_updated_at
  before update on private.salon_catalog_edits
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- The mark. Written when the person writing has an active membership in the
-- salon of the row (owner, manager or professional) and the write is not
-- the import itself (horelia.catalog_import, set only by
-- admin_import_salon_catalog). The admin's moderation, support, the jobs and the
-- import never mark. Time off and booking rules do not mark: the import
-- does not write them.
-- ---------------------------------------------------------------------------

create function private.mark_salon_edit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_establishment uuid;
begin
  -- The import says it is the import by its own setting, turned on only
  -- inside admin_import_salon_catalog; never by the free text of an audit
  -- reason, which other functions take from the caller (security review, B2).
  if v_uid is null or coalesce(current_setting('horelia.catalog_import', true), '') = 'on' then
    return null;
  end if;
  if tg_table_name = 'establishments' then
    v_establishment := new.id;
  elsif tg_op = 'DELETE' then
    v_establishment := old.establishment_id;
  else
    v_establishment := new.establishment_id;
  end if;
  if not exists (
    select 1 from public.memberships m
    where m.establishment_id = v_establishment and m.profile_id = v_uid and m.status = 'active'
  ) then
    return null;
  end if;
  -- In line with the import (security review, B3): the import holds the salon
  -- row from its first write, so an edit waits for it to end, and an import
  -- waits for an edit that holds this lock. The time is the moment of the
  -- mark (after any wait), not the start of the transaction, so an edit
  -- never looks older than the import it waited for.
  perform 1 from public.establishments e where e.id = v_establishment for share;
  insert into private.salon_catalog_edits (establishment_id, last_edited_at, last_edited_by)
  values (v_establishment, clock_timestamp(), v_uid)
  on conflict (establishment_id) do update
  set last_edited_at = excluded.last_edited_at, last_edited_by = excluded.last_edited_by;
  return null;
end;
$$;

-- The salon: only its profile and identity columns.
create trigger establishments_mark_salon_edit
  after update of name, accent_color, tagline, initials, description, instagram_handle,
    amenities, payment_methods, goes_to_client, logo_path, cover_path
  on public.establishments
  for each row execute function private.mark_salon_edit();
create trigger establishment_niches_mark_salon_edit
  after insert or update or delete on public.establishment_niches
  for each row execute function private.mark_salon_edit();
create trigger services_mark_salon_edit
  after insert or update or delete on public.services
  for each row execute function private.mark_salon_edit();
create trigger service_variants_mark_salon_edit
  after insert or update or delete on public.service_variants
  for each row execute function private.mark_salon_edit();
create trigger service_addons_mark_salon_edit
  after insert or update or delete on public.service_addons
  for each row execute function private.mark_salon_edit();
create trigger staff_members_mark_salon_edit
  after insert or update or delete on public.staff_members
  for each row execute function private.mark_salon_edit();
create trigger staff_services_mark_salon_edit
  after insert or update or delete on public.staff_services
  for each row execute function private.mark_salon_edit();
create trigger business_hours_mark_salon_edit
  after insert or update or delete on public.business_hours
  for each row execute function private.mark_salon_edit();
create trigger work_schedules_mark_salon_edit
  after insert or update or delete on public.work_schedules
  for each row execute function private.mark_salon_edit();
create trigger establishment_closures_mark_salon_edit
  after insert or update or delete on public.establishment_closures
  for each row execute function private.mark_salon_edit();
create trigger establishment_holiday_openings_mark_salon_edit
  after insert or update or delete on public.establishment_holiday_openings
  for each row execute function private.mark_salon_edit();
create trigger catalog_photos_mark_salon_edit
  after insert or update or delete on public.catalog_photos
  for each row execute function private.mark_salon_edit();

-- The last edit of a salon that came after its last import (or with no
-- import at all), or null.
create function private.salon_edited_since_import(p_establishment_id uuid)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select c.last_edited_at
  from private.salon_catalog_edits c
  where c.establishment_id = p_establishment_id
    and c.last_edited_at > coalesce((
      select max(i.created_at) from public.catalog_imports i where i.establishment_id = p_establishment_id
    ), '-infinity'::timestamptz);
$$;

-- ---------------------------------------------------------------------------
-- release_future_agenda (F30, version of 20261202130100) adds what it
-- releases to the tally of the transaction (R10). Nothing else changes.
-- ---------------------------------------------------------------------------

create or replace function private.release_future_agenda(
  p_establishment_id uuid,
  p_staff_member_id uuid,
  p_reason text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_now timestamptz := now();
  v_reason text := current_setting('horelia.audit_reason', true);
  v_n int;
  v_time_off int := 0;
  v_blocks int := 0;
begin
  perform set_config('horelia.audit_reason', coalesce(p_reason, ''), true);

  -- Time off already started: cut at the present; the mirror shortens its
  -- block (a shorter period never conflicts).
  update public.staff_time_off t
  set ends_at = v_now, all_day = false
  where t.establishment_id = p_establishment_id
    and (p_staff_member_id is null or t.staff_member_id = p_staff_member_id)
    and t.deleted_at is null
    and t.starts_at < v_now
    and t.ends_at > v_now;
  get diagnostics v_n = row_count;
  v_time_off := v_time_off + v_n;

  -- Time off not started: cancelled as cancel_time_off does; the mirror
  -- releases its block (released_at = deleted_at).
  update public.staff_time_off t
  set deleted_at = v_now
  where t.establishment_id = p_establishment_id
    and (p_staff_member_id is null or t.staff_member_id = p_staff_member_id)
    and t.deleted_at is null
    and t.starts_at >= v_now;
  get diagnostics v_n = row_count;
  v_time_off := v_time_off + v_n;

  -- Blocks of the salon (and any time off block the mirror left) already
  -- started: cut at the present.
  update public.agenda_blocks b
  set period = tstzrange(lower(b.period), v_now, '[)')
  where b.establishment_id = p_establishment_id
    and (p_staff_member_id is null or b.staff_member_id = p_staff_member_id)
    and b.active
    and b.kind in ('block', 'time_off')
    and lower(b.period) < v_now
    and upper(b.period) > v_now;
  get diagnostics v_n = row_count;
  v_blocks := v_blocks + v_n;

  -- Not started: released. The audit trigger of agenda_blocks logs each
  -- `block` released.
  update public.agenda_blocks b
  set active = false, released_at = v_now, released_by = (select auth.uid())
  where b.establishment_id = p_establishment_id
    and (p_staff_member_id is null or b.staff_member_id = p_staff_member_id)
    and b.active
    and b.kind in ('block', 'time_off')
    and lower(b.period) >= v_now;
  get diagnostics v_n = row_count;
  v_blocks := v_blocks + v_n;

  if v_time_off + v_blocks > 0 then
    -- Counts only: no note, no reason of the time off, no name.
    perform private.write_audit(
      p_establishment_id, 'agenda.released',
      case when p_staff_member_id is null then 'establishments' else 'staff_members' end,
      coalesce(p_staff_member_id, p_establishment_id),
      null,
      jsonb_build_object('time_off', v_time_off, 'blocks', v_blocks),
      p_reason
    );
  end if;

  perform set_config('horelia.audit_reason', coalesce(v_reason, ''), true);
  -- Spec 009 (R10): the tally of the transaction, read by the summary of
  -- the import (private.catalog_imports_check_salon_edits) and nowhere else.
  if v_time_off + v_blocks > 0 then
    perform set_config('horelia.released_tally', jsonb_build_object(
      'time_off', coalesce((nullif(current_setting('horelia.released_tally', true), '')::jsonb ->> 'time_off')::int, 0) + v_time_off,
      'blocks', coalesce((nullif(current_setting('horelia.released_tally', true), '')::jsonb ->> 'blocks')::int, 0) + v_blocks
    )::text, true);
  end if;
  return jsonb_build_object('time_off', v_time_off, 'blocks', v_blocks);
end;
$$;

-- ---------------------------------------------------------------------------
-- The lock, on the last row of the import (R9). It locks the salon, reads
-- the mark after the lock, refuses salon_edited_since_import with the date
-- unless the confirmation of the transaction is on (the whole import goes
-- back), and puts in the summary the time off and blocks released and, when
-- it replaced, that it did and the date of the edit replaced. The history
-- catalog_import.applied carries the summary.
-- ---------------------------------------------------------------------------

create function private.catalog_imports_check_salon_edits()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_edited_at timestamptz;
  v_tally jsonb := coalesce(nullif(current_setting('horelia.released_tally', true), '')::jsonb, '{}'::jsonb);
  v_extra jsonb;
begin
  perform 1 from public.establishments e where e.id = new.establishment_id for update;
  v_edited_at := private.salon_edited_since_import(new.establishment_id);
  if v_edited_at is not null and coalesce(current_setting('horelia.replace_salon_edits', true), '') <> 'on' then
    raise exception 'salon_edited_since_import'
      using detail = jsonb_build_object('salon_edited_at', v_edited_at)::text;
  end if;
  v_extra := jsonb_build_object(
    'time_off_released', coalesce((v_tally ->> 'time_off')::int, 0),
    'blocks_released', coalesce((v_tally ->> 'blocks')::int, 0)
  ) || case when v_edited_at is not null
    then jsonb_build_object('replaced_salon_edits', true, 'salon_edited_at', v_edited_at)
    else '{}'::jsonb end;
  new.summary := coalesce(new.summary, '{}'::jsonb) || v_extra;
  -- For admin_import_salon_catalog, which answers the summary with these.
  perform set_config('horelia.import_summary_extra', v_extra::text, true);
  return new;
end;
$$;

create trigger catalog_imports_check_salon_edits
  before insert on public.catalog_imports
  for each row execute function private.catalog_imports_check_salon_edits();

-- ---------------------------------------------------------------------------
-- The function the tool calls (contracts/rpc.md, section 5): sets the
-- confirmation, calls the import of spec 004 unchanged, and answers its
-- result with the summary the lock completed.
-- ---------------------------------------------------------------------------

create function public.admin_import_salon_catalog(
  p_document jsonb,
  p_submit boolean default false,
  p_replace_salon_edits boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_result jsonb;
  v_extra jsonb;
begin
  perform private.require_platform_admin();
  perform set_config('horelia.released_tally', '', true);
  perform set_config('horelia.import_summary_extra', '', true);
  perform set_config('horelia.replace_salon_edits', case when coalesce(p_replace_salon_edits, false) then 'on' else '' end, true);
  perform set_config('horelia.catalog_import', 'on', true);
  v_result := public.admin_import_catalog(p_document, p_submit);
  perform set_config('horelia.catalog_import', '', true);
  v_extra := coalesce(nullif(current_setting('horelia.import_summary_extra', true), '')::jsonb, '{}'::jsonb);
  perform set_config('horelia.replace_salon_edits', '', true);
  perform set_config('horelia.released_tally', '', true);
  perform set_config('horelia.import_summary_extra', '', true);
  return v_result || jsonb_build_object('summary', coalesce(v_result -> 'summary', '{}'::jsonb) || v_extra);
end;
$$;

-- The tool calls only the new function.
revoke execute on function public.admin_import_catalog(jsonb, boolean) from public, anon, authenticated, service_role;

-- admin_get_import_state (spec 004, C11) with salon_edited_at, so the check
-- of the tool warns before uploading anything.
create or replace function public.admin_get_import_state(p_slug text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_establishment uuid;
begin
  perform private.require_platform_admin();
  select e.id into v_establishment from public.establishments e where e.slug = lower(btrim(p_slug));
  if v_establishment is null then
    return null;
  end if;
  if not exists (select 1 from public.catalog_imports i where i.establishment_id = v_establishment) then
    raise exception 'establishment_not_imported';
  end if;
  return jsonb_build_object(
    'establishment_id', v_establishment,
    'salon_edited_at', private.salon_edited_since_import(v_establishment),
    'services', coalesce((
      select jsonb_object_agg(s.import_key, s.id) from public.services s
      where s.establishment_id = v_establishment and s.import_key is not null
    ), '{}'::jsonb),
    'staff', coalesce((
      select jsonb_object_agg(m.import_key, m.id) from public.staff_members m
      where m.establishment_id = v_establishment and m.import_key is not null
    ), '{}'::jsonb),
    -- The photo of each code that the import writes on: the live one, or
    -- the one the admin took down (finding C), flagged.
    'photos', coalesce((
      select jsonb_object_agg(x.import_key, jsonb_build_object(
        'id', x.id, 'source_hash', x.source_hash, 'path', x.path, 'taken_down', x.taken_down_at is not null))
      from (
        select distinct on (p.import_key) p.import_key, p.id, p.source_hash, p.path, p.taken_down_at
        from public.catalog_photos p
        where p.establishment_id = v_establishment and p.import_key is not null and p.deleted_at is null
        order by p.import_key, p.taken_down_at is not null, p.created_at desc
      ) x
    ), '{}'::jsonb)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (policies.md, section 3)
-- ---------------------------------------------------------------------------

revoke execute on function private.mark_salon_edit() from public, anon, authenticated, service_role;
revoke execute on function private.salon_edited_since_import(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.release_future_agenda(uuid, uuid, text) from public, anon, authenticated, service_role;
revoke execute on function private.catalog_imports_check_salon_edits() from public, anon, authenticated, service_role;

revoke execute on function public.admin_import_salon_catalog(jsonb, boolean, boolean) from public, anon, service_role;
revoke execute on function public.admin_get_import_state(text) from public, anon, service_role;
grant execute on function public.admin_import_salon_catalog(jsonb, boolean, boolean) to authenticated;
grant execute on function public.admin_get_import_state(text) to authenticated;

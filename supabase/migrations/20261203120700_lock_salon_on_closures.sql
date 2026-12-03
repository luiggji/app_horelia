-- Spec 009 (Horélia Negócios: catalog and team by the salon), after the
-- security review of its database (finding M1, earlier than 009 and made
-- easier by it, since Negócios puts the closures in the owner's hands): a
-- closure of the salon (or a holiday it stops opening on) and a booking on
-- that day, at the same time, could both commit and leave a confirmed time
-- on a closed day. The closure and the holiday closing now take the salon
-- row FOR UPDATE before writing. A booking holds the salon (FOR SHARE since
-- 20261202140100, and the key share of the rows it writes) until its
-- commit, so the closure waits for it and its deferred check
-- (private.refuse_closure_over_appointments, spec 005) sees the time and
-- refuses agenda_conflict; a booking that comes during the closure waits for
-- it and then finds the day closed (slot_unavailable).
--
-- The functions of spec 004 are recreated as they were, with the lock
-- first; owner, signature, SECURITY DEFINER, empty search_path and grants
-- stay (create or replace).

create or replace function private.apply_closure(
  p_establishment_id uuid,
  p_starts_on date,
  p_ends_on date,
  p_note text,
  p_import_key text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  -- The salon first, FOR UPDATE: a booking holds it (FOR SHARE, and the key
  -- of its rows) until it commits, so the closure waits for it and the
  -- deferred check sees it; a booking that comes later waits for the closure
  -- and then finds the day closed.
  perform 1 from public.establishments e where e.id = p_establishment_id for update;
  if p_starts_on is null or p_ends_on is null or p_ends_on < p_starts_on or p_ends_on - p_starts_on > 365 then
    raise exception 'invalid_closure_range';
  end if;
  insert into public.establishment_closures (establishment_id, starts_on, ends_on, note, import_key)
  values (p_establishment_id, p_starts_on, p_ends_on, private.clean_text(p_note, 120, 'note'), p_import_key)
  returning id into v_id;
  return v_id;
end;
$$;

create or replace function public.set_holiday_opening(p_establishment_id uuid, p_holiday_id uuid, p_opens boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  if not exists (select 1 from public.holidays h where h.id = p_holiday_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if coalesce(p_opens, false) then
    insert into public.establishment_holiday_openings (establishment_id, holiday_id)
    values (p_establishment_id, p_holiday_id)
    on conflict do nothing;
  else
    -- Closing on a holiday is a closure of that day: the salon first, FOR
    -- UPDATE, as in private.apply_closure.
    perform 1 from public.establishments e where e.id = p_establishment_id for update;
    delete from public.establishment_holiday_openings
    where establishment_id = p_establishment_id and holiday_id = p_holiday_id;
  end if;
end;
$$;

revoke execute on function private.apply_closure(uuid, date, date, text, text) from public, anon, authenticated, service_role;
revoke execute on function public.set_holiday_opening(uuid, uuid, boolean) from public, anon, service_role;
grant execute on function public.set_holiday_opening(uuid, uuid, boolean) to authenticated;

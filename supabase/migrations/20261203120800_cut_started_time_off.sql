-- Spec 009 (Horélia Negócios: catalog and team by the salon), FR-030 and
-- US-093 scenario 5, found by the front of the time off screens: cancelling
-- a time off that has already started ends only the rest of it. Before, the
-- whole time off was cancelled, the part already lived included.
--
-- public.cancel_time_off (spec 004) is recreated as it was, with the cut:
--   * under way (started, not ended): the end becomes now(), all_day off,
--     as private.release_future_agenda (F30) already cuts; the mirror
--     (private.mirror_staff_time_off, spec 005) shortens its block, so the
--     times from now on are free again; the history gets time_off.cut with
--     the old and new end only;
--   * ahead: cancelled whole, as before;
--   * already over (a time off cut before included): nothing changes, so
--     the part lived stays in the history. Before, it was deleted too.
-- Who may cancel does not change (owner and manager of the salon, or the
-- professional herself with login; private.acting_time_off_staff). Time off
-- does not mark the salon edits: the import never writes it (choice 8A).
-- Owner, signature, SECURITY DEFINER, empty search_path and grants stay
-- (create or replace).

create or replace function public.cancel_time_off(p_time_off_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid;
  v_row public.staff_time_off;
  v_now timestamptz := now();
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select t.staff_member_id into v_staff from public.staff_time_off t where t.id = p_time_off_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.acting_time_off_staff(v_staff);
  select * into v_row from public.staff_time_off t where t.id = p_time_off_id and t.deleted_at is null for update;
  if not found then
    return;
  end if;
  if v_row.starts_at < v_now and v_row.ends_at > v_now then
    -- Under way: only the rest stops counting (spec 009, FR-030). The part
    -- already lived stays; its mirror block is cut at the present and the
    -- times ahead are free again. The history keeps the old and new end,
    -- never the reason.
    update public.staff_time_off set ends_at = v_now, all_day = false where id = p_time_off_id;
    perform private.write_audit(
      v_row.establishment_id, 'time_off.cut', 'staff_time_off', v_row.id,
      jsonb_build_object('ends_at', v_row.ends_at), jsonb_build_object('ends_at', v_now)
    );
  elsif v_row.starts_at >= v_now then
    -- Ahead: cancelled whole, as before.
    update public.staff_time_off set deleted_at = v_now where id = p_time_off_id;
  end if;
  -- Already over (a cut one included): nothing changes, the history stays.
end;
$$;

revoke execute on function public.cancel_time_off(uuid) from public, anon, service_role;
grant execute on function public.cancel_time_off(uuid) to authenticated;

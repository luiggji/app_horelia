-- Spec 005 (agenda and booking), follow-up of 20261202130000 (review of the
-- release of stale blocks, findings 1 and 2):
--
-- 1. A block or a time off is refused on a deactivated record, with
--    staff_inactive. Deactivating a record releases what it had ahead
--    (20261202130000); without this, the owner or a manager could enter a
--    new time off (up to 366 days) or a block there right after, and hide the
--    times of the same account in another salon again, with nobody else able
--    to take it out. The check sits where every road passes: the INSERT of
--    agenda_blocks (block_agenda_time, and create_time_off and any write of
--    staff_time_off through its mirror, which runs in the same transaction
--    and undoes the time off). Appointments and buffers keep their own rules
--    (Q5: a deactivated record keeps its appointments). Activated again, the
--    record receives blocks again.
--
--    The same for a salon being closed: the INSERT locks the salon row
--    (FOR SHARE) and is refused with establishment_closed once the closing
--    commits; a closing sent during a block waits and then releases it.
--
-- 2. When the release runs (salon closed, record deactivated), what has
--    already started is cut at the present instead of being taken out whole:
--    a time off gets ends_at = now() (and all_day = false, since it no longer
--    ends at midnight; its mirror shortens the block), a block gets its period
--    cut at now(). The part already lived stays in the history and in the
--    salon's lists; nothing ahead counts any more. What has not started is
--    released as before (time off cancelled, block inactive).
--
-- 3. The one-off release of the salons already closed and the records
--    already inactive (private.release_stale_agenda of 20261202130000) runs
--    here, at the end, so it already cuts what has started instead of
--    cancelling it whole.
--
-- Both functions are recreated with `create or replace`, which keeps their
-- owner, signature, SECURITY DEFINER, empty search_path and grants
-- (135_refuse_blocks_on_inactive_staff checks them).

-- ---------------------------------------------------------------------------
-- 1. agenda_blocks_prepare, as 20261126120100 left it, plus staff_inactive
-- ---------------------------------------------------------------------------

create or replace function private.agenda_blocks_prepare()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_conflicts jsonb;
begin
  if tg_op = 'INSERT' or new.staff_member_id is distinct from old.staff_member_id then
    new.agenda_owner_id := private.agenda_owner_of(new.staff_member_id);
    if new.agenda_owner_id is null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
  end if;

  -- A deactivated record takes no new block nor time off (its appointments
  -- keep their rules).
  -- A closed salon takes no new block nor time off. guard_establishment_open
  -- reads the status without a lock; FOR SHARE here waits for a closing
  -- being committed (and is then refused), and makes a closing wait for this
  -- block, which it then releases: never an active block ahead in a closed
  -- salon. The salon first, then the record (the order every road takes).
  if tg_op = 'INSERT' and new.kind in ('block', 'time_off') and not exists (
    select 1 from public.establishments e where e.id = new.establishment_id and e.status <> 'closed' for share
  ) then
    raise exception 'establishment_closed';
  end if;

  -- FOR SHARE waits for a deactivation being committed (and is then
  -- refused), and makes a deactivation wait for this block, which it then
  -- releases: never an active block on an inactive record.
  if tg_op = 'INSERT' and new.kind in ('block', 'time_off') and not exists (
    select 1 from public.staff_members s where s.id = new.staff_member_id and s.active for share
  ) then
    raise exception 'staff_inactive';
  end if;

  if isempty(new.period) or lower(new.period) >= upper(new.period) then
    raise exception 'invalid_period';
  end if;

  if new.kind = 'block' then
    if char_length(new.note) > (private.agenda_limits()).note_max_length then
      raise exception 'reason_too_long';
    end if;
    if upper(new.period) - lower(new.period) > interval '24 hours' then
      raise exception 'invalid_period';
    end if;
    if tg_op = 'INSERT' and lower(new.period) < now() - interval '1 minute' then
      raise exception 'block_in_past';
    end if;
  end if;

  if not new.active then
    if tg_op = 'UPDATE' and old.active and new.released_at is null then
      new.released_at := now();
    end if;
    return new;
  end if;

  -- Blocks and time off over something active are refused with the list;
  -- appointments rely on the exclusion, which the booking functions turn
  -- into slot_unavailable.
  if new.kind in ('block', 'time_off')
    and (tg_op = 'INSERT' or new.period <> old.period or not old.active) then
    v_conflicts := private.agenda_conflicts(new.agenda_owner_id, new.period, new.id, new.kind <> 'time_off', new.establishment_id);
    if jsonb_array_length(v_conflicts) > 0 then
      raise exception 'agenda_conflict' using detail = v_conflicts::text;
    end if;
  end if;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- 2. release_future_agenda: what has started is cut at now(), what has not
--    is released. The counts keep their shape: time_off and blocks count
--    every row cut or released.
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
  return jsonb_build_object('time_off', v_time_off, 'blocks', v_blocks);
end;
$$;

-- ---------------------------------------------------------------------------
-- 3. What already exists, released once with the rules above (moved here
--    from the end of 20261202130000). Idempotent.
-- ---------------------------------------------------------------------------

select private.release_stale_agenda();

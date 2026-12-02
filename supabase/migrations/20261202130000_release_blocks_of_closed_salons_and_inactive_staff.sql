-- Spec 005 (agenda and booking), fix: the blocks and the time off of a salon
-- that closed, or of a record that was deactivated, kept taking the agenda of
-- the account (research R1: one person, one agenda in every salon where she
-- works). After the closing nobody could release them (the salon is
-- read-only), so they hid her times in the other salon for good; a record
-- deactivated in one salon did the same (review of the fix 20261201130000,
-- findings 1 and 2). Owner's decision of 02/12/2026 (decisions.md, 6.5,
-- option A): when a salon closes, or a record is deactivated, what it had
-- not yet lived stops counting anywhere (FR-003: a commitment "in any salon
-- where she works"; in a closed salon, or with an inactive record, she no
-- longer works there).
--
-- "Stops counting" is written in the data, at the moment of the change, not
-- skipped at read time:
--   * the time off of spec 004 that has not ended is cancelled
--     (staff_time_off.deleted_at), exactly as cancel_time_off does, so its
--     mirror releases the `time_off` block and the salon's lists agree;
--   * the `block` rows (and any `time_off` block left without its row) that
--     have not ended are released (active = false, released_at).
-- Every read of free times (the day, the month, the nearest and the next
-- free time, "sem preferência", the waitlist offer, booking and
-- rescheduling) goes through private.compute_slots, which already reads only
-- active blocks, and the exclusion agenda_blocks_no_overlap only holds
-- active ones: the times come back everywhere at once, and none is offered
-- and then refused. A filter at read time would have left the exclusion
-- refusing the booking. Releasing a block also enqueues the opening for
-- every approved salon of the same person (enqueue_block_opening), so the
-- waitlist there is told.
--
-- Appointments are not touched here: the closing already cancels the future
-- ones (Q6, FR-060) and a deactivated record keeps hers (Q5, FR-058), so
-- their blocks keep counting until the salon decides.
-- A suspended salon keeps everything (Q6, FR-059 say nothing about blocks;
-- the suspension is temporary). Nothing released comes back by itself: not
-- when the record is activated again, and a closed salon never reopens.

-- ---------------------------------------------------------------------------
-- The release: what a salon (or one record of it) had not yet lived.
-- Returns {"time_off": n, "blocks": m}. Idempotent: a second call finds
-- nothing and writes nothing. The audit reason is set only for its own
-- writes and given back as it was.
-- ---------------------------------------------------------------------------

create function private.release_future_agenda(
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
  v_time_off int;
  v_blocks int;
begin
  perform set_config('horelia.audit_reason', coalesce(p_reason, ''), true);

  -- The time off: cancelled as cancel_time_off does; the mirror releases
  -- its block (released_at = deleted_at).
  update public.staff_time_off t
  set deleted_at = v_now
  where t.establishment_id = p_establishment_id
    and (p_staff_member_id is null or t.staff_member_id = p_staff_member_id)
    and t.deleted_at is null
    and t.ends_at > v_now;
  get diagnostics v_time_off = row_count;

  -- The blocks of the salon, and any time off block the mirror left.
  -- The audit trigger of agenda_blocks logs each `block` released.
  update public.agenda_blocks b
  set active = false, released_at = v_now, released_by = (select auth.uid())
  where b.establishment_id = p_establishment_id
    and (p_staff_member_id is null or b.staff_member_id = p_staff_member_id)
    and b.active
    and b.kind in ('block', 'time_off')
    and upper(b.period) > v_now;
  get diagnostics v_blocks = row_count;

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
-- The closing: before the status turns `closed`, while the salon is still
-- open for writes (the guard reads the row before this update). A trigger,
-- not a line in close_establishment, so every road to `closed` does it
-- (close_establishment and the drafts the account deletion closes).
-- `establishments_guard` fires first and refuses a salon already closed.
-- ---------------------------------------------------------------------------

create function private.release_agenda_on_closing()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.release_future_agenda(new.id, null, 'establishment_closed');
  return new;
end;
$$;

create trigger establishments_release_agenda_on_closing
  before update of status on public.establishments
  for each row
  when (new.status = 'closed' and old.status is distinct from 'closed')
  execute function private.release_agenda_on_closing();

-- ---------------------------------------------------------------------------
-- The deactivation of a record, by any road (set_staff_member_active, the
-- import of spec 004). Activating it again brings nothing back.
-- ---------------------------------------------------------------------------

create function private.release_agenda_on_deactivation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.release_future_agenda(new.establishment_id, new.id, 'staff_member_deactivated');
  return null;
end;
$$;

create trigger staff_members_release_agenda_on_deactivation
  after update of active on public.staff_members
  for each row
  when (old.active and not new.active)
  execute function private.release_agenda_on_deactivation();

-- ---------------------------------------------------------------------------
-- What already exists: the salons already closed and the records already
-- inactive. A closed salon is read-only, so this runs under the mark the
-- guard already honours for updates (horelia.erasure), only inside its own
-- statement. Idempotent: run again, it releases nothing.
-- ---------------------------------------------------------------------------

create function private.release_stale_agenda()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_mark text := current_setting('horelia.erasure', true);
  v_row record;
  v_one jsonb;
  v_time_off int := 0;
  v_blocks int := 0;
begin
  perform set_config('horelia.erasure', 'on', true);
  for v_row in
    select e.id as establishment_id, null::uuid as staff_member_id, 'establishment_closed' as reason
    from public.establishments e
    where e.status = 'closed'
    union all
    select s.establishment_id, s.id, 'staff_member_deactivated'
    from public.staff_members s
    join public.establishments e on e.id = s.establishment_id
    where not s.active and e.status <> 'closed'
  loop
    v_one := private.release_future_agenda(v_row.establishment_id, v_row.staff_member_id, v_row.reason);
    v_time_off := v_time_off + (v_one ->> 'time_off')::int;
    v_blocks := v_blocks + (v_one ->> 'blocks')::int;
  end loop;
  perform set_config('horelia.erasure', coalesce(v_mark, ''), true);
  return jsonb_build_object('time_off', v_time_off, 'blocks', v_blocks);
end;
$$;

-- Only `postgres` (the default privileges already keep EXECUTE from PUBLIC
-- and the API roles; said again so no reader has to know that).
revoke execute on function private.release_future_agenda(uuid, uuid, text) from public, anon, authenticated, service_role;
revoke execute on function private.release_agenda_on_closing() from public, anon, authenticated, service_role;
revoke execute on function private.release_agenda_on_deactivation() from public, anon, authenticated, service_role;
revoke execute on function private.release_stale_agenda() from public, anon, authenticated, service_role;

-- The one-off release of what already exists runs at the end of
-- 20261202130100, which recreates release_future_agenda to cut what has
-- already started instead of cancelling it whole; both migrations go
-- together.

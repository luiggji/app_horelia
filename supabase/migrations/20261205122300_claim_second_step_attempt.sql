-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), note R-N5 of the recheck of the security review: calls to /verify
-- (or /recover) of the function second-step at the same time all read the
-- lock before the first error was counted, which gave a few more tries per
-- burst than the five of FR-025. Now the try is counted and checked against
-- the limit in one statement, before the code is checked:
-- - claim_second_step_attempt takes the row of the person (for update),
--   refuses while a lock is in force and otherwise counts the try; the
--   fifth try in a row puts the lock of 15 minutes at once. It answers
--   whether the try may go on and the end of the lock now in force.
-- - A right code clears the count, as before (record_second_step_attempt
--   with p_ok true), so the try that was counted does not stay.
-- - release_second_step_attempt gives back a try that never checked a code
--   (Auth refused the call for another reason: too many calls, a factor
--   that is not hers, Auth down): as before, those do not count.
-- The old functions stay as they were, for the function already published.
-- Only the service role calls these (the function second-step).
-- FR-025 of 010; research R4; note R-N5.

create function private.claim_second_step_attempt(p_profile_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row private.second_factor_attempts;
begin
  if p_profile_id is null then
    raise exception 'invalid_request';
  end if;
  insert into private.second_factor_attempts (profile_id, failures, window_started_at)
  values (p_profile_id, 0, now())
  on conflict (profile_id) do nothing;
  select * into v_row from private.second_factor_attempts a where a.profile_id = p_profile_id for update;
  -- A lock that passed starts a new count.
  if v_row.locked_until is not null and v_row.locked_until <= now() then
    v_row.failures := 0;
    v_row.locked_until := null;
    v_row.window_started_at := now();
  end if;
  if v_row.locked_until is not null then
    return jsonb_build_object('allowed', false, 'locked_until', v_row.locked_until);
  end if;
  v_row.failures := v_row.failures + 1;
  if v_row.failures >= 5 then
    v_row.locked_until := now() + interval '15 minutes';
  end if;
  update private.second_factor_attempts
  set failures = v_row.failures, window_started_at = v_row.window_started_at, locked_until = v_row.locked_until
  where profile_id = p_profile_id;
  return jsonb_build_object('allowed', true, 'locked_until', v_row.locked_until);
end;
$$;

create function private.release_second_step_attempt(p_profile_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_profile_id is null then
    raise exception 'invalid_request';
  end if;
  -- Below five, no lock: the try given back may have been the fifth.
  update private.second_factor_attempts a
  set failures = greatest(a.failures - 1, 0),
      locked_until = case when a.failures - 1 < 5 then null else a.locked_until end
  where a.profile_id = p_profile_id and a.failures > 0;
end;
$$;

create function public.claim_second_step_attempt(p_profile_id uuid)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.claim_second_step_attempt(p_profile_id);
$$;

create function public.release_second_step_attempt(p_profile_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.release_second_step_attempt(p_profile_id);
$$;

revoke execute on function private.claim_second_step_attempt(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.release_second_step_attempt(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.claim_second_step_attempt(uuid) from public, anon, authenticated;
revoke execute on function public.release_second_step_attempt(uuid) from public, anon, authenticated;
grant execute on function public.claim_second_step_attempt(uuid) to service_role;
grant execute on function public.release_second_step_attempt(uuid) to service_role;

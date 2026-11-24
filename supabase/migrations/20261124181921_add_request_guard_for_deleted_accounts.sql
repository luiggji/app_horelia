-- Spec 003 (conta e acesso), migration 13: no API call from a deleted
-- account (FR-024, FR-030; research R9; ADR-0027). After a deletion, the
-- access token of another device stays valid for up to an hour, though it
-- no longer refreshes. PostgREST runs this function before every request
-- (db_pre_request), with the role of the request, and refuses the one that
-- comes from a deleted profile. The app treats account_deleted as a session
-- ended by the server.
--
-- On its own, so that plan B (an assert at the start of each writing
-- function) can replace it cleanly if the cloud refuses the `alter role`.
-- Storage and Realtime do not go through PostgREST: the specs that use them
-- check there.

create function public.guard_request()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    return;
  end if;
  if exists (
    select 1 from public.profiles p
    where p.id = v_uid and p.deleted_at is not null
  ) then
    raise exception 'account_deleted';
  end if;
end;
$$;

-- PostgREST calls it as anon, authenticated or service_role.
grant execute on function public.guard_request() to anon, authenticated, service_role;

alter role authenticator set pgrst.db_pre_request = 'public.guard_request';
notify pgrst, 'reload config';

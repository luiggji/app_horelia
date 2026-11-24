-- C12 (spec 004, Q5d, FR-017): when an account is deleted, her professional
-- records stay in each salon, without the link to the account. Spec 003 fills
-- profiles.deleted_at inside private.erase_account, whatever the path (the
-- app, the panel, the admin API), so the trigger sits on that column.
--
-- The audit trigger of staff_members records staff_member.unlinked for each
-- record. In a closed establishment the update passes the read-only guard
-- through the horelia.erasure mark the deletion sets for its transaction
-- (spec 003, migration 12).
create function private.detach_staff_records()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.staff_members s
  set profile_id = null
  where s.profile_id = new.id;
  return null;
end;
$$;

create trigger profiles_detach_staff_records
  after update of deleted_at on public.profiles
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.detach_staff_records();

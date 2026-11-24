-- Spec 003 (conta e acesso), migration 10: what the account goes through in
-- its life, kept on the profile. Which version of the Terms and of the
-- Privacy Policy she accepted and when (FR-007), and when the account was
-- deleted (FR-030). specs/003-conta-e-acesso/data-model.md, "public.profiles".

alter table public.profiles
  add column terms_version text,
  add column terms_accepted_at timestamptz,
  add column privacy_version text,
  add column privacy_accepted_at timestamptz,
  add column deleted_at timestamptz;

-- A deleted account keeps only its id and dates: no name, phone or
-- acceptance (FR-030, FR-031).
alter table public.profiles
  add constraint profiles_anonymous_when_deleted check (
    deleted_at is null
    or (
      full_name is null
      and phone_e164 is null
      and terms_version is null
      and terms_accepted_at is null
      and privacy_version is null
      and privacy_accepted_at is null
    )
  );

comment on column public.profiles.deleted_at is
  'When the account was deleted (spec 003). The profile stays, anonymous, for the rows that point to it.';

-- The same validation as spec 001, plus: nothing writes on a deleted
-- profile, whoever asks (account_deleted). The deletion itself is the only
-- exception: it runs with the horelia.erasure mark of its own transaction,
-- which no API call can set.
create or replace function private.profiles_validate()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE'
    and old.deleted_at is not null
    and coalesce(current_setting('horelia.erasure', true), '') <> 'on' then
    raise exception 'account_deleted';
  end if;

  new.full_name := nullif(btrim(new.full_name), '');
  new.phone_e164 := nullif(btrim(new.phone_e164), '');
  if new.full_name is not null and char_length(new.full_name) not between 2 and 120 then
    raise exception 'invalid_name';
  end if;
  if new.phone_e164 is not null and not private.is_valid_br_phone(new.phone_e164, true) then
    raise exception 'invalid_phone';
  end if;
  return new;
end;
$$;

-- No new grant: the person still edits only full_name and phone_e164 (spec
-- 001). The acceptance columns are written by accept_legal_terms (migration
-- 11) and deleted_at by the deletion (migration 12).

-- profiles (spec 001, FR-001; research R9): the profile is born with the
-- account, and each person reads and edits only her own name and phone.
begin;

select plan(24);

select tests.create_user('ana@example.com', 'Ana Souza', 'a0000000-0000-4000-8000-000000000001');
select tests.create_user('bia@example.com', null, 'a0000000-0000-4000-8000-000000000002');
select tests.create_user('cy@example.com', 'C', 'a0000000-0000-4000-8000-000000000003');

-- Born with the account.
select is(
  (select full_name from public.profiles where id = 'a0000000-0000-4000-8000-000000000001'),
  'Ana Souza',
  'the profile is created with the name the provider sent'
);
select ok(
  exists (
    select 1 from public.profiles
    where id = 'a0000000-0000-4000-8000-000000000002' and full_name is null and phone_e164 is null
  ),
  'without a name from the provider, the profile starts empty'
);
select is(
  (select full_name from public.profiles where id = 'a0000000-0000-4000-8000-000000000003'),
  null,
  'a name outside the rule is dropped instead of blocking the account'
);

-- Each person sees only her own profile.
select tests.act_as('a0000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select id from public.profiles $$,
  $$ values ('a0000000-0000-4000-8000-000000000001'::uuid) $$,
  'a person reads only her own profile'
);

select is(
  tests.affected($$
    update public.profiles
    set full_name = 'Ana Lima', phone_e164 = '+5543900000001'
    where id = 'a0000000-0000-4000-8000-000000000001'
  $$),
  1,
  'she edits her own name and phone'
);
select is(
  (select phone_e164 from public.profiles where id = 'a0000000-0000-4000-8000-000000000001'),
  '+5543900000001',
  'the phone is saved'
);

select is(
  tests.affected($$
    update public.profiles set full_name = 'Outra' where id = 'a0000000-0000-4000-8000-000000000002'
  $$),
  0,
  'she cannot edit another person''s profile'
);

select throws_ok(
  $$ update public.profiles set id = gen_random_uuid() where id = 'a0000000-0000-4000-8000-000000000001' $$,
  '42501',
  null,
  'the id is not editable'
);
select throws_ok(
  $$ update public.profiles set created_at = now() where id = 'a0000000-0000-4000-8000-000000000001' $$,
  '42501',
  null,
  'created_at is not editable'
);
select throws_ok(
  $$ insert into public.profiles (id) values (gen_random_uuid()) $$,
  '42501',
  null,
  'nobody inserts a profile directly'
);
select throws_ok(
  $$ delete from public.profiles where id = 'a0000000-0000-4000-8000-000000000001' $$,
  '42501',
  null,
  'nobody deletes a profile directly'
);

-- Validation with codes.
select throws_ok(
  $$ update public.profiles set phone_e164 = '+554300000001' where id = 'a0000000-0000-4000-8000-000000000001' $$,
  'P0001',
  'invalid_phone',
  'the phone must be a mobile with the 9'
);
select throws_ok(
  $$ update public.profiles set full_name = 'A' where id = 'a0000000-0000-4000-8000-000000000001' $$,
  'P0001',
  'invalid_name',
  'the name needs 2 to 120 characters'
);
select is(
  tests.affected($$
    update public.profiles set full_name = '   ' where id = 'a0000000-0000-4000-8000-000000000001'
  $$),
  1,
  'a blank name is accepted'
);
select is(
  (select full_name from public.profiles where id = 'a0000000-0000-4000-8000-000000000001'),
  null,
  'and stored as empty'
);

-- Visitors read nothing.
select tests.act_as_anon();
select throws_ok(
  $$ select * from public.profiles $$,
  '42501',
  null,
  'a visitor cannot read profiles'
);

-- Spec 003, migration 10: the acceptance and deletion columns.
select tests.act_as_postgres();
select ok(
  exists (
    select 1 from public.profiles
    where id = 'a0000000-0000-4000-8000-000000000001'
      and terms_version is null and terms_accepted_at is null
      and privacy_version is null and privacy_accepted_at is null
      and deleted_at is null
  ),
  'the acceptance and deletion columns are born empty'
);

select tests.act_as('a0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ update public.profiles set terms_version = 'x', terms_accepted_at = now() where id = 'a0000000-0000-4000-8000-000000000001' $$,
  '42501',
  null,
  'she cannot write the Terms acceptance directly'
);
select throws_ok(
  $$ update public.profiles set privacy_version = 'x' where id = 'a0000000-0000-4000-8000-000000000001' $$,
  '42501',
  null,
  'she cannot write the Privacy Policy acceptance directly'
);
select throws_ok(
  $$ update public.profiles set deleted_at = now() where id = 'a0000000-0000-4000-8000-000000000001' $$,
  '42501',
  null,
  'she cannot mark her profile as deleted directly'
);

-- A deleted profile is anonymous and nobody writes on it any more.
select tests.act_as_postgres();
select throws_ok(
  $$ update public.profiles set deleted_at = now() where id = 'a0000000-0000-4000-8000-000000000001' $$,
  '23514',
  null,
  'a deleted profile cannot keep a name or a phone'
);
update public.profiles
set full_name = null, phone_e164 = null, deleted_at = now()
where id = 'a0000000-0000-4000-8000-000000000003';
select throws_ok(
  $$ update public.profiles set full_name = 'Cy Lima' where id = 'a0000000-0000-4000-8000-000000000003' $$,
  'P0001',
  'account_deleted',
  'a deleted profile refuses any change, even from the database owner'
);
select tests.act_as('a0000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ update public.profiles set full_name = 'Cy Lima' where id = 'a0000000-0000-4000-8000-000000000003' $$,
  'P0001',
  'account_deleted',
  'a deleted account cannot edit its old profile'
);

-- Deleting the login account keeps the profile, anonymous (spec 003,
-- migration 12; the details are in 091_account_deletion).
select tests.act_as_postgres();
delete from auth.users where id = 'a0000000-0000-4000-8000-000000000002';
select ok(
  (select full_name is null and phone_e164 is null and deleted_at is not null
   from public.profiles where id = 'a0000000-0000-4000-8000-000000000002'),
  'deleting the account keeps its profile, anonymous'
);

select * from finish();
rollback;

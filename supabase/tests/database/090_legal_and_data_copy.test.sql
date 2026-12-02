-- Spec 003, migration 11: the acceptance of the Terms and the Policy
-- (FR-007, research R20) and the request for a copy of the data (FR-037,
-- research R21).
begin;

select plan(22);

select tests.create_user('ana@example.com', 'Ana Souza', '90000000-0000-4000-8000-000000000001');
select tests.create_user('bia@example.com', null, '90000000-0000-4000-8000-000000000002');
select tests.create_user('cy@example.com', null, '90000000-0000-4000-8000-000000000003');
update public.profiles set phone_e164 = '+5543900000001' where id = '90000000-0000-4000-8000-000000000001';
update public.profiles set deleted_at = now() where id = '90000000-0000-4000-8000-000000000003';

-- Acceptance of the versions in force.
select tests.act_as('90000000-0000-4000-8000-000000000001');
select is(
  public.accept_legal_terms(),
  '{"terms_version": "2026-11-rascunho", "privacy_version": "2026-11-rascunho"}'::jsonb,
  'accepting records the versions in force and returns them'
);
select ok(
  (select terms_accepted_at is not null and privacy_accepted_at is not null from public.profiles),
  'and the time of each acceptance'
);

-- Calling again with the same versions changes nothing.
select tests.act_as_postgres();
update public.profiles
set terms_accepted_at = '2026-11-24 10:00+00', privacy_accepted_at = '2026-11-24 10:00+00'
where id = '90000000-0000-4000-8000-000000000001';
select tests.act_as('90000000-0000-4000-8000-000000000001');
select public.accept_legal_terms();
select is(
  (select terms_accepted_at from public.profiles),
  '2026-11-24 10:00+00'::timestamptz,
  'accepting the same version again keeps the first time'
);

-- A new published version is recorded on the next call; one published in
-- the future is not in force yet.
select tests.act_as_postgres();
insert into private.legal_document_versions (kind, version, published_at)
values
  ('terms', '2026-12', now() - interval '1 second'),
  ('privacy', '2027-01', now() + interval '1 day');
select tests.act_as('90000000-0000-4000-8000-000000000001');
select is(
  public.accept_legal_terms(),
  '{"terms_version": "2026-12", "privacy_version": "2026-11-rascunho"}'::jsonb,
  'a new version in force is recorded; a future one is not'
);
select is(
  (select terms_accepted_at from public.profiles),
  now(),
  'the new acceptance has a new time'
);
select is(
  (select privacy_accepted_at from public.profiles),
  '2026-11-24 10:00+00'::timestamptz,
  'the unchanged document keeps its time'
);

-- Request for a copy of the data.
select is(
  (public.request_data_copy() ->> 'already_requested')::boolean,
  false,
  'the first request is recorded'
);
select is(
  (public.request_data_copy() ->> 'already_requested')::boolean,
  true,
  'asking again returns the request already open'
);
select is(
  (public.request_data_copy() ->> 'requested_at')::timestamptz,
  now(),
  'with the date of the first request'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from private.data_copy_requests where profile_id = '90000000-0000-4000-8000-000000000001'),
  1,
  'one open request per account'
);
select throws_ok(
  $$ insert into private.data_copy_requests (profile_id) values ('90000000-0000-4000-8000-000000000001') $$,
  '23505',
  null,
  'the database refuses a second open request'
);

-- Only a complete sign-up asks for a copy.
select tests.act_as('90000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ select public.request_data_copy() $$,
  'P0001',
  'profile_incomplete',
  'an account without name and phone cannot ask for a copy'
);

-- A deleted account is refused.
select tests.act_as('90000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select public.accept_legal_terms() $$,
  'P0001',
  'account_deleted',
  'a deleted account cannot accept the terms'
);
select throws_ok(
  $$ select public.request_data_copy() $$,
  'P0001',
  'account_deleted',
  'a deleted account cannot ask for a copy'
);

-- Guests reach nothing; the tables stay out of the API.
select tests.act_as_anon();
select throws_ok(
  $$ select public.accept_legal_terms() $$,
  '42501',
  null,
  'a guest cannot call accept_legal_terms'
);
select throws_ok(
  $$ select public.request_data_copy() $$,
  '42501',
  null,
  'a guest cannot call request_data_copy'
);
select tests.act_as('90000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select * from private.data_copy_requests $$,
  '42501',
  null,
  'a signed-in person cannot read the requests table'
);

-- The export, for the owner in the SQL Editor.
select tests.act_as_postgres();
select is(
  private.account_data_export('90000000-0000-4000-8000-000000000001') -> 'account' ->> 'email',
  'ana@example.com',
  'the export has the e-mail of the account'
);
select is(
  jsonb_array_length(private.account_data_export('90000000-0000-4000-8000-000000000001') -> 'data_copy_requests'),
  1,
  'and the requests'
);
-- Spec 005 (M12) replaced the stub; spec 006 (M4) turned reminder_lead into
-- notification_preferences (the defaults when nothing was chosen) and added
-- push_devices. Empty for a person with no agenda (the cases with data are
-- in 131 and 143).
select is(
  private.account_data_export('90000000-0000-4000-8000-000000000001') -> 'agenda',
  '{"appointments": [], "waitlist": [], "notifications": [], "push_devices": [],
    "notification_preferences": {"reminder_lead": "hours_24", "waitlist_opening": true, "push": true, "email": true, "review_invitation": true}}'::jsonb,
  'the agenda part of the copy has the keys of specs 005 and 006, empty with no agenda'
);
select ok(
  not has_function_privilege('authenticated', 'private.export_agenda_data(uuid)', 'execute')
    and not has_function_privilege('anon', 'private.export_agenda_data(uuid)', 'execute'),
  'no API role runs the agenda part of the copy'
);
select ok(
  not has_function_privilege('authenticated', 'private.account_data_export(uuid)', 'execute')
    and not has_function_privilege('anon', 'private.account_data_export(uuid)', 'execute'),
  'no API role runs the export'
);

select * from finish();
rollback;

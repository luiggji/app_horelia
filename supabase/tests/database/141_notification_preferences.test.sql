-- The choices of CLI-62 (spec 006, M2; US-064; FR-029, FR-031 to FR-034;
-- research R8): the defaults of Q3, one key per call, the refusals, a
-- deleted account, and one account never reading or changing the choices of
-- another (isolation between accounts).
begin;

select plan(22);

select tests.create_client('maria@preferencias.test', 'Maria Preferencias', '+5543990000151', '14100000-0000-4000-8000-000000000001');
select tests.create_client('joana@preferencias.test', 'Joana Preferencias', '+5543990000152', '14100000-0000-4000-8000-000000000002');
select tests.create_client('lia@preferencias.test', 'Lia Preferencias', '+5543990000153', '14100000-0000-4000-8000-000000000003');
-- Joana has the row of spec 005, saved before this slice.
insert into public.profile_notification_preferences (profile_id, reminder_lead)
values ('14100000-0000-4000-8000-000000000002', 'hours_6');

-- ---------------------------------------------------------------------------
-- Defaults (Q3)
-- ---------------------------------------------------------------------------
select tests.act_as('14100000-0000-4000-8000-000000000001');
select is(
  public.get_notification_preferences(),
  '{"reminder_lead": "hours_24", "waitlist_opening": true, "push": true, "email": true, "review_invitation": true}'::jsonb,
  'an account with no row reads the defaults: everything on, 24 h'
);
select tests.act_as('14100000-0000-4000-8000-000000000002');
select is(
  public.get_notification_preferences(),
  '{"reminder_lead": "hours_6", "waitlist_opening": true, "push": true, "email": true, "review_invitation": true}'::jsonb,
  'an account with the row of spec 005 keeps her lead and gets the new keys on'
);

-- ---------------------------------------------------------------------------
-- One key per call (FR-034)
-- ---------------------------------------------------------------------------
select tests.act_as('14100000-0000-4000-8000-000000000001');
select is(
  public.set_notification_preference('waitlist_opening', false),
  '{"reminder_lead": "hours_24", "waitlist_opening": false, "push": true, "email": true, "review_invitation": true}'::jsonb,
  'changing one key returns the four choices, only that one changed'
);
-- Another device of hers changes another key right after.
select is(
  public.set_notification_preference('push', false),
  '{"reminder_lead": "hours_24", "waitlist_opening": false, "push": false, "email": true, "review_invitation": true}'::jsonb,
  'a second key does not undo the first one'
);
select is(
  public.set_notification_preference('email', false) - 'reminder_lead',
  '{"waitlist_opening": false, "push": false, "email": false, "review_invitation": true}'::jsonb,
  'the e-mail key changes alone too'
);
select is(public.save_notification_preferences('hours_2') ->> 'reminder_lead', 'hours_2',
  'saving the lead (CLI-46) still works');
select is(
  public.get_notification_preferences(),
  '{"reminder_lead": "hours_2", "waitlist_opening": false, "push": false, "email": false, "review_invitation": true}'::jsonb,
  'and keeps the three keys'
);
select is(
  public.set_notification_preference('push', true),
  public.set_notification_preference('push', true),
  'the same value twice gives the same answer (a double tap is safe)'
);
select tests.act_as('14100000-0000-4000-8000-000000000002');
select is(
  public.set_notification_preference('email', false),
  '{"reminder_lead": "hours_6", "waitlist_opening": true, "push": true, "email": false, "review_invitation": true}'::jsonb,
  'on the row of spec 005, the lead stays'
);

-- ---------------------------------------------------------------------------
-- Refusals
-- ---------------------------------------------------------------------------
select throws_ok($$ select public.set_notification_preference('marketing', true) $$, 'P0001', 'invalid_preference_key',
  'an unknown key is refused');
select throws_ok($$ select public.set_notification_preference('reminder_lead', true) $$, 'P0001', 'invalid_preference_key',
  'the lead is not a key of this function');
select throws_ok($$ select public.set_notification_preference(null, true) $$, 'P0001', 'invalid_preference_key',
  'a missing key is refused');
select throws_ok($$ select public.set_notification_preference('push', null) $$, 'P0001', 'invalid_preference_value',
  'a missing value is refused');

-- ---------------------------------------------------------------------------
-- Isolation between accounts, and no direct write
-- ---------------------------------------------------------------------------
select tests.act_as('14100000-0000-4000-8000-000000000001');
select results_eq(
  $$ select profile_id, waitlist_opening, push_enabled, email_enabled from public.profile_notification_preferences $$,
  $$ values ('14100000-0000-4000-8000-000000000001'::uuid, false, true, false) $$,
  'an account reads only her own row'
);
select throws_ok(
  $$ update public.profile_notification_preferences set push_enabled = true $$,
  '42501', null, 'no direct update of the preferences'
);
select throws_ok(
  $$ insert into public.profile_notification_preferences (profile_id, push_enabled) values ('14100000-0000-4000-8000-000000000003', false) $$,
  '42501', null, 'no direct insert of the preferences (not even for another account)'
);
select tests.act_as_postgres();
select results_eq(
  $$ select waitlist_opening, push_enabled, email_enabled, reminder_lead::text from public.profile_notification_preferences
     where profile_id = '14100000-0000-4000-8000-000000000002' $$,
  $$ values (true, true, false, 'hours_6') $$,
  'the changes of one account never touched the row of another'
);
select is((select count(*)::int from public.profile_notification_preferences where profile_id = '14100000-0000-4000-8000-000000000003'), 0,
  'an account that never chose has no row');
select tests.act_as_anon();
select throws_ok($$ select public.get_notification_preferences() $$, '42501', null, 'a visitor cannot read preferences');
select throws_ok($$ select public.set_notification_preference('push', false) $$, '42501', null, 'nor change them');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- A deleted account (FR-024)
-- ---------------------------------------------------------------------------
select private.erase_account('14100000-0000-4000-8000-000000000003', 'admin');
select tests.act_as('14100000-0000-4000-8000-000000000003');
select throws_ok($$ select public.set_notification_preference('push', false) $$, 'P0001', 'account_deleted',
  'a deleted account cannot change a preference');
select tests.act_as_postgres();
select is((select count(*)::int from public.profile_notification_preferences where profile_id = '14100000-0000-4000-8000-000000000003'), 0,
  'and no row was written for her');

select * from finish();
rollback;

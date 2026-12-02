-- What a deleted account does to her devices, the summary of the deletion,
-- the copy of her data, and the jobs of 90 days (spec 006, M4; US-062;
-- FR-022, FR-039, FR-040, FR-045; SC-007; CLAUDE.md, section 7, rule 12).
-- The deletion runs private.erase_account of spec 003.
begin;

select plan(19);

select tests.create_user('dona@efeitospush.test', 'Dona Efeitos Push', '14300000-0000-4000-8000-000000000001');
select tests.create_client('maria@efeitospush.test', 'Maria Efeitos', '+5543990000171', '14300000-0000-4000-8000-000000000002');
select tests.create_client('joana@efeitospush.test', 'Joana Efeitos', '+5543990000172', '14300000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('14300000-0000-4000-8000-000000000001', '143a0000-0000-4000-8000-00000000000a');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '143a0000-0000-4000-8000-00000000000a', h.id from public.holidays h;

select tests.act_as('14300000-0000-4000-8000-000000000002');
select public.register_push_device('codigo-falso-143-maria-a', 'prod', '0.1.0+1');
select public.register_push_device('codigo-falso-143-maria-b', 'stg');
select public.set_notification_preference('waitlist_opening', false);
select tests.act_as('14300000-0000-4000-8000-000000000003');
select public.register_push_device('codigo-falso-143-joana', 'prod');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- The summary (CLI-64) counts only her devices
-- ---------------------------------------------------------------------------
select tests.act_as('14300000-0000-4000-8000-000000000002');
select is((public.get_account_deletion_summary() ->> 'push_devices')::int, 2, 'the summary counts her devices');
select tests.act_as('14300000-0000-4000-8000-000000000003');
select is((public.get_account_deletion_summary() ->> 'push_devices')::int, 1, 'and another account counts only hers');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- The copy of her data: the four choices, the devices without code nor id
-- ---------------------------------------------------------------------------
create temp table x on commit drop as
select private.account_data_export('14300000-0000-4000-8000-000000000002') as j;
select is(
  (select j -> 'agenda' -> 'notification_preferences' from x),
  '{"reminder_lead": "hours_24", "waitlist_opening": false, "push": true, "email": true, "review_invitation": true}'::jsonb,
  'the copy has her four choices'
);
select ok(not ((select j -> 'agenda' from x) ? 'reminder_lead'), 'in place of the old key reminder_lead');
select is(
  (select array_agg(distinct k order by k) from x, jsonb_array_elements(j -> 'agenda' -> 'push_devices') as d, jsonb_object_keys(d) as k),
  array['app_flavor', 'created_at', 'last_seen_at', 'platform'],
  'each device with its platform, flavor and dates only'
);
select is((select jsonb_array_length(j -> 'agenda' -> 'push_devices') from x), 2, 'both of her devices, none of another account');
select is(
  (select count(*)::int from x, public.push_devices d
   where position('token' in x.j::text) > 0 or position(d.token in x.j::text) > 0 or position(d.id::text in x.j::text) > 0),
  0,
  'the word token, a device code and a device id appear nowhere in the copy (FR-045)'
);

-- ---------------------------------------------------------------------------
-- Deletion: all of her devices go, in the same transaction, and only hers
-- ---------------------------------------------------------------------------
-- A failure in the middle of the deletion undoes it whole (spec 003, FR-029).
create function pg_temp.fail_deletion() returns trigger language plpgsql as $$
  begin raise exception 'test_failure_mid_deletion'; end $$;
create trigger zz_fail_deletion after update of deleted_at on public.profiles
  for each row execute function pg_temp.fail_deletion();
select throws_ok(
  $$ select private.erase_account('14300000-0000-4000-8000-000000000002', 'admin') $$,
  'P0001', 'test_failure_mid_deletion', 'a deletion that fails in the middle raises'
);
select is((select count(*)::int from public.push_devices where profile_id = '14300000-0000-4000-8000-000000000002'), 2,
  'and her devices are still there (all or nothing)');
drop trigger zz_fail_deletion on public.profiles;

-- A push in the queue for her when she deletes the account.
select private.set_notification_channel('push', true);
create temp table q on commit drop as
select private.notify('appointment_cancelled_by_establishment', '143a0000-0000-4000-8000-00000000000a',
  '14300000-0000-4000-8000-000000000002', null, null, now(),
  jsonb_build_object('establishment_name', 'Studio Bela Flor', 'starts_at', now() + interval '1 day'), 't143:queued', now()) as nid;
select is(
  (select status::text from public.notification_deliveries where notification_id = (select nid from q) and channel = 'push'),
  'queued',
  'a push of hers is in the queue'
);

select private.erase_account('14300000-0000-4000-8000-000000000002', 'admin');
select is((select count(*)::int from public.push_devices where profile_id = '14300000-0000-4000-8000-000000000002'), 0,
  'the deletion forgets all of her devices');
select is((select count(*)::int from public.push_devices where profile_id = '14300000-0000-4000-8000-000000000003'), 1,
  'and keeps the devices of another account');
select is((select count(*)::int from public.notification_deliveries where notification_id = (select nid from q)), 0,
  'her queued push goes with her notices');
select is(
  (select count(*)::int from jsonb_array_elements(private.claim_notification_deliveries_at(50, tests.at(current_date + 1, '12:00'))) as i
   where i::text like '%codigo-falso-143-maria%'),
  0,
  'and no push to her is handed to the sending function'
);
select is(
  (select jsonb_array_length(private.account_data_export('14300000-0000-4000-8000-000000000002') -> 'agenda' -> 'push_devices')),
  0,
  'the copy after the deletion has no device'
);

-- ---------------------------------------------------------------------------
-- The daily job and the 90 days
-- ---------------------------------------------------------------------------
select results_eq(
  $$ select schedule, command from cron.job where jobname = 'push-purge-devices' $$,
  $$ values ('41 4 * * *'::text, 'select private.purge_stale_push_devices(now())'::text) $$,
  'the job push-purge-devices runs every day at 4h41 UTC'
);
select tests.act_as('14300000-0000-4000-8000-000000000003');
select public.register_push_device('codigo-falso-143-joana-velho', 'prod');
select tests.act_as_postgres();
update public.push_devices set last_seen_at = now() - interval '91 days' where right(token, 6) = '-velho';
update public.push_devices set last_seen_at = now() - interval '89 days' where right(token, 6) = '-joana';
select is(private.purge_stale_push_devices(now()), 1, 'the purge forgets one device');
select results_eq(
  $$ select token from public.push_devices where profile_id = '14300000-0000-4000-8000-000000000003' $$,
  $$ values ('codigo-falso-143-joana'::text) $$,
  'the one not seen for 91 days goes, the one of 89 days stays'
);

-- The 90 days of spec 005 take the push deliveries along (FR-039).
create temp table old on commit drop as
select private.notify('appointment_cancelled_by_establishment', '143a0000-0000-4000-8000-00000000000a',
  '14300000-0000-4000-8000-000000000003', null, null, now(),
  jsonb_build_object('establishment_name', 'Studio Bela Flor', 'starts_at', now() + interval '1 day'), 't143:old', now()) as nid,
  private.notify('appointment_cancelled_by_establishment', '143a0000-0000-4000-8000-00000000000a',
  '14300000-0000-4000-8000-000000000003', null, null, now(),
  jsonb_build_object('establishment_name', 'Studio Bela Flor', 'starts_at', now() + interval '2 days'), 't143:old2', now()) as nid2;
update public.notification_deliveries set created_at = now() - interval '91 days'
where notification_id = (select nid from old) and channel = 'push';
update public.notifications set read_at = now() - interval '91 days', delivered_at = now() - interval '92 days'
where id = (select nid2 from old);
select private.purge_notification_deliveries(now());
select private.purge_old_notifications(now());
select results_eq(
  $$ select (select count(*)::int from public.notification_deliveries where notification_id = (select nid from old) and channel = 'push'),
            (select count(*)::int from public.notification_deliveries where notification_id = (select nid2 from old) and channel = 'push') $$,
  $$ values (0, 0) $$,
  'a push delivery older than 90 days goes, and so does the push of a notice read 90 days ago'
);

select * from finish();
rollback;

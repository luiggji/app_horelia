-- Foundation guards (ADR-0021). They run on every `supabase test db` and keep
-- the rules of CLAUDE.md, section 7, true as the schema grows.
begin;

select plan(91);

-- The extensions of the MVP are installed.
select has_extension('btree_gist', 'btree_gist is installed');
select has_extension('postgis', 'postgis is installed');
select has_extension('pg_trgm', 'pg_trgm is installed');
select has_extension('unaccent', 'unaccent is installed');
select has_extension('pg_cron', 'pg_cron is installed');
select has_extension('pgmq', 'pgmq is installed');
-- Spec 003: pg_cron calls the account-cleanup function through pg_net.
select has_extension('pg_net', 'pg_net is installed');

-- Rule 2: every table in public and private has row level security.
select is_empty(
  $$
    select n.nspname || '.' || c.relname
    from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid = c.relnamespace
    where n.nspname in ('public', 'private')
      and c.relkind in ('r', 'p')
      and not c.relrowsecurity
  $$,
  'every table in public and private has row level security enabled'
);

-- Spec 003: the tables of private are out of the API. No API role holds any
-- privilege on them; only functions read and write them.
select is_empty(
  $$
    select c.relname || ' ' || r.rolname
    from pg_catalog.pg_class c
    join pg_catalog.pg_namespace n on n.oid = c.relnamespace
    cross join (values ('anon'), ('authenticated'), ('service_role')) as r(rolname)
    where n.nspname = 'private'
      and c.relkind in ('r', 'p', 'v', 'm', 'f')
      and (
        has_table_privilege(r.rolname, c.oid, 'select, insert, update, delete, truncate, references, trigger')
        or has_any_column_privilege(r.rolname, c.oid, 'select, insert, update, references')
      )
  $$,
  'no API role has a privilege on a table of private'
);

-- Rule 5: every SECURITY DEFINER function in public and private pins an empty
-- search_path.
select is_empty(
  $$
    select n.nspname || '.' || p.proname
    from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid = p.pronamespace
    where n.nspname in ('public', 'private')
      and p.prosecdef
      and not coalesce(p.proconfig @> array['search_path=""'], false)
  $$,
  'every security definer function in public and private sets search_path to empty'
);

-- Research R1: the private schema stays out of reach for visitors...
select ok(
  not has_schema_privilege('anon', 'private', 'usage'),
  'anon has no usage on the private schema'
);

-- ...and visitors call only the public read functions (spec 001, Q2).
select is_empty(
  $$
    select n.nspname || '.' || p.proname
    from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid = p.pronamespace
    where n.nspname in ('public', 'private')
      and has_function_privilege('anon', p.oid, 'execute')
      and p.proname not in (
        'list_public_establishments', 'get_public_establishment',
        -- Spec 003: the PostgREST pre-request runs as the caller's role.
        'guard_request',
        -- Spec 004 (contracts/public-read.md).
        'list_public_taxonomy', 'search_public_places', 'suggest_public_search', 'get_public_place',
        'list_public_services', 'get_public_service', 'list_public_team', 'get_public_staff_member',
        -- Spec 005: the free times (FR-010).
        'get_availability_month', 'get_available_slots', 'get_nearest_slots',
        -- Spec 007: the reviews of a place (FR-022) and the read policy of
        -- the private bucket review-media (security review, finding 1).
        'get_public_place_reviews', 'can_read_review_media'
      )
  $$,
  'anon executes no function in public or private but the public reads and the request guard'
);

-- Signed-in people reach in private only the helpers the policies call.
select is_empty(
  $$
    select p.proname
    from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'private'
      and has_function_privilege('authenticated', p.oid, 'execute')
      and p.proname not in (
        'has_role', 'establishment_ids_for', 'has_support_access',
        'is_platform_admin', 'is_platform_support', 'current_user_confirmed_email',
        -- Spec 004.
        'my_staff_member_ids', 'can_read_catalog_media', 'can_upload_catalog_media',
        'can_delete_catalog_media',
        -- Spec 005.
        'my_appointment_ids_as_staff', 'my_client_ids_as_staff', 'can_listen_topic',
        -- Spec 007: the policy of the bucket review-media.
        'can_upload_review_media'
      )
  $$,
  'authenticated executes in private only the policy helpers'
);

-- Spec 003: the account functions of the app run only for signed-in people.
select ok(
  has_function_privilege('authenticated', 'public.accept_legal_terms()', 'execute')
    and has_function_privilege('authenticated', 'public.request_data_copy()', 'execute')
    and has_function_privilege('authenticated', 'public.get_account_deletion_summary()', 'execute')
    and has_function_privilege('authenticated', 'public.delete_my_account()', 'execute'),
  'the account functions of the app are granted to authenticated'
);

-- Spec 003: the queue of the account clean-up is for the Edge Function only.
select ok(
  has_function_privilege('service_role', 'public.claim_account_cleanups(int)', 'execute')
    and has_function_privilege('service_role', 'public.finish_account_cleanup(uuid, text, text, text)', 'execute')
    and not has_function_privilege('authenticated', 'public.claim_account_cleanups(int)', 'execute')
    and not has_function_privilege('authenticated', 'public.finish_account_cleanup(uuid, text, text, text)', 'execute')
    and not has_function_privilege('anon', 'public.claim_account_cleanups(int)', 'execute')
    and not has_function_privilege('anon', 'public.finish_account_cleanup(uuid, text, text, text)', 'execute'),
  'only the service role claims and finishes account clean-ups'
);

-- Development data (seed.sql) uses only fake contacts: reserved e-mail
-- domains and phone numbers made of zeros, never a real person's.
select is_empty(
  $$
    select u.email from auth.users u
    where u.email !~ '@(example\.(com|org|net)|[a-z0-9.-]+\.test)$'
    union all
    select e.whatsapp_e164 from public.establishments e
    where e.whatsapp_e164 !~ '^\+55[1-9]{2}9?0000'
    union all
    select p.contact_email from public.establishments_private p
    where p.contact_email !~ '@(example\.(com|org|net)|[a-z0-9.-]+\.test)$'
  $$,
  'the development data has only fake e-mails and phone numbers'
);

-- Rule 2 in the catalog: visitors hold no privilege on any table or view of
-- public (they read only through the public read functions), and signed-in
-- people never insert, delete or truncate directly (spec 001, R2).
create function pg_temp.anon_table_privileges()
returns setof name
language sql
as $$
  select c.relname
  from pg_catalog.pg_class c
  join pg_catalog.pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relkind in ('r', 'p', 'v', 'm', 'f')
    and (
      has_table_privilege('anon', c.oid, 'select, insert, update, delete, truncate, references, trigger')
      or has_any_column_privilege('anon', c.oid, 'select, insert, update, references')
    );
$$;
create function pg_temp.authenticated_write_privileges()
returns setof name
language sql
as $$
  select c.relname
  from pg_catalog.pg_class c
  join pg_catalog.pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public'
    and c.relkind in ('r', 'p', 'v', 'm', 'f')
    and (
      has_table_privilege('authenticated', c.oid, 'insert, delete, truncate')
      or has_any_column_privilege('authenticated', c.oid, 'insert')
    );
$$;

select is_empty(
  $$ select * from pg_temp.anon_table_privileges() $$,
  'anon has no privilege on any table or view in public'
);
select is_empty(
  $$ select * from pg_temp.authenticated_write_privileges() $$,
  'authenticated cannot insert, delete or truncate any table in public'
);

-- Rule 2: a new table or function is not reachable until it is granted.
create table public.zz_probe (id bigint generated always as identity primary key);
create function public.zz_probe_fn() returns int language sql as 'select 1';

select ok(
  not has_table_privilege('anon', 'public.zz_probe', 'select'),
  'anon cannot read a table that was not granted'
);
select ok(
  not has_table_privilege('authenticated', 'public.zz_probe', 'insert'),
  'authenticated cannot write a table that was not granted'
);
select ok(
  not has_table_privilege('service_role', 'public.zz_probe', 'select'),
  'service_role also needs an explicit grant'
);
select ok(
  not has_function_privilege('anon', 'public.zz_probe_fn()', 'execute'),
  'anon cannot call a function that was not granted'
);
select ok(
  not has_function_privilege('authenticated', 'public.zz_probe_fn()', 'execute'),
  'authenticated cannot call a function that was not granted'
);

-- The catalog guards above do catch a grant.
grant select on public.zz_probe to anon;
grant insert on public.zz_probe to authenticated;
select isnt_empty(
  $$ select * from pg_temp.anon_table_privileges() as t(relname) where relname = 'zz_probe' $$,
  'the anon guard catches a table granted to anon'
);
select isnt_empty(
  $$ select * from pg_temp.authenticated_write_privileges() as t(relname) where relname = 'zz_probe' $$,
  'the write guard catches an insert granted to authenticated'
);

-- Spec 005, M1: the types of the agenda exist, and the time helpers stay out
-- of reach of the API roles.
select is(
  (select count(*)::int from pg_catalog.pg_type t
   join pg_catalog.pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname in (
     'appointment_status', 'appointment_source', 'agenda_block_kind', 'reminder_lead', 'day_period',
     'cancel_reason', 'waitlist_status', 'close_outcome', 'notification_audience', 'notification_kind',
     'notification_status', 'delivery_channel', 'delivery_status')),
  13,
  'the 13 types of the agenda exist'
);
select ok(
  not has_function_privilege('authenticated', 'private.local_instant(date, time, text)', 'execute')
    and not has_function_privilege('anon', 'private.local_instant(date, time, text)', 'execute')
    and not has_function_privilege('authenticated', 'private.local_day_range(date, text)', 'execute'),
  'the time helpers of the agenda are not reachable by the API roles'
);

-- Spec 005, M4: the queue of the openings stays out of the API.
select ok(
  not has_schema_privilege('authenticated', 'pgmq', 'usage')
    and not has_schema_privilege('anon', 'pgmq', 'usage')
    and not has_table_privilege('authenticated', 'pgmq.q_agenda_openings', 'select'),
  'the queue agenda_openings is out of reach of the API roles'
);

-- Spec 005, M5: visitors and clients both read the free times.
select ok(
  has_function_privilege('anon', 'public.get_available_slots(uuid, jsonb, date)', 'execute')
    and has_function_privilege('authenticated', 'public.get_available_slots(uuid, jsonb, date)', 'execute')
    and has_function_privilege('anon', 'public.get_availability_month(uuid, jsonb, int, int)', 'execute')
    and has_function_privilege('anon', 'public.get_nearest_slots(uuid, jsonb, timestamptz, int)', 'execute'),
  'the three functions of free times are open to visitors and clients'
);

-- Spec 005, M6: the functions of the client are for signed-in people only.
select is(
  (select count(*)::int from unnest(array[
     'public.book_appointment(uuid, jsonb, timestamptz, uuid, text, uuid, bigint)',
     'public.list_my_appointments(text)', 'public.get_my_appointment(uuid)',
     'public.cancel_appointment(uuid, public.cancel_reason, boolean)',
     'public.get_reschedule_month(uuid, int, int)', 'public.get_reschedule_slots(uuid, date)',
     'public.reschedule_appointment(uuid, timestamptz, boolean)', 'public.confirm_attendance(uuid)',
     'public.set_appointment_reminder(uuid, public.reminder_lead)', 'public.get_notification_preferences()',
     'public.save_notification_preferences(public.reminder_lead)', 'public.get_notification_channels()',
     'public.list_my_notifications(int, timestamptz)', 'public.count_my_unread_notifications()',
     'public.mark_notification_read(uuid)', 'public.mark_all_notifications_read()',
     'public.join_waitlist(uuid, jsonb, date[], public.day_period[])', 'public.leave_waitlist(uuid)',
     'public.get_waitlist_offer(uuid)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')),
  19,
  'the 19 functions of the client are granted to authenticated only'
);

-- Spec 005, M7: the functions of the salon are for signed-in people only.
select is(
  (select count(*)::int from unnest(array[
     'public.list_my_establishments()', 'public.get_salon_agenda(uuid, date, int, uuid)',
     'public.get_salon_appointment(uuid)', 'public.block_agenda_time(uuid, uuid, timestamptz, timestamptz, text)',
     'public.release_agenda_block(uuid)', 'public.cancel_appointment_by_establishment(uuid, text)',
     'public.close_appointment(uuid, public.close_outcome)', 'public.update_booking_rules(uuid, jsonb)',
     'public.get_attendance_metrics(uuid, int, int)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')),
  9,
  'the 9 functions of the salon are granted to authenticated only'
);

-- Spec 005, M8: the deliveries of the notices are for the Edge Function only.
select ok(
  has_function_privilege('service_role', 'public.claim_notification_deliveries(int)', 'execute')
    and has_function_privilege('service_role', 'public.finish_notification_delivery(uuid, text, text, text)', 'execute')
    and not has_function_privilege('authenticated', 'public.claim_notification_deliveries(int)', 'execute')
    and not has_function_privilege('authenticated', 'public.finish_notification_delivery(uuid, text, text, text)', 'execute')
    and not has_function_privilege('anon', 'public.claim_notification_deliveries(int)', 'execute')
    and not has_function_privilege('anon', 'public.finish_notification_delivery(uuid, text, text, text)', 'execute'),
  'only the service role claims and finishes the deliveries of the notices'
);

-- Spec 006, M1: the devices that receive push are reached only by functions,
-- like the deliveries: RLS on, no policy and no privilege for the API roles
-- (contracts/policies.md); the functions of the app are for signed-in people,
-- forget_push_device for the service role, the purge for nobody.
select results_eq(
  $$ select c.relname::text collate "C", c.relrowsecurity,
            (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid)
     from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid = c.relnamespace
     where n.nspname = 'public' and c.relname in ('notification_deliveries', 'push_devices')
     order by c.relname $$,
  $$ values ('notification_deliveries' collate "C", true, 0), ('push_devices', true, 0) $$,
  'push_devices has RLS and no policy, the same exception as notification_deliveries'
);
select ok(
  not has_table_privilege('anon', 'public.push_devices', 'select, insert, update, delete, truncate, references, trigger')
    and not has_any_column_privilege('anon', 'public.push_devices', 'select, insert, update, references')
    and not has_table_privilege('authenticated', 'public.push_devices', 'select, insert, update, delete, truncate, references, trigger')
    and not has_any_column_privilege('authenticated', 'public.push_devices', 'select, insert, update, references'),
  'no API role reads or writes push_devices directly'
);
select ok(
  has_function_privilege('authenticated', 'public.register_push_device(text, text, text)', 'execute')
    and has_function_privilege('authenticated', 'public.unregister_push_device(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.register_push_device(text, text, text)', 'execute')
    and not has_function_privilege('anon', 'public.unregister_push_device(uuid)', 'execute')
    and not has_function_privilege('service_role', 'public.register_push_device(text, text, text)', 'execute')
    and has_function_privilege('service_role', 'public.forget_push_device(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'public.forget_push_device(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.forget_push_device(uuid)', 'execute'),
  'the device functions: the app for signed-in people, forget_push_device for the service role'
);
select ok(
  not has_function_privilege('anon', 'private.purge_stale_push_devices(timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.purge_stale_push_devices(timestamptz)', 'execute')
    and not has_function_privilege('service_role', 'private.purge_stale_push_devices(timestamptz)', 'execute'),
  'the purge of stale devices is out of reach of the API'
);
select is_empty(
  $$ select p.proname from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
     where n.nspname in ('public', 'private')
       and p.proname in ('register_push_device', 'unregister_push_device', 'forget_push_device', 'purge_stale_push_devices')
       and not (p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false)) $$,
  'the device functions are security definer with an empty search_path'
);

-- Spec 006, M2: the preference functions are for signed-in people only
-- (security review, finding 5).
select ok(
  has_function_privilege('authenticated', 'public.get_notification_preferences()', 'execute')
    and has_function_privilege('authenticated', 'public.set_notification_preference(text, boolean)', 'execute')
    and not has_function_privilege('anon', 'public.get_notification_preferences()', 'execute')
    and not has_function_privilege('anon', 'public.set_notification_preference(text, boolean)', 'execute')
    and not has_function_privilege('service_role', 'public.get_notification_preferences()', 'execute')
    and not has_function_privilege('service_role', 'public.set_notification_preference(text, boolean)', 'execute')
    and not has_function_privilege('authenticated', 'private.notification_preferences_of(uuid)', 'execute')
    and not has_function_privilege('anon', 'private.notification_preferences_of(uuid)', 'execute'),
  'the preference functions are granted to authenticated only, the helper to nobody'
);

-- Spec 006, M3: the claim with a clock is internal; the service role reaches
-- it only through public.claim_notification_deliveries.
select ok(
  not has_function_privilege('anon', 'private.claim_notification_deliveries_at(int, timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.claim_notification_deliveries_at(int, timestamptz)', 'execute')
    and not has_function_privilege('service_role', 'private.claim_notification_deliveries_at(int, timestamptz)', 'execute')
    and has_function_privilege('service_role', 'public.claim_notification_deliveries(int)', 'execute'),
  'no API role executes private.claim_notification_deliveries_at; the service role uses the public claim'
);

-- Spec 007, M1: the four types of the reviews and the two new kinds of
-- notice, in the order of data-model.md.
select is(
  (select array_agg(t.typname::text order by t.typname) from pg_catalog.pg_type t
   join pg_catalog.pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname in ('review_status', 'review_highlight', 'review_report_reason', 'review_report_status')),
  array['review_highlight', 'review_report_reason', 'review_report_status', 'review_status'],
  'the 4 types of the reviews exist'
);
select is(enum_range(null::public.review_status)::text[], array['published', 'replaced', 'cancelled_no_show', 'taken_down'],
  'review_status in the order of the data model');
select is(enum_range(null::public.review_highlight)::text[], array['service', 'punctuality', 'result', 'ambience', 'fair_price'],
  'review_highlight in the order of CLI-44');
select is(enum_range(null::public.review_report_reason)::text[],
  array['offensive', 'personal_data', 'advertising', 'inappropriate_photo', 'wrong_place', 'other', 'no_show_after_review'],
  'review_report_reason in the order of the data model');
select is(enum_range(null::public.review_report_status)::text[], array['open', 'upheld', 'dismissed'],
  'review_report_status in the order of the data model');
select ok(
  'review_invitation' = any (enum_range(null::public.notification_kind)::text[])
    and 'review_replied' = any (enum_range(null::public.notification_kind)::text[]),
  'the kinds review_invitation and review_replied exist'
);

-- Spec 007, M2: favorites is reached only by functions, like push_devices:
-- RLS on, no policy and no privilege for the API roles; the two functions
-- of the app are for signed-in people, and every function new or recreated
-- is security definer with an empty search_path.
select results_eq(
  $$ select c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid)
     from pg_catalog.pg_class c where c.oid = 'public.favorites'::regclass $$,
  $$ values (true, 0) $$,
  'favorites has RLS and no policy'
);
select ok(
  not has_table_privilege('anon', 'public.favorites', 'select, insert, update, delete, truncate, references, trigger')
    and not has_any_column_privilege('anon', 'public.favorites', 'select, insert, update, references')
    and not has_table_privilege('authenticated', 'public.favorites', 'select, insert, update, delete, truncate, references, trigger')
    and not has_any_column_privilege('authenticated', 'public.favorites', 'select, insert, update, references'),
  'no API role reads or writes favorites directly'
);
select ok(
  has_function_privilege('authenticated', 'public.set_favorite(uuid, boolean)', 'execute')
    and has_function_privilege('authenticated', 'public.list_my_favorites(double precision, double precision, int, int)', 'execute')
    and not has_function_privilege('anon', 'public.set_favorite(uuid, boolean)', 'execute')
    and not has_function_privilege('anon', 'public.list_my_favorites(double precision, double precision, int, int)', 'execute')
    and not has_function_privilege('service_role', 'public.set_favorite(uuid, boolean)', 'execute')
    and not has_function_privilege('service_role', 'public.list_my_favorites(double precision, double precision, int, int)', 'execute')
    and not has_function_privilege('anon', 'private.place_summary(uuid, extensions.geography, boolean, uuid[], bigint, jsonb)', 'execute')
    and not has_function_privilege('authenticated', 'private.place_summary(uuid, extensions.geography, boolean, uuid[], bigint, jsonb)', 'execute'),
  'the favorite functions are granted to authenticated only, the summary to nobody'
);
select is_empty(
  $$ select p.proname from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
     where n.nspname in ('public', 'private')
       and p.proname in ('set_favorite', 'list_my_favorites', 'place_summary')
       and not (p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false)) $$,
  'the favorite functions are security definer with an empty search_path'
);

-- Spec 007, M3: the four tables of the reviews and the queue of files are
-- reached only by functions (RLS on, no policy, no privilege for the API
-- roles); the three functions of the client are for signed-in people, the
-- policy helper of the bucket is the only private function they run, and
-- every function new here is security definer with an empty search_path.
select results_eq(
  $$ select c.oid::regclass::text collate "C", c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid)
     from pg_catalog.pg_class c
     where c.oid in ('public.reviews'::regclass, 'public.review_photos'::regclass, 'public.review_photo_authorizations'::regclass,
                     'public.establishment_ratings'::regclass, 'private.review_media_purges'::regclass)
     order by 1 $$,
  $$ values ('establishment_ratings' collate "C", true, 0), ('private.review_media_purges', true, 0),
            ('review_photo_authorizations', true, 0), ('review_photos', true, 0), ('reviews', true, 0) $$,
  'the tables of the reviews and the queue have RLS and no policy'
);
select is_empty(
  $$ select t || ' ' || r from unnest(array['public.reviews', 'public.review_photos', 'public.review_photo_authorizations',
                                         'public.establishment_ratings']) as t
     cross join unnest(array['anon', 'authenticated']) as r
     where has_table_privilege(r, t, 'select, insert, update, delete, truncate, references, trigger')
        or has_any_column_privilege(r, t, 'select, insert, update, references') $$,
  'no API role reads or writes the tables of the reviews directly'
);
select ok(
  has_function_privilege('authenticated', 'public.get_review_context(uuid)', 'execute')
    and has_function_privilege('authenticated', 'public.submit_review(uuid, int, text[], text, jsonb, boolean, uuid)', 'execute')
    and has_function_privilege('authenticated', 'public.delete_my_review(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.get_review_context(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.submit_review(uuid, int, text[], text, jsonb, boolean, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.delete_my_review(uuid)', 'execute')
    and not has_function_privilege('service_role', 'public.submit_review(uuid, int, text[], text, jsonb, boolean, uuid)', 'execute')
    and has_function_privilege('authenticated', 'private.can_upload_review_media(text, jsonb)', 'execute')
    and not has_function_privilege('anon', 'private.can_upload_review_media(text, jsonb)', 'execute')
    and not has_function_privilege('authenticated', 'private.submit_review_at(uuid, int, text[], text, jsonb, boolean, uuid, timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.review_json(public.reviews, text)', 'execute'),
  'the review functions are granted to authenticated only; of private, only the policy helper'
);
select results_eq(
  $$ select p.policyname::text collate "C", p.cmd::text collate "C", p.roles::text collate "C" from pg_catalog.pg_policies p
     where p.schemaname = 'storage' and p.tablename = 'objects' and p.policyname like 'review\_%' order by 1 $$,
  $$ values ('review_media_insert' collate "C", 'INSERT' collate "C", '{authenticated}' collate "C"),
            ('review_media_select', 'SELECT', '{anon,authenticated}') $$,
  'review-media has an insert policy for the client and a select policy; no update, no delete (security review, finding 1)'
);
select results_eq(
  $$ select id::text collate "C", public, file_size_limit::bigint, allowed_mime_types from storage.buckets where id like 'review%' order by 1 $$,
  $$ values ('review-media'::text collate "C", false, 5242880::bigint, array['image/jpeg']) $$,
  'review-media is private, JPEG up to 5 MB, and there is no other bucket of the reviews'
);

-- Spec 007, M5: the reviews of a place are open to visitors and clients;
-- the search has one signature, with p_min_rating, open to both; the public
-- rating is internal.
select ok(
  has_function_privilege('anon', 'public.get_public_place_reviews(uuid, text, text, int)', 'execute')
    and has_function_privilege('authenticated', 'public.get_public_place_reviews(uuid, text, text, int)', 'execute')
    and not has_function_privilege('service_role', 'public.get_public_place_reviews(uuid, text, text, int)', 'execute')
    and has_function_privilege('anon', 'public.search_public_places(text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text, double precision, double precision, int, uuid[], int, int, numeric)', 'execute')
    and has_function_privilege('authenticated', 'public.search_public_places(text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text, double precision, double precision, int, uuid[], int, int, numeric)', 'execute')
    and not has_function_privilege('anon', 'private.public_rating(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.public_rating(uuid)', 'execute')
    and not has_function_privilege('anon', 'private.search_places_without_agenda(text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text, double precision, double precision, int, uuid[], int, int, numeric)', 'execute'),
  'the reviews of a place and the search are open to visitors and clients; the rating helper to nobody'
);
select is(
  (select count(*)::int from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public' and p.proname = 'search_public_places'),
  1, 'the search has a single signature'
);

-- Spec 007, M6: the reply and the requests are reached only by functions;
-- the functions of the salon and of the admin are for signed-in people (the
-- role is checked inside), and security definer with an empty search_path.
select results_eq(
  $$ select c.relname::text collate "C", c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid)
     from pg_catalog.pg_class c where c.oid in ('public.review_replies'::regclass, 'public.review_reports'::regclass) order by 1 $$,
  $$ values ('review_replies' collate "C", true, 0), ('review_reports', true, 0) $$,
  'review_replies and review_reports have RLS and no policy'
);
select is(
  (select count(*)::int from unnest(array[
     'public.list_salon_reviews(uuid, text, text, int)', 'public.save_review_reply(uuid, text)',
     'public.delete_review_reply(uuid)', 'public.request_review_analysis(uuid, public.review_report_reason, text)',
     'public.admin_list_review_reports(public.review_report_status)', 'public.admin_take_down_review(uuid, text)',
     'public.admin_restore_review(uuid)', 'public.admin_take_down_review_photo(uuid, text)',
     'public.admin_restore_review_photo(uuid)', 'public.admin_dismiss_review_report(uuid, text)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  10,
  'the 10 functions of the salon and of the admin are for authenticated only, security definer with an empty search_path'
);

-- Spec 007, M7: the functions of the notices recreated keep their grants
-- (the preferences for signed-in people, the claim for the service role)
-- and the new helpers are out of reach of the API.
select ok(
  has_function_privilege('authenticated', 'public.set_notification_preference(text, boolean)', 'execute')
    and not has_function_privilege('anon', 'public.set_notification_preference(text, boolean)', 'execute')
    and not has_function_privilege('service_role', 'public.set_notification_preference(text, boolean)', 'execute')
    and has_function_privilege('service_role', 'public.claim_notification_deliveries(int)', 'execute')
    and not has_function_privilege('authenticated', 'public.claim_notification_deliveries(int)', 'execute')
    and not has_function_privilege('authenticated', 'private.schedule_review_invitation(uuid, timestamptz)', 'execute')
    and not has_function_privilege('service_role', 'private.schedule_review_invitation(uuid, timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.in_app_only_kinds()', 'execute')
    and not has_function_privilege('authenticated', 'private.review_invitation_valid(uuid, timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.deliver_notification(uuid, timestamptz)', 'execute'),
  'the notice functions keep their grants; the review helpers are reached by nobody'
);

-- Spec 007, M8: the store prompt of an account is reached only by its
-- function; the queue of files is for the Edge Function only; the job and
-- the deletion helpers are out of reach of the API.
select results_eq(
  $$ select c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid),
            has_table_privilege('authenticated', c.oid, 'select, insert, update, delete'),
            has_table_privilege('anon', c.oid, 'select, insert, update, delete')
     from pg_catalog.pg_class c where c.oid = 'public.store_review_prompts'::regclass $$,
  $$ values (true, 0, false, false) $$,
  'store_review_prompts has RLS, no policy and no privilege for the API roles'
);
select ok(
  has_function_privilege('authenticated', 'public.claim_store_review_prompt(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.claim_store_review_prompt(uuid)', 'execute')
    and has_function_privilege('service_role', 'public.claim_review_media_purges(int)', 'execute')
    and has_function_privilege('service_role', 'public.finish_review_media_purge(uuid, boolean, text)', 'execute')
    and not has_function_privilege('authenticated', 'public.claim_review_media_purges(int)', 'execute')
    and not has_function_privilege('authenticated', 'public.finish_review_media_purge(uuid, boolean, text)', 'execute')
    and not has_function_privilege('anon', 'public.claim_review_media_purges(int)', 'execute')
    and not has_function_privilege('service_role', 'private.purge_review_media_orphans(timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.export_review_data(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.erase_reviews_of_profile()', 'execute'),
  'the store prompt for signed-in people, the queue of files for the service role, the helpers for nobody'
);

-- Spec 009, M1: the reads of the salon screens are for signed-in people
-- only, security definer with an empty search_path; their helpers are
-- reached by nobody; no table is born.
select is(
  (select count(*)::int from unnest(array[
     'public.get_salon_services(uuid, uuid)', 'public.get_salon_team(uuid, uuid)',
     'public.get_salon_schedule(uuid, uuid)', 'public.get_salon_identity(uuid)',
     'public.suggest_accent_color(text)', 'public.get_booking_rules(uuid)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  6,
  'the 6 reads of the salon are for authenticated only, security definer with an empty search_path'
);
select ok(
  not has_function_privilege('authenticated', 'private.salon_viewer(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.plan_usage(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.booking_rules_catalog()', 'execute')
    and not has_function_privilege('authenticated', 'private.salon_staff_json(public.staff_members, text, boolean)', 'execute'),
  'the helpers of the salon reads are reached by nobody'
);

-- Spec 009, M2: the team actions are for signed-in people only;
-- data_erased_at is written by no API role.
select is(
  (select count(*)::int from unnest(array[
     'public.set_service_staff(uuid, uuid[])', 'public.reorder_staff_members(uuid, uuid[])',
     'public.add_me_as_staff_member(uuid, jsonb)', 'public.erase_staff_member_data(uuid)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  4,
  'the 4 team actions are for authenticated only, security definer with an empty search_path'
);
select ok(
  not has_column_privilege('authenticated', 'public.staff_members', 'data_erased_at', 'update')
    and not has_column_privilege('anon', 'public.staff_members', 'data_erased_at', 'update')
    and not has_column_privilege('authenticated', 'public.staff_members', 'data_erased_at', 'insert')
    and not has_function_privilege('authenticated', 'private.require_salon_owner(uuid)', 'execute'),
  'data_erased_at is written by no API role; the owner check is reached by nobody'
);

-- Spec 009, M3: the preview is for signed-in people only; its helpers and
-- the clock version are reached by nobody.
select ok(
  has_function_privilege('authenticated', 'public.preview_salon_change(uuid, jsonb)', 'execute')
    and not has_function_privilege('anon', 'public.preview_salon_change(uuid, jsonb)', 'execute')
    and not has_function_privilege('service_role', 'public.preview_salon_change(uuid, jsonb)', 'execute')
    and not has_function_privilege('authenticated', 'private.preview_salon_change_at(uuid, jsonb, timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.affected_appointments(uuid, uuid[], boolean)', 'execute')
    and not has_function_privilege('authenticated', 'private.trim_schedules_to_hours(uuid, jsonb)', 'execute')
    and not has_function_privilege('authenticated', 'private.appointment_flags(public.appointment_items, timestamptz)', 'execute'),
  'the preview for authenticated only; its helpers and the marks for nobody'
);

-- Spec 009, M4: the new hours with the cut are for signed-in people only.
select ok(
  has_function_privilege('authenticated', 'public.update_business_hours(uuid, jsonb, boolean)', 'execute')
    and not has_function_privilege('anon', 'public.update_business_hours(uuid, jsonb, boolean)', 'execute')
    and not has_function_privilege('service_role', 'public.update_business_hours(uuid, jsonb, boolean)', 'execute')
    and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p
         where p.oid = 'public.update_business_hours(uuid, jsonb, boolean)'::regprocedure),
  'update_business_hours for authenticated only, security definer with an empty search_path'
);

-- Spec 009, M5: the mark of the salon edits is reached only by functions;
-- the import of the admin goes through the new function only.
select results_eq(
  $$ select c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid),
            has_table_privilege('authenticated', c.oid, 'select, insert, update, delete'),
            has_table_privilege('anon', c.oid, 'select, insert, update, delete'),
            has_table_privilege('service_role', c.oid, 'select, insert, update, delete')
     from pg_catalog.pg_class c where c.oid = 'private.salon_catalog_edits'::regclass $$,
  $$ values (true, 0, false, false, false) $$,
  'salon_catalog_edits has RLS, no policy and no privilege for the API roles'
);
select ok(
  has_function_privilege('authenticated', 'public.admin_import_salon_catalog(jsonb, boolean, boolean)', 'execute')
    and not has_function_privilege('anon', 'public.admin_import_salon_catalog(jsonb, boolean, boolean)', 'execute')
    and not has_function_privilege('authenticated', 'public.admin_import_catalog(jsonb, boolean)', 'execute')
    and has_function_privilege('authenticated', 'public.admin_get_import_state(text)', 'execute')
    and not has_function_privilege('anon', 'public.admin_get_import_state(text)', 'execute')
    and not has_function_privilege('authenticated', 'private.mark_salon_edit()', 'execute')
    and not has_function_privilege('authenticated', 'private.catalog_imports_check_salon_edits()', 'execute')
    and not has_function_privilege('authenticated', 'private.release_future_agenda(uuid, uuid, text)', 'execute'),
  'the import through the new function only; the mark and the lock for nobody'
);

-- Spec 009, M6: the summary of the deletion keeps its grant; the copy of
-- the professional profiles is reached by nobody.
select ok(
  has_function_privilege('authenticated', 'public.get_account_deletion_summary()', 'execute')
    and not has_function_privilege('anon', 'public.get_account_deletion_summary()', 'execute')
    and not has_function_privilege('authenticated', 'private.export_staff_data(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.account_data_export(uuid)', 'execute'),
  'the deletion summary for authenticated; the copy of the staff profiles for nobody'
);

-- Spec 009, M7 (P1-B): appointment_flag_reviews is reached only by its two
-- functions (RLS on with no policy, like favorites of spec 007).
select results_eq(
  $$ select c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid),
            has_table_privilege('authenticated', c.oid, 'select, insert, update, delete'),
            has_table_privilege('anon', c.oid, 'select, insert, update, delete'),
            has_table_privilege('service_role', c.oid, 'select, insert, update, delete')
     from pg_catalog.pg_class c where c.oid = 'public.appointment_flag_reviews'::regclass $$,
  $$ values (true, 0, false, false, false) $$,
  'appointment_flag_reviews has RLS, no policy and no privilege for the API roles'
);
select is(
  (select count(*)::int from unnest(array['public.list_flagged_appointments(uuid)', 'public.keep_flagged_appointment(uuid)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  2,
  'the 2 functions of the list to decide are for authenticated only, security definer with an empty search_path'
);

-- Spec 008, M1: the new values of the source and of the notices, and the
-- status of a merge request.
select ok(
  'establishment' = any(enum_range(null::public.appointment_source)::text[])
    and array['appointment_booked_by_establishment', 'appointment_rescheduled_by_establishment', 'client_merge_request']
      <@ enum_range(null::public.notification_kind)::text[]
    and enum_range(null::public.client_merge_status)::text[] = array['pending', 'accepted', 'declined', 'cancelled'],
  'the types of spec 008 exist'
);

-- Spec 008, M2: the internal note, the booker and the fit-in mark are out of
-- the select of the API roles (GRANT by columns); the other columns stay for
-- the policies of spec 005. The helpers of the record are internal.
select ok(
  not has_column_privilege('authenticated', 'public.appointments', 'staff_note', 'select')
    and not has_column_privilege('authenticated', 'public.appointments', 'booked_by', 'select')
    and not has_column_privilege('authenticated', 'public.appointments', 'fit_in', 'select')
    and not has_table_privilege('authenticated', 'public.appointments', 'select')
    and has_column_privilege('authenticated', 'public.appointments', 'client_profile_id', 'select')
    and has_column_privilege('authenticated', 'public.appointments', 'note', 'select')
    and not has_column_privilege('anon', 'public.appointments', 'id', 'select'),
  'staff_note, booked_by and fit_in out of the select of the API; the rest as in spec 005'
);
select is(
  (select count(*)::int from unnest(array[
     'private.is_valid_client_phone(text)', 'private.clients_guard_change()', 'private.audit_clients()',
     'private.appointments_match_client()'
   ]) as f
   where not has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')),
  4,
  'the helpers of the record without an account are reached by no API role'
);

-- Spec 008, M3: the one point of contact of a record is internal; the
-- functions recreated keep their empty search_path.
select ok(
  not has_function_privilege('authenticated', 'private.client_contact(uuid)', 'execute')
    and not has_function_privilege('anon', 'private.client_contact(uuid)', 'execute')
    and not has_function_privilege('service_role', 'private.client_contact(uuid)', 'execute')
    and (select bool_and(p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false))
         from pg_catalog.pg_proc p
         where p.oid in ('private.client_contact(uuid)'::regprocedure, 'private.salon_agenda_at(uuid, date, integer, uuid, timestamptz)'::regprocedure,
                         'private.salon_appointment_at(uuid, timestamptz)'::regprocedure, 'private.appointment_json(uuid, timestamptz)'::regprocedure)),
  'client_contact for nobody; the reads recreated by spec 008 keep security definer and an empty search_path'
);

-- Spec 008, M4: client_notes and client_merge_requests are reached only by
-- functions (RLS on with no policy and no privilege); the functions of the
-- record are for signed-in people only, their helpers for nobody.
select results_eq(
  $$ select c.relname::text collate "C", c.relrowsecurity, (select count(*)::int from pg_catalog.pg_policy p where p.polrelid = c.oid),
            has_table_privilege('authenticated', c.oid, 'select, insert, update, delete'),
            has_table_privilege('anon', c.oid, 'select, insert, update, delete'),
            has_table_privilege('service_role', c.oid, 'select, insert, update, delete')
     from pg_catalog.pg_class c where c.oid in ('public.client_notes'::regclass, 'public.client_merge_requests'::regclass)
     order by 1 $$,
  $$ values ('client_merge_requests' collate "C", true, 0, false, false, false), ('client_notes', true, 0, false, false, false) $$,
  'client_notes and client_merge_requests have RLS, no policy and no privilege for the API roles'
);
select is(
  (select count(*)::int from unnest(array['public.list_salon_clients(uuid, text, jsonb, integer)', 'public.get_salon_client(uuid, timestamptz)',
     'public.create_salon_client(uuid, text, text)', 'public.update_salon_client(uuid, text, text)',
     'public.save_client_note(uuid, text, timestamptz)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  5,
  'the 5 functions of the record are for authenticated only, security definer with an empty search_path'
);
select is(
  (select count(*)::int from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'private' and p.proname in ('client_record_access', 'client_json', 'client_note_json', 'client_by_phone',
     'client_merge_pair', 'merge_request_state', 'merge_next_request_at', 'client_merge_json', 'salon_client_at', 'valid_client_name',
     'valid_client_phone', 'client_record_limits', 'audit_client_notes')
     and (has_function_privilege('authenticated', p.oid, 'execute') or has_function_privilege('anon', p.oid, 'execute')
          or has_function_privilege('service_role', p.oid, 'execute'))),
  0,
  'the helpers of the record are reached by no API role'
);

-- Spec 008, M5: booking and fit-in by the salon are for signed-in people
-- only; the core and its helpers for nobody.
select is(
  (select count(*)::int from unnest(array['public.book_appointment_by_establishment(uuid, uuid, jsonb, timestamptz, uuid, text)',
     'public.fit_in_appointment(uuid, uuid, jsonb, date, time, boolean, uuid, text)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  2,
  'booking and fit-in by the salon are for authenticated only, security definer with an empty search_path'
);
select is(
  (select count(*)::int from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'private' and p.proname in ('lock_client_record', 'client_overlap_in_salon', 'salon_local_start', 'outside_hours',
     'salon_cancel_notice_hours', 'lines_conflicts', 'salon_book_at')
     and (has_function_privilege('authenticated', p.oid, 'execute') or has_function_privilege('anon', p.oid, 'execute')
          or has_function_privilege('service_role', p.oid, 'execute'))),
  0,
  'the core of the booking of the salon and its helpers are reached by no API role'
);

-- Spec 008, M6: the rescheduling by the salon is for signed-in people only;
-- its core and helpers for nobody.
select is(
  (select count(*)::int from unnest(array['public.get_salon_reschedule_month(uuid, integer, integer, jsonb)',
     'public.get_salon_reschedule_slots(uuid, date, jsonb)',
     'public.reschedule_appointment_by_establishment(uuid, jsonb, timestamptz, date, time, boolean)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  3,
  'the 3 functions of the rescheduling by the salon are for authenticated only, security definer with an empty search_path'
);
select is(
  (select count(*)::int from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'private' and p.proname in ('salon_reschedule_role', 'moved_lines', 'assert_salon_reschedulable', 'lines_staff_json',
     'salon_reschedule_month_at', 'salon_reschedule_slots_at', 'salon_reschedule_at')
     and (has_function_privilege('authenticated', p.oid, 'execute') or has_function_privilege('anon', p.oid, 'execute')
          or has_function_privilege('service_role', p.oid, 'execute'))),
  0,
  'the core of the rescheduling by the salon and its helpers are reached by no API role'
);

-- Spec 008, M7: the functions of the notices recreated keep their empty
-- search_path and stay out of the API.
select is(
  (select count(*)::int from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'private' and p.proname in ('notification_text', 'push_kinds', 'push_data', 'notify_appointment_created',
     'notify_appointment_change', 'salon_reschedule_at')
     and coalesce(p.proconfig @> array['search_path=""'], false)
     and not has_function_privilege('authenticated', p.oid, 'execute') and not has_function_privilege('anon', p.oid, 'execute')),
  6,
  'the notices recreated by spec 008 keep an empty search_path and no grant to the API'
);

-- Spec 008, M8: the merge requests are for signed-in people only; their
-- cores and helpers for nobody.
select is(
  (select count(*)::int from unnest(array['public.request_client_merge(uuid, uuid)', 'public.get_merge_request(uuid)',
     'public.answer_merge_request(uuid, boolean)']) as f
   where has_function_privilege('authenticated', f, 'execute')
     and not has_function_privilege('anon', f, 'execute')
     and not has_function_privilege('service_role', f, 'execute')
     and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p where p.oid = f::regprocedure)),
  3,
  'the 3 functions of the merge are for authenticated only, security definer with an empty search_path'
);
select is(
  (select count(*)::int from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'private' and p.proname in ('lock_client_pair', 'merge_counts', 'request_client_merge_at', 'merge_request_json',
     'merge_request_at', 'answer_merge_request_at')
     and (has_function_privilege('authenticated', p.oid, 'execute') or has_function_privilege('anon', p.oid, 'execute')
          or has_function_privilege('service_role', p.oid, 'execute'))),
  0,
  'the cores of the merge and their helpers are reached by no API role'
);

-- Spec 008, M9: erasing a record is for signed-in people only; the effects
-- on the deletion of an account and the copy of the records for nobody.
select ok(
  has_function_privilege('authenticated', 'public.erase_salon_client(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.erase_salon_client(uuid)', 'execute')
    and not has_function_privilege('service_role', 'public.erase_salon_client(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.erase_salon_client_at(uuid, timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.erase_client_records_of_profile()', 'execute')
    and not has_function_privilege('authenticated', 'private.export_salon_records(uuid)', 'execute')
    and (select p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false) from pg_catalog.pg_proc p
         where p.oid = 'public.erase_salon_client(uuid)'::regprocedure),
  'erase_salon_client for authenticated only; its core, the deletion effects and the copy of the records for nobody'
);

-- Spec 010, M1: the new values of the notices, the channel of the browser
-- and the third kind of legal document.
select ok(
  enum_range(null::public.notification_kind)::text[] @> array['invitation_sent', 'establishment_submitted',
    'establishment_approved', 'establishment_returned', 'trial_ending', 'trial_ended', 'second_factor_reset'],
  'the seven notices of spec 010 exist'
);
select ok(
  enum_range(null::public.notification_audience)::text[] @> array['client', 'establishment', 'invitee', 'platform'],
  'a notice goes to a client, a salon, an invitee or Horélia'
);
select ok(
  enum_range(null::public.delivery_channel)::text[] @> array['email', 'whatsapp', 'push', 'web_push'],
  'the browser of the panel is a channel'
);
select lives_ok(
  $$ insert into private.legal_document_versions (kind, version, published_at, change_summary)
     values ('establishment_terms', 'zz-test', now(), 'O que mudou') $$,
  'the terms of the establishment are a legal document with a summary of what changed'
);

select * from finish();
rollback;

-- The first steps and the review (spec 010, M4; US-101, FR-003, FR-008 to
-- FR-013; research R6): the state by role, the ten keys in four groups (the
-- point on the map is Horélia's, choice P1-A, and shows as has_location),
-- the recommended items and the skip of this owner only, sending incomplete
-- with the keys, sending twice, the return with the reason, the approval,
-- the e-mails in the queue with no data of a client, and the end of the
-- exception of the import (admin_set_listed only for moderation).
begin;

select plan(29);

select tests.create_user('marta@passos.test', 'Marta Souza', '18400000-0000-4000-8000-000000000001');
select tests.create_user('socia@passos.test', 'Sócia Souza', '18400000-0000-4000-8000-000000000002');
select tests.create_user('julia@passos.test', 'Júlia Lima', '18400000-0000-4000-8000-000000000003');
select tests.create_user('carla@passos.test', 'Carla Dias', '18400000-0000-4000-8000-000000000004');
select tests.create_user('fora@passos.test', 'De Fora', '18400000-0000-4000-8000-000000000005');
select tests.create_user('adm@passos.test', 'Admin', '18400000-0000-4000-8000-0000000000a1');
select tests.add_platform_role('18400000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_establishment('18400000-0000-4000-8000-000000000001', 'Studio Bela Flor', 'salon', '184e0000-0000-4000-8000-000000000001');
select tests.add_member('184e0000-0000-4000-8000-000000000001', '18400000-0000-4000-8000-000000000002', 'owner');
select tests.add_member('184e0000-0000-4000-8000-000000000001', '18400000-0000-4000-8000-000000000004', 'professional');
select tests.set_plan('184e0000-0000-4000-8000-000000000001', 'jardim');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18400000-0000-4000-8000-000000000001'),
  ('socia', '18400000-0000-4000-8000-000000000002'),
  ('julia', '18400000-0000-4000-8000-000000000003'),
  ('carla', '18400000-0000-4000-8000-000000000004'),
  ('fora', '18400000-0000-4000-8000-000000000005'),
  ('admin', '18400000-0000-4000-8000-0000000000a1'),
  ('salon', '184e0000-0000-4000-8000-000000000001');

-- ---------------------------------------------------------------------------
-- The state by role (FR-008, FR-013)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select is(
  (select jsonb_object_agg(g, (select jsonb_agg(i ->> 'key') from jsonb_array_elements(x) i))
   from jsonb_each(public.get_onboarding_state(pg_temp.v('salon')) -> 'required') as r (g, x)),
  '{"registration": ["name", "document", "address", "whatsapp", "contact_email", "timezone"],
    "catalog": ["service"], "hours": ["business_hours"], "identity": ["cover", "accent_color"]}'::jsonb,
  'the ten keys of the review, in four groups and in order (no point on the map, P1-A)'
);
select results_eq(
  $$ select x ->> 'status', (x ->> 'required_done')::int, (x ->> 'required_total')::int,
       (select bool_and(not (i ->> 'done')::boolean) from jsonb_array_elements(x -> 'required' -> 'identity') i),
       x ->> 'return_reason', x -> 'submitted_at', (x ->> 'listed')::boolean
     from (select public.get_onboarding_state(pg_temp.v('salon')) as x) s $$,
  $$ values ('draft', 2, 10, true, null::text, 'null'::jsonb, true) $$,
  'a new draft: two of ten ready (name and time zone), nothing sent'
);
select is(
  (public.get_onboarding_state(pg_temp.v('salon')) ->> 'has_location')::boolean, false,
  'the point on the map shows only as information: Horélia checks it'
);
select tests.act_as(pg_temp.v('carla'));
select is(
  public.get_onboarding_state(pg_temp.v('salon')),
  '{"status": "draft"}'::jsonb,
  'the professional sees only that the salon is not live yet'
);
select tests.act_as(pg_temp.v('fora'));
select throws_ok(
  format('select public.get_onboarding_state(%L)', pg_temp.v('salon')),
  'P0002', 'not_found', 'another salon is not found'
);

-- What is filled in the database shows as ready (FR-009).
select tests.act_as_postgres();
select tests.complete_establishment(pg_temp.v('salon'));
select tests.act_as(pg_temp.v('marta'));
select is(
  (public.get_onboarding_state(pg_temp.v('salon')) ->> 'required_done')::int,
  6, 'the data of the salon filled: six of ten ready'
);
select is(
  (public.get_onboarding_state(pg_temp.v('salon')) ->> 'has_location')::boolean, true,
  'and the point, when it is there, says so'
);

-- ---------------------------------------------------------------------------
-- The recommended items and the skip of this owner only (FR-010)
-- ---------------------------------------------------------------------------

select is(
  (select jsonb_agg(i - 'skipped') from jsonb_array_elements(public.get_onboarding_state(pg_temp.v('salon')) -> 'recommended') i),
  '[{"item": "invite_team", "done": true}, {"item": "web_notifications", "done": false},
    {"item": "install", "done": false}, {"item": "agenda_rules", "done": false}]'::jsonb,
  'the four recommended items; inviting the team is done with someone else on it'
);
select is(
  (select i -> 'skipped' from jsonb_array_elements(public.skip_onboarding_item(pg_temp.v('salon'), 'install', true) -> 'recommended') i
   where i ->> 'item' = 'install'),
  'true'::jsonb, 'Marta skips "install"'
);
select public.skip_onboarding_item(pg_temp.v('salon'), 'install', true);
select tests.act_as(pg_temp.v('socia'));
select is(
  (select i -> 'skipped' from jsonb_array_elements(public.get_onboarding_state(pg_temp.v('salon')) -> 'recommended') i
   where i ->> 'item' = 'install'),
  'false'::jsonb, 'the skip is hers only: the partner still sees it'
);
select tests.act_as(pg_temp.v('marta'));
select is(
  (select i -> 'skipped' from jsonb_array_elements(public.skip_onboarding_item(pg_temp.v('salon'), 'install', false) -> 'recommended') i
   where i ->> 'item' = 'install'),
  'false'::jsonb, 'and she can bring it back'
);
select throws_ok(
  format('select public.skip_onboarding_item(%L, %L, true)', pg_temp.v('salon'), 'service'),
  'P0001', 'invalid_request', 'a required item is never skipped'
);
select tests.act_as(pg_temp.v('carla'));
select throws_ok(
  format('select public.skip_onboarding_item(%L, %L, true)', pg_temp.v('salon'), 'install'),
  '42501', null, 'the professional does not skip'
);

-- ---------------------------------------------------------------------------
-- Sending for review (FR-011)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.submit_establishment_for_review(%L)', pg_temp.v('salon')),
  'P0001', 'establishment_incomplete', 'sending incomplete is refused'
);
select is(
  tests.error_detail(format('select public.submit_establishment_for_review(%L)', pg_temp.v('salon'))),
  'service,business_hours,cover,accent_color', 'with the keys of what is missing'
);
select tests.act_as_postgres();
select tests.complete_catalog(pg_temp.v('salon'));
update public.establishments set accent_color = '#B63B64' where id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('carla'));
select throws_ok(
  format('select public.submit_establishment_for_review(%L)', pg_temp.v('salon')),
  '42501', null, 'only the owner sends'
);
select tests.act_as(pg_temp.v('marta'));
select lives_ok(format('select public.submit_establishment_for_review(%L)', pg_temp.v('salon')), 'the owner sends it complete');
select throws_ok(
  format('select public.submit_establishment_for_review(%L)', pg_temp.v('salon')),
  'P0001', 'invalid_status_transition', 'sending twice is refused'
);
select results_eq(
  $$ select x ->> 'status', x -> 'submitted_at' <> 'null'::jsonb, (x ->> 'required_done')::int
     from (select public.get_onboarding_state(pg_temp.v('salon')) as x) s $$,
  $$ values ('pending_review', true, 10) $$,
  'in review, with the date it was sent'
);
select tests.act_as_postgres();
select results_eq(
  $$ select audience::text, payload from public.notifications
     where establishment_id = pg_temp.v('salon') and kind = 'establishment_submitted' $$,
  $$ values ('platform', jsonb_build_object('establishment_id', pg_temp.v('salon'), 'establishment_name', 'Studio Bela Flor')) $$,
  'Horélia is told, with the salon only'
);
select is(
  (select count(*)::int from public.audit_log where record_id = pg_temp.v('salon') and action = 'establishment.submitted' and actor_capacity = 'owner'),
  1, 'the sending is in the history'
);

-- ---------------------------------------------------------------------------
-- Returned with the reason, sent again, approved (FR-012)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('admin'));
select public.return_establishment_to_draft(pg_temp.v('salon'), ' A capa está escura. Troque por uma foto do salão. ');
select tests.act_as(pg_temp.v('marta'));
select results_eq(
  $$ select x ->> 'status', x ->> 'return_reason' from (select public.get_onboarding_state(pg_temp.v('salon')) as x) s $$,
  $$ values ('draft', 'A capa está escura. Troque por uma foto do salão.') $$,
  'back in draft, the owner reads the reason of Horélia'
);
select tests.act_as_postgres();
select results_eq(
  $$ select audience::text, payload ->> 'return_reason', payload ? 'reason' from public.notifications
     where establishment_id = pg_temp.v('salon') and kind = 'establishment_returned' $$,
  $$ values ('establishment', 'A capa está escura. Troque por uma foto do salão.', false) $$,
  'the salon gets the e-mail with the reason as return_reason, never as reason'
);
select tests.act_as(pg_temp.v('marta'));
select public.submit_establishment_for_review(pg_temp.v('salon'));
select is(
  public.get_onboarding_state(pg_temp.v('salon')) ->> 'return_reason',
  null, 'sent again, the old reason is gone'
);
select tests.act_as(pg_temp.v('admin'));
select public.approve_establishment(pg_temp.v('salon'));
select tests.act_as(pg_temp.v('marta'));
select results_eq(
  $$ select x ->> 'status', x -> 'approved_at' <> 'null'::jsonb from (select public.get_onboarding_state(pg_temp.v('salon')) as x) s $$,
  $$ values ('approved', true) $$,
  'approved, with the date'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.notifications
   where establishment_id = pg_temp.v('salon') and kind = 'establishment_approved' and audience = 'establishment'),
  1, 'the salon gets the e-mail of the approval'
);
select is(
  (select count(*)::int from public.notifications n
   where n.establishment_id = pg_temp.v('salon')
     and n.kind in ('establishment_submitted', 'establishment_approved', 'establishment_returned')
     and (n.payload ?| array['client_name', 'client_phone', 'email', 'phone', 'reason'])),
  0, 'none of the e-mails of the review carries a client, an e-mail, a phone or a reason'
);

-- ---------------------------------------------------------------------------
-- The end of the exception of the import (FR-003)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select public.admin_set_listed(%L, true, %L)', pg_temp.v('salon'), 'Confirmado pela dona'),
  '42501', null, 'the admin no longer puts a salon in the search'
);
select lives_ok(
  format('select public.admin_set_listed(%L, false, %L)', pg_temp.v('salon'), 'Denúncia de propaganda'),
  'only takes it out, by moderation, with a reason'
);

select * from finish();
rollback;

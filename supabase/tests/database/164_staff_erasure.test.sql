-- Erasing the personal data of a record that left (spec 009, M2; research
-- R8, choice 6B; FR-042, FR-043, US-098, SC-009): only an inactive record,
-- only the owner; the specialties, the presentation, the photo and the whole
-- portfolio (taken down included) go, with the texts of the photos; the
-- name and the past times stay; the authorizations stay; the history keeps
-- the id only; activated again, the record comes back without data and with
-- data_erased_at; again, it does not fail; no erased text is left in
-- staff_members, catalog_photos or audit_log.
begin;

select plan(22);

select tests.create_user('dona@a164.test', 'Dona A', '16400000-0000-4000-8000-00000000000a');
select tests.create_user('gerente@a164.test', 'Gerente A', '16400000-0000-4000-8000-0000000000a1');
select tests.create_user('paula@a164.test', 'Paula', '16400000-0000-4000-8000-000000000001');
select tests.create_user('suporte@a164.test', 'Suporte', '16400000-0000-4000-8000-000000000005');
select tests.create_user('dona@b164.test', 'Dona B', '16400000-0000-4000-8000-00000000000b');
select tests.create_client('cliente@a164.test', 'Cliente Passada', '+5543990001640', '16400000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('16400000-0000-4000-8000-00000000000a', '164a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('16400000-0000-4000-8000-00000000000b', '164a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.add_member('164a0000-0000-4000-8000-00000000000a', '16400000-0000-4000-8000-0000000000a1', 'manager');
select tests.add_platform_role('16400000-0000-4000-8000-000000000005', 'support');
select tests.add_support_access('164a0000-0000-4000-8000-00000000000a', '16400000-0000-4000-8000-000000000005');
select tests.link_staff_login(tests.ref('164a0000-0000-4000-8000-00000000000a', 'bianca'), '16400000-0000-4000-8000-000000000001');

select set_config('test.a', '164a0000-0000-4000-8000-00000000000a', true);
select set_config('test.bianca', tests.ref('164a0000-0000-4000-8000-00000000000a', 'bianca')::text, true);
select set_config('test.ana', tests.ref('164a0000-0000-4000-8000-00000000000a', 'ana')::text, true);

-- Bianca: specialties, presentation, a photo, two portfolio photos (one
-- taken down by the admin, one already deleted with its texts), all with
-- marked texts; an authorization; a past appointment.
update public.staff_members
set role_short = 'Manicure TXTSHORT', role_long = 'Nail designer TXTLONG', bio = 'Minha historia TXTBIO'
where id = current_setting('test.bianca')::uuid;
insert into public.catalog_photos (id, establishment_id, kind, staff_member_id, path, width, height, byte_size, description, title, tag, created_by)
select x.id::uuid, current_setting('test.a')::uuid, x.kind::public.photo_kind, current_setting('test.bianca')::uuid,
  current_setting('test.a') || '/staff/' || current_setting('test.bianca') || '/' || gen_random_uuid() || '.jpg',
  800, 800, 1000, x.d, x.t, x.g, '16400000-0000-4000-8000-00000000000a'
from (values
  ('16400000-0000-4000-8000-0000000000f1', 'staff', 'Retrato TXTDESC1', null, null),
  ('16400000-0000-4000-8000-0000000000f2', 'portfolio', 'Unhas TXTDESC2', 'Gel TXTTITLE2', 'TXTTAG2'),
  ('16400000-0000-4000-8000-0000000000f3', 'portfolio', 'Tirada TXTDESC3', 'Francesa TXTTITLE3', 'TXTTAG3'),
  ('16400000-0000-4000-8000-0000000000f4', 'portfolio', 'Velha TXTDESC4', 'Antiga TXTTITLE4', null)
) as x (id, kind, d, t, g);
update public.catalog_photos set taken_down_at = now(), taken_down_reason = 'Foto de outra profissional'
where id = '16400000-0000-4000-8000-0000000000f3';
update public.catalog_photos set deleted_at = now() where id = '16400000-0000-4000-8000-0000000000f4';
insert into public.photo_authorizations (establishment_id, photo_id, path, declared_by, recorded_by, source, statement_version)
select p.establishment_id, p.id, p.path, '16400000-0000-4000-8000-00000000000a', '16400000-0000-4000-8000-00000000000a', 'app', '2026-11'
from public.catalog_photos p where p.id = '16400000-0000-4000-8000-0000000000f2';
select tests.add_appointment('16400000-0000-4000-8000-000000000003', current_setting('test.bianca')::uuid,
  now() - interval '3 days', now() - interval '3 days' + interval '1 hour', null, 'completed');

-- 1. Only an inactive record.
select tests.act_as('16400000-0000-4000-8000-00000000000a');
select throws_ok($$ select public.erase_staff_member_data(current_setting('test.bianca')::uuid) $$,
  'staff_member_active', 'an active record is refused');
select public.set_staff_member_active(current_setting('test.bianca')::uuid, false);

-- 2. Only the owner.
select tests.act_as('16400000-0000-4000-8000-0000000000a1');
select throws_ok($$ select public.erase_staff_member_data(current_setting('test.bianca')::uuid) $$, '42501', 'forbidden',
  'the manager is refused');
select tests.act_as('16400000-0000-4000-8000-000000000001');
select throws_ok($$ select public.erase_staff_member_data(current_setting('test.bianca')::uuid) $$, '42501', 'forbidden',
  'the professional is refused');
select tests.act_as('16400000-0000-4000-8000-000000000005');
select throws_ok($$ select public.erase_staff_member_data(current_setting('test.bianca')::uuid) $$, '42501', 'forbidden',
  'support is refused');
select tests.act_as('16400000-0000-4000-8000-00000000000b');
select throws_ok($$ select public.erase_staff_member_data(current_setting('test.bianca')::uuid) $$, 'P0002', 'not_found',
  'the owner of another salon gets not_found');
select throws_ok($$ select public.erase_staff_member_data(gen_random_uuid()) $$, 'P0002', 'not_found',
  'an unknown record is not_found');

-- 3. The erasure.
select tests.act_as('16400000-0000-4000-8000-00000000000a');
select set_config('test.paths', public.erase_staff_member_data(current_setting('test.bianca')::uuid)::text, true);
select tests.act_as_postgres();
select is(cardinality(current_setting('test.paths')::text[]), 4,
  'both files of the photo and of the live portfolio photo come back (the one taken down stays for the reconcile)');
select ok(
  (select bool_and(f like '%.jpg') and bool_or(f like '%.sm.jpg') from unnest(current_setting('test.paths')::text[]) as f),
  'the large and the small files come back'
);
select is(
  (select array[role_short, role_long, bio] from public.staff_members where id = current_setting('test.bianca')::uuid),
  array[null, null, null]::text[], 'the specialties and the presentation are gone'
);
select is((select display_name from public.staff_members where id = current_setting('test.bianca')::uuid), 'Bianca',
  'the name stays');
select ok((select data_erased_at is not null from public.staff_members where id = current_setting('test.bianca')::uuid),
  'data_erased_at is written');
select is(
  (select count(*)::int from public.catalog_photos where staff_member_id = current_setting('test.bianca')::uuid and deleted_at is null),
  0, 'the photo and the whole portfolio are deleted, taken down included'
);
select is(
  (select count(*)::int from public.catalog_photos where staff_member_id = current_setting('test.bianca')::uuid
     and (description is not null or title is not null or tag is not null)),
  0, 'no photo of the record keeps a text, the ones deleted before included'
);
select is(
  (select count(*)::int from public.photo_authorizations where photo_id = '16400000-0000-4000-8000-0000000000f2'),
  1, 'the authorization stays'
);
select is(
  (select count(*)::int from public.appointment_items where staff_member_id = current_setting('test.bianca')::uuid),
  1, 'the past appointment stays with the record'
);
select is(
  (select array[old_data::text, new_data::text, actor_capacity]
   from public.audit_log where action = 'staff_member.data_erased' and record_id = current_setting('test.bianca')::uuid),
  array[null, null, 'owner']::text[], 'the history keeps the id only, by the owner'
);
-- SC-009: no erased text anywhere.
select is(
  (select count(*)::int from public.staff_members s where s.id = current_setting('test.bianca')::uuid
     and concat_ws(' ', s.role_short, s.role_long, s.bio) ~ 'TXT'),
  0, 'no erased text is left in staff_members'
);
select is(
  (select count(*)::int from public.catalog_photos p where p.staff_member_id = current_setting('test.bianca')::uuid
     and concat_ws(' ', p.description, p.title, p.tag) ~ 'TXT'),
  0, 'no erased text is left in catalog_photos'
);
select is(
  (select count(*)::int from public.audit_log l where l.establishment_id = current_setting('test.a')::uuid
     and concat_ws(' ', l.old_data::text, l.new_data::text, l.reason) ~ 'TXT'),
  0, 'no erased text is left in audit_log'
);

-- 4. Again, and activated again.
select tests.act_as('16400000-0000-4000-8000-00000000000a');
select is(public.erase_staff_member_data(current_setting('test.bianca')::uuid), '{}'::text[],
  'again on an erased record, nothing comes back and nothing fails');
select lives_ok($$ select public.set_staff_member_active(current_setting('test.bianca')::uuid, true) $$,
  'the record is activated again');
select is(
  (select array[(r -> 'staff' ->> 'bio'), (r -> 'staff' ->> 'portfolio_count'), (r -> 'staff' ->> 'data_erased_at' is not null)::text]
   from (select public.get_salon_team(current_setting('test.a')::uuid, current_setting('test.bianca')::uuid) as r) as x),
  array[null, '0', 'true'], 'activated again, it comes back without data and with data_erased_at'
);

select * from finish();
rollback;

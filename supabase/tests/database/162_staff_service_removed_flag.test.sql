-- The new mark of the agenda (spec 009, M3; research R4; FR-002, FR-013,
-- FR-023, SC-004): staff_service_removed shows only on a confirmed future
-- time of the professional who left the service; the old marks do not
-- change; and no booked time changes service, price, duration, professional
-- or rules after the owner changes a price, a duration, a rule, a schedule,
-- unmarks a service, pauses, deletes or deactivates.
begin;

select plan(10);

select tests.create_user('dona@a162.test', 'Dona A', '16200000-0000-4000-8000-00000000000a');
select tests.create_client('maria@a162.test', 'Maria Souza', '+5543990001620', '16200000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('16200000-0000-4000-8000-00000000000a', '162a0000-0000-4000-8000-00000000000a', 'Studio A');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '162a0000-0000-4000-8000-00000000000a', h.id from public.holidays h;

select set_config('test.a', '162a0000-0000-4000-8000-00000000000a', true);
select set_config('test.ana', tests.ref('162a0000-0000-4000-8000-00000000000a', 'ana')::text, true);
select set_config('test.juliana', tests.ref('162a0000-0000-4000-8000-00000000000a', 'juliana')::text, true);
select set_config('test.bianca', tests.ref('162a0000-0000-4000-8000-00000000000a', 'bianca')::text, true);
select set_config('test.escova', tests.ref('162a0000-0000-4000-8000-00000000000a', 'escova')::text, true);
select set_config('test.manicure', tests.ref('162a0000-0000-4000-8000-00000000000a', 'manicure')::text, true);
select set_config('test.day', tests.agenda_day(2)::text, true);

-- Ana: a future escova, a past one left open (unclosed) and a cancelled one;
-- Juliana: a future escova; Bianca: a future manicure.
select set_config('test.future', tests.add_appointment('16200000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  tests.at(current_setting('test.day')::date, '09:00'))::text, true);
select set_config('test.past', tests.add_appointment('16200000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  now() - interval '1 day', now() - interval '1 day' + interval '45 minutes')::text, true);
select set_config('test.cancelled', tests.add_appointment('16200000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  tests.at(current_setting('test.day')::date, '10:00'), null, null, 'cancelled_by_client')::text, true);
select tests.add_appointment('16200000-0000-4000-8000-000000000003', current_setting('test.juliana')::uuid,
  tests.at(current_setting('test.day')::date, '11:00'));
select tests.add_appointment('16200000-0000-4000-8000-000000000003', current_setting('test.bianca')::uuid,
  tests.at(current_setting('test.day')::date, '14:00'));

create function pg_temp.flags(p_appointment text) returns jsonb language sql as $$
  select private.appointment_flags(i, now()) from public.appointment_items i where i.appointment_id = p_appointment::uuid $$;
create function pg_temp.items_print() returns text language sql as $$
  select md5(string_agg(concat_ws('|', i.id, i.service_id, i.variant_id, i.addon_ids, i.service_name, i.price_mode,
      i.price_cents, i.duration_minutes, i.buffer_after_minutes, i.staff_member_id, i.starts_at, i.ends_at,
      a.status, a.starts_at, a.ends_at, a.total_cents, a.cancel_notice_hours, a.late_tolerance_minutes), ',' order by i.id))
  from public.appointment_items i join public.appointments a on a.id = i.appointment_id
  where i.establishment_id = current_setting('test.a')::uuid $$;

select set_config('test.print', pg_temp.items_print(), true);
select set_config('test.past_flags', pg_temp.flags(current_setting('test.past'))::text, true);
select is(pg_temp.flags(current_setting('test.future')), '[]'::jsonb, 'a future time of a professional who does the service has no mark');

-- Ana stops doing the escova.
select tests.act_as('16200000-0000-4000-8000-00000000000a');
select public.set_staff_services(current_setting('test.ana')::uuid, '{}');
select tests.act_as_postgres();
select is(pg_temp.flags(current_setting('test.future')), '["staff_service_removed"]'::jsonb,
  'her confirmed future time gets staff_service_removed');
select is(pg_temp.flags(current_setting('test.past')), current_setting('test.past_flags')::jsonb,
  'a past time keeps only its old marks');
select is(pg_temp.flags(current_setting('test.cancelled')), '[]'::jsonb, 'a cancelled time gets no mark');
select is(
  (select count(*)::int from public.appointment_items i where i.establishment_id = current_setting('test.a')::uuid
     and i.staff_member_id <> current_setting('test.ana')::uuid and private.appointment_flags(i, now()) ? 'staff_service_removed'),
  0, 'the times of the others get no mark'
);

-- The owner changes everything around the times.
select tests.act_as('16200000-0000-4000-8000-00000000000a');
select public.save_service(current_setting('test.a')::uuid, jsonb_build_object(
  'id', current_setting('test.escova'), 'niche_id', (select niche_id from public.services where id = current_setting('test.escova')::uuid),
  'service_type_id', (select service_type_id from public.services where id = current_setting('test.escova')::uuid),
  'name', 'Escova', 'price_mode', 'fixed', 'price_cents', 9900, 'duration_minutes', 60));
select public.update_booking_rules(current_setting('test.a')::uuid, '{"free_cancel_hours": 48, "late_tolerance_minutes": 5}');
select public.set_work_schedule(current_setting('test.juliana')::uuid, '[{"weekday": 1, "starts_at": "09:00", "ends_at": "12:00"}]');
select public.set_service_status(current_setting('test.manicure')::uuid, 'paused');
select public.set_staff_member_active(current_setting('test.bianca')::uuid, false);
select tests.act_as_postgres();
select is(pg_temp.items_print(), current_setting('test.print'),
  'after a new price, duration, rules, schedule, unmarked service, pause and deactivation, no time changed');
select ok(
  (select private.appointment_flags(i, now()) @> '["outside_schedule"]' from public.appointment_items i
   where i.staff_member_id = current_setting('test.juliana')::uuid and i.ends_at > now()),
  'the old mark outside_schedule still shows'
);
select ok(
  (select private.appointment_flags(i, now()) @> '["service_unavailable", "staff_inactive"]' from public.appointment_items i
   where i.staff_member_id = current_setting('test.bianca')::uuid and i.ends_at > now()),
  'the old marks service_unavailable and staff_inactive still show'
);

-- Deleting the escova: its times keep service_unavailable, not the new mark.
select tests.act_as('16200000-0000-4000-8000-00000000000a');
select public.set_service_status(current_setting('test.escova')::uuid, 'deleted');
select tests.act_as_postgres();
select is(pg_temp.flags(current_setting('test.future')), '["service_unavailable"]'::jsonb,
  'a deleted service shows service_unavailable and not staff_service_removed');
select is(pg_temp.items_print(), current_setting('test.print'), 'and the deletion changed no time either');

select * from finish();
rollback;

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import 'bridge.dart';
import 'salon.dart';

/// What the scenarios of spec 008 (E60 to E63) share: Studio Bela Flor of
/// the seed (supabase/seed.sql, "Spec 008"), its owner at the front desk,
/// Lívia with the app, her record of paper, the steps of "Marcar" and the
/// days they use. Only the local stack.

const String belaFlor = '5eed0000-0000-4000-8000-0000000000e1';
const String belaFlorOwnerEmail = 'dona.belaflor@example.com';
const String belaFlorOwnerId = '5eed0000-0000-4000-8000-000000000001';

/// Lívia Santos, with the app (livia.local@horelia.test).
const String liviaProfileId = '5eed0008-0000-4000-8000-000000000001';
const String liviaEmail = 'livia.local@horelia.test';
const String liviaName = 'Lívia Santos';
const String liviaPhone = '+5543999990000';

const String carlaId = '5eed0004-0000-4000-8000-00000000f102';
const String carlaName = 'Carla';
const String biaId = '5eed0004-0000-4000-8000-00000000f103';
const String biaName = 'Bia';
const String manicureId = '5eed0004-0000-4000-8000-000000000105';
const String manicureName = 'Manicure';
const String haircutId = '5eed0004-0000-4000-8000-000000000101';
const String haircutName = 'Corte feminino';

/// The first day of the window of each scenario, in days after today in
/// the salon. Each one looks only at days where the agenda of its
/// professional and Lívia have nothing, so no scenario takes a day another
/// one booked, in the same run or in one before (the cliente scenarios use
/// Marina before day 48; E44 writes visits in the past).
abstract final class Window008 {
  /// E60 (Carla): a free start at 14:00.
  static const int e60 = 20;

  /// E61 (Carla): a Saturday.
  static const int e61 = 20;

  /// E62 (Bia): booked and moved on the same day.
  static const int e62 = 20;

  /// E63 (Bia): the time of the record of paper.
  static const int e63 = 50;
}

/// The record of Lívia (her account) at Bela Flor.
Future<String> liviaRecord() async =>
    '${await Bridge.value('''
  select c.id from public.clients c
  where c.establishment_id = '$belaFlor' and c.profile_id = '$liviaProfileId'
''')}';

/// The first day, from [fromDays] to [fromDays] + 60 days after today in
/// the salon, where [staffId] and Lívia have nothing and [serviceId] with
/// [staffId] has a free start that [where] accepts (on `s`, a start in UTC,
/// and `t`, its time in the salon). Saturdays only with [saturday].
Future<String> freeDay({
  required String staffId,
  required String serviceId,
  required int fromDays,
  String where = 'true',
  bool saturday = false,
}) async {
  final lines = '[{"service_id": "$serviceId", "staff_member_id": "$staffId"}]';
  final day = await Bridge.value('''
    select min(d.day)::text
    from generate_series(
      private.local_date(now(), '$zone') + $fromDays,
      private.local_date(now(), '$zone') + ${fromDays + 60},
      interval '1 day'
    ) as g (at)
    cross join lateral (select g.at::date as day) as d
    where (not $saturday or extract(isodow from d.day) = 6)
      and not exists (
        select 1 from public.agenda_blocks b
        where b.active and b.staff_member_id = '$staffId'
          and b.period && tstzrange(
            private.local_day_start(d.day, '$zone'),
            private.local_day_start(d.day + 1, '$zone'), '[)')
      )
      and not exists (
        select 1 from public.appointments a
        join public.clients c on c.id = a.client_id
        where (c.profile_id = '$liviaProfileId' or c.phone_e164 = '$liviaPhone')
          and a.status in ('confirmed', 'attendance_confirmed')
          and private.local_date(a.starts_at, '$zone') = d.day
      )
      and ($saturday or exists (
        select 1 from private.compute_slots(
          '$belaFlor'::uuid,
          array(select l from private.resolve_booking_lines(
            '$belaFlor'::uuid, '$lines'::jsonb) as l),
          d.day, d.day, now()
        ) as x (s)
        cross join lateral (
          select (x.s at time zone '$zone')::time as t
        ) as y
        where $where
      ))
  ''');
  if (day == null) throw TestFailure('no free day from $fromDays days on');
  return '$day';
}

/// A phone no record of the seed has: 43 9 and eight random digits.
String newPhoneDigits() {
  final random = Random.secure();
  return '439${List.generate(8, (_) => random.nextInt(10)).join()}';
}

/// The newest appointment of the record [clientId] at Bela Flor: its id,
/// start, status, source and whether it is a fit-in.
Future<Map<String, Object?>> latestOf(String clientId) async {
  final rows = await Bridge.rows('''
    select a.id, a.starts_at, a.status, a.source, a.fit_in, a.staff_note
    from public.appointments a
    where a.client_id = '$clientId'
    order by a.created_at desc limit 1
  ''');
  if (rows.isEmpty) throw TestFailure('no appointment of $clientId');
  return rows.single;
}

/// The search box of the step "Cliente".
Finder get clientSearch => find.descendant(
  of: find.byType(HSearchField),
  matching: find.byType(TextField),
);

/// A start of the free times (`14:00`).
Finder slot(String time) =>
    find.byWidgetPredicate((widget) => widget is Text && widget.data == time);

/// The starts offered (the time chips of the free times).
Finder get slotChips => find.descendant(
  of: find.byType(HTimeSlotGroup<DateTime>),
  matching: find.byType(HChip),
);

/// "Continuar" on the side of "Marcar".
Future<void> continueBooking(WidgetTester tester) async {
  await tap(tester, button(l10n.bookContinue));
  await idle(tester, const Duration(milliseconds: 500));
}

/// The step "Cliente": searches [query] and chooses [name].
Future<void> chooseClient(
  WidgetTester tester,
  String query,
  String name,
) async {
  await type(tester, clientSearch, query);
  await tap(tester, find.text(name));
  await continueBooking(tester);
}

/// The step "Serviços": [service] with [staff].
Future<void> chooseService(
  WidgetTester tester,
  String service,
  String staff,
) async {
  await tap(tester, find.text(service));
  final chip = find.widgetWithText(HChip, staff);
  await waitFor(tester, chip);
  final chosen = tester.widget<HChip>(chip.first).selected;
  if (!chosen) await tap(tester, chip);
  await continueBooking(tester);
}

/// The agenda of [day] of [staffId] and the marks of the piece of
/// [appointmentId] on it.
Future<Set<String>> agendaMarks(
  WidgetTester tester, {
  required String appointmentId,
  required String day,
  required String staffId,
}) async {
  // From the detail of a time, the agenda by its link keeps the day it had
  // (the shell of the salon stays): through another section first.
  go(tester, '/e/$belaFlor/clients');
  await idle(tester, const Duration(seconds: 1));
  go(tester, '/e/$belaFlor/agenda?date=$day&view=day&staff=$staffId');
  await waitFor(tester, find.text(l10n.liveLabel));
  final entry = await agendaEntry(appointmentId);
  await waitFor(tester, entry);
  return {
    for (final mark in tester.widget<HAgendaEntry>(entry.first).marks)
      mark.label,
  };
}

/// A time of the record [clientId] at Bela Flor, written as postgres, like
/// the seed: [serviceId] with [staffId] on the first free start of [day]
/// ([where] on `s`, the start). Returns the id of the appointment.
Future<String> writeTime({
  required String clientId,
  required String serviceId,
  required String staffId,
  required String day,
  String where = 'true',
}) async {
  final id = '${await Bridge.value('select gen_random_uuid()::text')}';
  final lines = '[{"service_id": "$serviceId", "staff_member_id": "$staffId"}]';
  await Bridge.sql('''
    do \$\$
    declare
      v_service public.services;
      v_starts timestamptz;
    begin
      select * into v_service from public.services where id = '$serviceId';
      select min(s.starts_at) into v_starts
      from private.compute_slots(
        '$belaFlor'::uuid,
        array(select l from private.resolve_booking_lines(
          '$belaFlor'::uuid, '$lines'::jsonb) as l),
        '$day'::date, '$day'::date, now()
      ) as s
      where $where;
      if v_starts is null then
        raise exception 'e2e: no free time on $day';
      end if;
      insert into public.appointments (id, establishment_id, client_id,
        source, booked_by, starts_at, ends_at, total_cents,
        cancel_notice_hours, late_tolerance_minutes, request_id)
      values ('$id', '$belaFlor', '$clientId', 'establishment',
        '$belaFlorOwnerId', v_starts,
        v_starts + make_interval(mins => v_service.duration_minutes),
        v_service.price_cents, 24, 15, gen_random_uuid());
      insert into public.appointment_items (establishment_id, appointment_id,
        position, service_id, service_name, price_mode, price_cents,
        duration_minutes, buffer_after_minutes, staff_member_id, starts_at,
        ends_at)
      values ('$belaFlor', '$id', 1, v_service.id, v_service.name,
        v_service.price_mode, v_service.price_cents,
        v_service.duration_minutes, v_service.buffer_after_minutes,
        '$staffId', v_starts,
        v_starts + make_interval(mins => v_service.duration_minutes));
      perform private.write_appointment_blocks('$id');
    end
    \$\$;
  ''');
  return id;
}

/// The record of paper with the phone of Lívia (the pair the merge
/// suggests), with a time to come and no open request: the one of the seed
/// while it is not merged, or a new one (a merge clears the phone of the
/// record it joins). Returns the record and its time to come.
Future<({String record, String appointment})> paperRecord(String mark) async {
  var record = await Bridge.value('''
    select c.id from public.clients c
    where c.establishment_id = '$belaFlor' and c.profile_id is null
      and c.phone_e164 = '$liviaPhone'
  ''');
  record ??= await Bridge.sql('''
      with made as (
        insert into public.clients (establishment_id, full_name, phone_e164,
          created_by, first_booked_at)
        values ('$belaFlor', 'Lívia (caderno) $mark', '$liviaPhone',
          '$belaFlorOwnerId', now() - interval '30 days')
        returning id
      )
      select id from made
    ''');
  // A request left open by a run before gives way.
  await Bridge.sql('''
    update public.client_merge_requests set status = 'cancelled'
    where unlinked_client_id = '$record' and status = 'pending'
  ''');
  var appointment = await Bridge.value('''
    select a.id from public.appointments a
    where a.client_id = '$record' and a.status = 'confirmed'
      and a.starts_at > now()
    order by a.starts_at limit 1
  ''');
  appointment ??= await writeTime(
    clientId: '$record',
    serviceId: '5eed0004-0000-4000-8000-000000000102',
    staffId: biaId,
    day: await freeDay(
      staffId: biaId,
      serviceId: '5eed0004-0000-4000-8000-000000000102',
      fromDays: Window008.e63,
    ),
  );
  return (record: '$record', appointment: '$appointment');
}

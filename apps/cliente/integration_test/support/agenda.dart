import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'app.dart';
import 'bridge.dart';

// The salon of the seed the agenda tests book at (supabase/seed.sql): Studio
// Bela Flor, its owner, Marina and "Corte feminino" (60 min, 10 min of
// cleaning after).
const String salonId = '5eed0000-0000-4000-8000-0000000000e1';
const String salonSlug = 'teste-studio-bela-flor';
const String salonName = 'Studio Bela Flor';
const String salonOwnerId = '5eed0000-0000-4000-8000-000000000001';
const String marinaId = '5eed0004-0000-4000-8000-00000000f101';
const String marinaName = 'Marina';
const String haircutId = '5eed0004-0000-4000-8000-000000000101';
const String haircutName = 'Corte feminino';
const String salonZone = 'America/Sao_Paulo';

/// The booking lines of "Corte feminino with Marina", as the database takes
/// them.
const String haircutWithMarina =
    '[{"service_id": "$haircutId", "staff_member_id": "$marinaId"}]';

/// A day of the salon (no time, no zone): what the calendar shows.
typedef SalonDay = ({int year, int month, int day});

SalonDay _parseDay(Object? value) {
  final parts = '$value'.split('-').map(int.parse).toList();
  return (year: parts[0], month: parts[1], day: parts[2]);
}

String dayText(SalonDay day) =>
    '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
    '${'${day.day}'.padLeft(2, '0')}';

/// The first day of the window of each scenario that books at Marina, in
/// days after today in the salon (never the zone of the phone or of the
/// session). Each scenario looks in its own window, and only at days nobody
/// touched yet (see [freeDays]), so no scenario finds a day another one
/// booked or blocked, in the same run or in a run before on the same stack.
abstract final class AgendaWindow {
  static const int e20 = 2;
  static const int e21 = 6;
  static const int e22 = 10;
  static const int e23 = 14;

  /// The Android side of E24 and E25; the web side (Negócios) uses the same
  /// window for its day (apps/negocios/integration_test).
  static const int e24 = 18;
}

/// The days with free times of Marina for "Corte feminino", from
/// [fromDays] days after today in the salon, asked to the same engine the
/// app reads. Only days where Marina's agenda has nothing at all (no
/// appointment, no block, no time off): a day another scenario booked is
/// never shared, and a whole day can be blocked without a conflict
/// (`agenda_conflict`). The day starts and ends in the zone of the salon,
/// so the answer is the same at any hour of the run, 21h to 8h included.
Future<List<SalonDay>> freeDays({required int fromDays, int count = 2}) async {
  final rows = await Bridge.rows('''
    select d.day::text as day
    from (
      select distinct private.local_date(s.starts_at, '$salonZone') as day
      from private.compute_slots(
        '$salonId'::uuid,
        array(
          select l from private.resolve_booking_lines(
            '$salonId'::uuid, '$haircutWithMarina'::jsonb
          ) as l
        ),
        private.local_date(now(), '$salonZone') + $fromDays,
        private.local_date(now(), '$salonZone') + ${fromDays + 30},
        now()
      ) as s
    ) as d
    where not exists (
      select 1 from public.agenda_blocks b
      where b.agenda_owner_id = private.agenda_owner_of('$marinaId'::uuid)
        and b.active
        and b.period && tstzrange(
          private.local_instant(d.day, '00:00', '$salonZone'),
          private.local_instant(d.day + 1, '00:00', '$salonZone'),
          '[)'
        )
    )
    order by 1
    limit $count
  ''');
  if (rows.length < count) {
    throw StateError(
      'Marina has fewer than $count untouched days with free times '
      'from $fromDays days on',
    );
  }
  return [for (final row in rows) _parseDay(row['day'])];
}

/// Whether Marina has any free time for "Corte feminino" on [day].
Future<bool> hasFreeTimes(SalonDay day) async {
  final free = await Bridge.value('''
    select count(*) as free
    from private.compute_slots(
      '$salonId'::uuid,
      array(
        select l from private.resolve_booking_lines(
          '$salonId'::uuid, '$haircutWithMarina'::jsonb
        ) as l
      ),
      '${dayText(day)}'::date, '${dayText(day)}'::date, now()
    )
  ''');
  return free != 0;
}

/// The id of the profile of the account with [email].
Future<String> profileIdOf(String email) async {
  final id = await Bridge.value(
    'select id from auth.users where email = ${sqlText(email)}',
  );
  return '$id';
}

/// The newest appointment of the account with [email]: its id, its start
/// and its status.
Future<Map<String, Object?>> latestAppointment(String email) async {
  final rows = await Bridge.rows('''
    select a.id, a.starts_at, a.status
    from public.appointments a
    join auth.users u on u.id = a.client_profile_id
    where u.email = ${sqlText(email)}
    order by a.created_at desc
    limit 1
  ''');
  if (rows.isEmpty) throw StateError('no appointment for the account');
  return rows.single;
}

/// Runs [call] (an SQL expression) as the person with [profileId], with the
/// role and the claims the Data API would give her.
Future<Object?> callAs(String profileId, String call) async {
  final claims =
      '{"sub": "$profileId", "role": "authenticated", "aud": "authenticated"}';
  return await Bridge.value('''
    with claims as materialized (
      select set_config('request.jwt.claims', '$claims', true) as c,
        set_config('request.jwt.claim.sub', '$profileId', true) as s,
        set_config('request.jwt.claim.role', 'authenticated', true) as r
    )
    select ($call)::text as result from claims
  ''');
}

/// From anywhere: the salon's profile by its link, "+" on "Corte feminino",
/// "Continuar", up to "Com quem?".
Future<void> startBooking(PatrolIntegrationTester $) async {
  await openLink($, '/places/$salonSlug');
  final add = $(find.bySemanticsLabel(l10n.serviceAdd(haircutName)));
  await add.scrollTo();
  await add.tap();
  await $(l10n.placeContinue).tap();
  await $(l10n.bookingWhoTitle).waitUntilVisible();
}

/// "Com quem?": Marina, then "Continuar", up to "Quando fica bom?".
Future<void> chooseMarina(PatrolIntegrationTester $) async {
  await $(HProfessionalOption).containing(marinaName).tap();
  await $(l10n.bookingContinue).tap();
  await $(l10n.bookingWhenTitle).waitUntilVisible();
}

/// The day of the calendar whose words for screen readers start with [day].
Finder calendarDay(int day) => find.byWidgetPredicate(
  (widget) =>
      widget is HPressable &&
      (widget.semanticLabel?.startsWith('$day, ') ?? false),
);

/// Moves the calendar to the month of [day] (from whatever month it opened
/// on) and taps [day].
Future<void> pickDay(PatrolIntegrationTester $, SalonDay day) async {
  await $(HMonthCalendar).waitUntilVisible();
  for (var moves = 0; moves < 24; moves++) {
    final shown = $.tester.widget<HMonthCalendar>(find.byType(HMonthCalendar));
    final months = (day.year - shown.year) * 12 + day.month - shown.month;
    if (months == 0) break;
    await $(
      find.bySemanticsLabel(
        months > 0 ? l10n.calendarNext : l10n.calendarPrevious,
      ),
    ).tap();
    await $.pump(const Duration(milliseconds: 500));
  }
  await $(calendarDay(day.day)).scrollTo();
  await $(calendarDay(day.day)).tap();
}

/// The free times on screen (chips such as "14:30").
Finder get timeSlots => find.descendant(
  of: find.byWidgetPredicate((widget) => widget is HTimeSlotGroup),
  matching: find.textContaining(RegExp(r'^\d{1,2}:\d{2}$')),
);

/// Taps the first free time of the chosen day and returns it ("09:00").
Future<String> pickFirstTime(PatrolIntegrationTester $) async {
  await $(timeSlots).first.waitUntilVisible();
  final slot = $(timeSlots).first;
  final text = $.tester.widget<Text>(slot).data!;
  await slot.scrollTo();
  await slot.tap();
  return text;
}

/// "Continuar" on the times, up to "Confira e confirme".
Future<void> continueToReview(PatrolIntegrationTester $) async {
  await $(l10n.bookingContinue).tap();
  await $(l10n.bookingReviewTitle).waitUntilVisible();
}

/// "Confirmar agendamento", up to "Horário marcado!".
Future<void> confirmBooking(PatrolIntegrationTester $) async {
  await $(l10n.bookingConfirm).tap();
  await $(l10n.bookingDoneTitle).waitUntilVisible();
}

/// The whole booking of a signed-in client on [day]: returns the time.
Future<String> bookHaircut(PatrolIntegrationTester $, SalonDay day) async {
  await startBooking($);
  await chooseMarina($);
  await pickDay($, day);
  final time = await pickFirstTime($);
  await continueToReview($);
  await confirmBooking($);
  return time;
}

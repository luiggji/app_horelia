import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_notifications.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/home/data/repositories/demo_home_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_core/horelia_core.dart';

import '../helpers/flow_e_fixtures.dart';

/// The same thing shows the same value on every screen of the
/// demonstration: an appointment says what its place's catalog says.
void main() {
  final now = wednesday.nowUtc();
  final demo = DemoAppointments(now);

  Iterable<(Appointment, AppointmentService)> lines() => [
    for (final appointment in demo.appointments)
      for (final service in appointment.services) (appointment, service),
  ];

  test('every service booked has the name, length and price of the '
      "place's catalog", () {
    final found = <String>[];
    for (final (appointment, line) in lines()) {
      final profile = DemoPlaceProfiles.byId(appointment.place.id)!;
      final service = profile.services
          .where((item) => item.name == line.name)
          .toList();
      expect(service, hasLength(1), reason: line.name);
      final prices = {
        service.single.price,
        for (final option in service.single.options) option.price,
      };
      final minutes = {
        service.single.durationMinutes,
        for (final option in service.single.options) option.durationMinutes,
      };
      final price = prices.contains(line.price)
          ? 'price ok'
          : 'price ${line.price.format()} not in the catalog';
      final length = minutes.contains(line.durationMinutes)
          ? 'length ok'
          : 'length ${line.durationMinutes} not in $minutes';
      found.add('${appointment.id} ${line.name}: $price, $length');
    }
    expect(
      found.where((line) => line.contains('not in')),
      isEmpty,
      reason: found.join('\n'),
    );
  });

  test('every professional booked is on the team of the place', () {
    for (final (appointment, line) in lines()) {
      final team = DemoPlaceProfiles.byId(appointment.place.id)!.team;
      expect(
        team.map((member) => member.name),
        contains(line.professionalName),
        reason: '${appointment.id} ${line.name}',
      );
      expect(line.professionalId, isNotNull);
    }
  });

  test('the place of an appointment is the place of its profile', () {
    for (final appointment in demo.appointments) {
      final profile = DemoPlaceProfiles.byId(appointment.place.id)!;
      expect(appointment.place.name, profile.summary.name);
      expect(appointment.place.initials, profile.identity.initials);
      expect(appointment.place.accentColor, profile.identity.accentColor);
      expect(
        appointment.place.addressLine,
        '${profile.street} · ${profile.neighborhood}',
        reason: appointment.place.name,
      );
    }
  });

  test('the total of an appointment is the sum of its services', () {
    for (final appointment in demo.appointments) {
      expect(
        appointment.total,
        Money.sum([for (final line in appointment.services) line.price]),
      );
    }
  });

  test('the price a place starts from is its cheapest service, and it '
      'offers the services the search finds it by', () {
    for (final place in DemoPlaces.all) {
      final services = DemoPlaceProfiles.byId(place.id)!.services;
      final cheapest = services
          .map((service) => service.price)
          .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
      expect(place.fromPrice, cheapest, reason: place.name);
      expect(
        services.map((service) => service.name).toSet(),
        containsAll(place.services),
        reason: place.name,
      );
    }
  });

  test('the card of a place and its profile agree', () {
    for (final place in DemoPlaces.all) {
      final profile = DemoPlaceProfiles.byId(place.id)!;
      expect(profile.summary, place);
      expect(
        profile.starCounts.fold<int>(0, (sum, count) => sum + count),
        place.reviewCount,
        reason: place.name,
      );
    }
  });

  group('Início, Anteriores and the reminders tell the same story', () {
    // Every day of a week, so a past day the place is closed (Sunday, or
    // Monday at Ateliê Íris) is never chosen.
    final clocks = [
      for (var day = 0; day < 7; day++)
        FixedClock(DateTime.utc(2026, 11, 9 + day, 13)),
    ];

    Future<HomeFeed> home(Clock clock) async {
      final controller = DemoController(latency: Duration.zero, clock: clock)
        ..session.value = DemoSession.signedIn;
      addTearDown(controller.dispose);
      final result = await DemoHomeRepository(controller).getHome();
      return (result as Success<HomeFeed>).value;
    }

    int daysBetween(ZonedDateTime from, ZonedDateTime to) => DateTime.utc(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

    Iterable<Appointment> doneAt(
      DemoAppointments demo,
      String placeSlug,
      bool Function(String service) service,
    ) => demo.appointments.where(
      (appointment) =>
          appointment.status == AppointmentStatus.completed &&
          appointment.place.slug == placeSlug &&
          appointment.services.any((line) => service(line.name)),
    );

    test(
      'every "Agendar de novo" is a service she had at that place',
      () async {
        for (final clock in clocks) {
          final now = clock.nowUtc();
          final demo = DemoAppointments(now);
          final feed = await home(clock);
          expect(feed.bookAgain, isNotEmpty);
          for (final suggestion in feed.bookAgain) {
            final done = doneAt(
              demo,
              suggestion.placeSlug,
              (service) => service == suggestion.serviceName,
            );
            expect(
              done,
              isNotEmpty,
              reason: '${suggestion.serviceName} at ${suggestion.placeName}',
            );
            expect(
              done.every((appointment) => appointment.start.utc.isBefore(now)),
              isTrue,
            );
          }
        }
      },
    );

    test(
      'the care reminder counts the days since the lashes she had',
      () async {
        for (final clock in clocks) {
          final now = clock.nowUtc();
          final demo = DemoAppointments(now);
          final reminder = (await home(clock)).reminder!;
          final lashes = doneAt(
            demo,
            reminder.placeSlug,
            (service) => service.contains('cílios'),
          ).toList();
          expect(lashes, hasLength(1));
          final today = ZonedDateTime.fromUtc(now, lashes.single.start.zone);
          expect(
            reminder.title,
            'Seus cílios estão no ${daysBetween(lashes.single.start, today)}º '
            'dia',
          );

          final care = DemoNotifications.all(
            now,
            read: const {},
          ).singleWhere((item) => item.kind == NotificationKind.careReminder);
          expect(care.placeSlug, reminder.placeSlug);
          expect(
            care.body,
            startsWith(
              'Faz ${daysBetween(lashes.single.start, care.sentAt)} dias.',
            ),
          );
          expect(care.sentAt.isAfter(lashes.single.end), isTrue);
        }
      },
    );

    test('the reminder and the review are about the blow-dry she had', () {
      for (final clock in clocks) {
        final now = clock.nowUtc();
        final demo = DemoAppointments(now);
        final blowDry = doneAt(
          demo,
          DemoPlaces.espacoDalia.slug,
          (service) => service == 'Escova modelada',
        ).single;
        final notifications = DemoNotifications.all(now, read: const {});
        final reminder = notifications.singleWhere(
          (item) => item.kind == NotificationKind.appointmentReminder,
        );
        final review = notifications.singleWhere(
          (item) => item.kind == NotificationKind.reviewInvitation,
        );

        // "amanhã, às 16:00": sent the day before, at the same time.
        expect(
          reminder.body,
          startsWith('Escova modelada, amanhã, às 16:00 · '),
        );
        expect(reminder.sentAt, blowDry.start.plusDays(-1));
        expect(blowDry.start.hour, 16);
        // "Como foi?" comes after it ends and she has not rated it yet.
        expect(review.body, contains('escova modelada'));
        expect(review.sentAt.isAfter(blowDry.end), isTrue);
        expect(review.sentAt.utc.isBefore(now), isTrue);
        expect(blowDry.rating, isNull);
        // It opens the review of that visit.
        expect(review.appointmentId, blowDry.id);
        // The list stays newest first.
        final sent = [for (final item in notifications) item.sentAt.utc];
        expect(sent, [...sent]..sort((a, b) => b.compareTo(a)));
      }
    });

    test('what she had took place on a day and at an hour the place opens', () {
      for (final clock in clocks) {
        final demo = DemoAppointments(clock.nowUtc());
        for (final id in [
          DemoAppointments.pastDaliaBlowDryId,
          DemoAppointments.pastLashesId,
          DemoAppointments.pastBrowsId,
        ]) {
          final appointment = demo.appointments.singleWhere(
            (item) => item.id == id,
          );
          final day = DemoPlaceProfiles.byId(appointment.place.id)!.weekHours
              .singleWhere(
                (hours) => hours.weekday == appointment.start.weekday,
              );
          final opens = appointment.start.hour * 60 + appointment.start.minute;
          final closes = appointment.end.hour * 60 + appointment.end.minute;
          expect(day.isClosed, isFalse, reason: '$id on ${clock.nowUtc()}');
          expect(opens, greaterThanOrEqualTo(day.opensAt!), reason: id);
          expect(closes, lessThanOrEqualTo(day.closesAt!), reason: id);
          expect(appointment.start.utc.isBefore(clock.nowUtc()), isTrue);
        }
      }
    });

    test('what is booked days ahead falls on a day and at an hour the place '
        'opens', () {
      for (final clock in clocks) {
        final demo = DemoAppointments(clock.nowUtc());
        for (final id in [
          DemoAppointments.blowDryId,
          DemoAppointments.browsId,
        ]) {
          final appointment = demo.appointments.singleWhere(
            (item) => item.id == id,
          );
          final day = DemoPlaceProfiles.byId(appointment.place.id)!.weekHours
              .singleWhere(
                (hours) => hours.weekday == appointment.start.weekday,
              );
          final reason = '${appointment.id} on ${clock.nowUtc()}';
          final opens = appointment.start.hour * 60 + appointment.start.minute;
          final closes = appointment.end.hour * 60 + appointment.end.minute;
          expect(day.isClosed, isFalse, reason: reason);
          expect(opens, greaterThanOrEqualTo(day.opensAt!), reason: reason);
          expect(closes, lessThanOrEqualTo(day.closesAt!), reason: reason);
          expect(appointment.start.utc.isAfter(clock.nowUtc()), isTrue);
        }
      }
    });
  });

  group('the next appointment (manicure at Studio Bela Flor)', () {
    // Every day of a week (9 Nov 2026 is a Monday), at hours across the day
    // in São Paulo (UTC-3): 06:00, 08:30, 10:00, 15:59, 16:00, 17:20, 17:31,
    // 20:00 and 23:45.
    final times = [
      for (var day = 0; day < 7; day++)
        for (final (hour, minute) in const [
          (9, 0),
          (11, 30),
          (13, 0),
          (18, 59),
          (19, 0),
          (20, 20),
          (20, 31),
          (23, 0),
          (26, 45),
        ])
          DateTime.utc(2026, 11, 9 + day, hour, minute),
    ];
    final week = DemoPlaceProfiles.studioBelaFlor.weekHours;

    // From Saturday after 17:30 to Sunday at 09:00 the Studio has no time
    // within the notice: it is closed on Sunday.
    bool noOpenTimeWithinNotice(ZonedDateTime local) =>
        (local.weekday == DateTime.saturday &&
            local.hour * 60 + local.minute > 17 * 60 + 30) ||
        (local.weekday == DateTime.sunday && local.hour < 9);

    test('falls while the Studio is open, ahead of now', () {
      for (final now in times) {
        final next = DemoAppointments(now).appointments
            .singleWhere((item) => item.id == DemoAppointments.nextId);
        final day = week.singleWhere(
          (hours) => hours.weekday == next.start.weekday,
        );
        final reason = 'now $now, next ${next.start}';
        expect(day.isClosed, isFalse, reason: reason);
        expect(
          next.start.hour * 60 + next.start.minute,
          greaterThanOrEqualTo(day.opensAt!),
          reason: reason,
        );
        expect(
          next.end.hour * 60 + next.end.minute,
          lessThanOrEqualTo(day.closesAt!),
          reason: reason,
        );
        expect(next.start.utc.isAfter(now), isTrue, reason: reason);
      }
    });

    test('stays outside the notice to cancel whenever the Studio allows', () {
      for (final now in times) {
        final local = ZonedDateTime.fromUtc(now, DemoPlaces.timeZone);
        final next = DemoAppointments(now).appointments
            .singleWhere((item) => item.id == DemoAppointments.nextId);
        final reason = 'now $local, next ${next.start}';
        if (noOpenTimeWithinNotice(local)) {
          // The first time the Studio opens: Monday at 09:00.
          expect(next.start.weekday, DateTime.monday, reason: reason);
          expect(next.start.hour, 9, reason: reason);
          expect(next.start.minute, 0, reason: reason);
          continue;
        }
        expect(next.isWithinNotice(now), isFalse, reason: reason);
        expect(
          next.start.utc.difference(now),
          lessThanOrEqualTo(
            const Duration(hours: DemoAppointments.cancelNoticeHours),
          ),
          reason: reason,
        );
      }
    });

    test('keeps 16:00 on the days the Studio opens', () {
      for (final now in times) {
        final local = ZonedDateTime.fromUtc(now, DemoPlaces.timeZone);
        final next = DemoAppointments.nextStart(now);
        final at16 = local.hour < 16 ? local : local.plusDays(1);
        if (at16.weekday == DateTime.sunday) continue;
        expect((next.hour, next.minute), (16, 0), reason: 'now $local');
      }
    });

    test('the notice of the confirmation says its day and time', () {
      // Sunday at 10:00: Monday at 09:00, the first time the Studio opens.
      final sunday = DateTime.utc(2026, 11, 15, 13);
      final confirmed = DemoNotifications.all(
        sunday,
        read: const {},
      ).singleWhere((item) => item.appointmentId == DemoAppointments.nextId);
      expect(confirmed.body, contains('amanhã, às 09:00'));

      final monday = DateTime.utc(2026, 11, 9, 13);
      expect(
        DemoNotifications.all(monday, read: const {})
            .singleWhere(
              (item) => item.appointmentId == DemoAppointments.nextId,
            )
            .body,
        contains('hoje, às 16:00'),
      );
    });
  });
}

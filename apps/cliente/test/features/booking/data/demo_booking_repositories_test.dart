import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_booking_repository.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/demo_place_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../helpers/flow_c_fixtures.dart';
import '../../../helpers/flow_d_fixtures.dart';
import '../../../helpers/flow_e_fixtures.dart';

/// The demonstration agenda, seen at 10:00 of Wednesday, 11/11/2026: Friday
/// has its usual six times, Saturday (three days ahead) is full and Sunday
/// is closed.
void main() {
  late DemoController demo;
  late DemoAppointmentsRepository appointments;
  late DemoNotificationsRepository notifications;
  late DemoAvailabilityRepository availability;
  late DemoBookingRepository booking;

  T value<T>(Result<T> result) => (result as Success<T>).value;
  AppFailure failureOf<T>(Result<T> result) => (result as Failure<T>).failure;

  setUp(() {
    demo = DemoController(latency: Duration.zero, clock: FixedClock(bookingNow))
      ..session.value = DemoSession.signedIn;
    appointments = DemoAppointmentsRepository(demo);
    notifications = DemoNotificationsRepository(demo);
    availability = DemoAvailabilityRepository(demo, appointments);
    booking = DemoBookingRepository(demo, appointments, notifications);
  });

  tearDown(() async {
    await appointments.dispose();
    demo.dispose();
  });

  // Friday at 14:00 is free; at 15:00 it is not.
  final free = bookingDraft(
    first: ana,
    second: bianca,
    start: november(13, 14),
  );

  group('availability', () {
    test('tells how free each day of the month is', () async {
      final month = value(
        await availability.daysWithSlots(free, year: 2026, month: 11),
      );

      expect(month.today, november(11));
      expect(month.levelOf(november(10)), AvailabilityLevel.closed);
      expect(month.levelOf(november(11)), AvailabilityLevel.few);
      expect(month.levelOf(november(13)), AvailabilityLevel.available);
      expect(month.levelOf(november(14)), AvailabilityLevel.full);
      expect(month.levelOf(november(15)), AvailabilityLevel.closed);
    });

    test('lists the free times of a day, whatever the hour asked', () async {
      final slots = value(await availability.slots(free, november(13, 18)));

      expect(slots, hasLength(6));
      expect(slots.first, november(13, 9));
      expect(value(await availability.slots(free, november(14))), isEmpty);
    });

    test('offers the day before and the next days for a full day', () async {
      final nearest = value(
        await availability.nearestSlots(free, november(14)),
      );

      expect(nearest, [november(13, 9), november(16, 9), november(17, 9)]);
    });

    test('offers the same day first, then the same hour of the next '
        'days, for a time that was taken', () async {
      final nearest = value(
        await availability.nearestSlots(free, november(13, 14)),
      );

      expect(nearest, [
        november(13, 15, 30),
        november(13, 16, 30),
        november(16, 14),
      ]);
      expect(
        value(
          await availability.nearestSlots(free, november(13, 14), limit: 2),
        ),
        hasLength(2),
      );
    });

    test('fails as the scenario says', () async {
      demo.scenario.value = DemoScenario.offline;

      expect(
        failureOf(await availability.slots(free, november(13))),
        isA<NetworkFailure>(),
      );
      expect(
        failureOf(await availability.nearestSlots(free, november(13))),
        isA<NetworkFailure>(),
      );
      expect(
        failureOf(
          await availability.daysWithSlots(free, year: 2026, month: 11),
        ),
        isA<NetworkFailure>(),
      );
    });
  });

  group('booking', () {
    test('books at once when the agenda is free, and Agendamentos '
        'shows it', () async {
      final changed = expectLater(appointments.watchChanges(), emits(null));

      final outcome = value(await booking.book(free));

      await changed;
      final appointment = outcome.appointment;
      expect(appointment.status, AppointmentStatus.confirmed);
      expect(appointment.place.slug, belaFlor.slug);
      expect(appointment.place.addressLine, 'Rua das Flores, 120 · Centro');
      expect(appointment.serviceNames, ['Escova modelada', 'Manicure em gel']);
      expect(appointment.professionalNames, ['Ana Paula', 'Bianca']);
      expect(appointment.services.last.start, november(13, 14, 45));
      expect(appointment.end, november(13, 16));
      expect(appointment.total, const Money.fromReais(145));
      expect(appointment.freeCancelUntil, november(12, 14));
      final UpcomingAppointments upcoming = value(
        await appointments.upcoming(),
      );
      expect(upcoming.appointments, contains(appointment));
      expect(value(await appointments.get(appointment.id)), appointment);
    });

    test('reminds as the notification preferences say', () async {
      final preferences = value(await notifications.preferences());
      await notifications.savePreferences(
        preferences.copyWith(reminderLead: ReminderLead.hours2),
      );

      final outcome = value(await booking.book(free));

      expect(outcome.appointment.reminder, ReminderLead.hours2);
    });

    test('books with no preference of professional', () async {
      final outcome = value(
        await booking.book(bookingDraft(start: november(13, 14))),
      );

      expect(outcome.appointment.professionalNames, isEmpty);
    });

    test('refuses a time that is not free anymore', () async {
      for (final start in [
        // Not one of the times of the day.
        november(13, 15),
        // A full day.
        november(14, 9),
        // Gone.
        november(11, 9),
      ]) {
        final result = await booking.book(free.copyWith(start: start));

        expect(
          failureOf(result),
          isA<ConflictFailure>().having(
            (failure) => failure.code,
            'code',
            ConflictCodes.slotUnavailable,
          ),
        );
      }
      expect(value(await appointments.upcoming()).appointments, hasLength(3));
    });

    test('refuses when the panel says someone took the time', () async {
      demo.scenario.value = DemoScenario.slotUnavailable;

      expect(failureOf(await booking.book(free)), isA<ConflictFailure>());
    });

    test('asks a guest to sign in', () async {
      demo.session.value = DemoSession.guest;

      expect(
        failureOf(await booking.book(free)),
        isA<UnauthenticatedFailure>(),
      );
      expect(
        failureOf(
          await booking.joinWaitlist(
            WaitlistRequest(
              draft: free,
              days: [november(14)],
              periods: const [DayPart.morning],
            ),
          ),
        ),
        isA<UnauthenticatedFailure>(),
      );
    });

    test('refuses a booking with no time or no service', () async {
      expect(
        failureOf(await booking.book(bookingDraft())),
        isA<ValidationFailure>(),
      );
      expect(
        failureOf(
          await booking.book(
            BookingDraft(
              place: belaFlor,
              lines: const [],
              start: november(13, 14),
            ),
          ),
        ),
        isA<ValidationFailure>(),
      );
    });

    test('fails as the scenario says', () async {
      demo.scenario.value = DemoScenario.offline;

      expect(failureOf(await booking.book(free)), isA<NetworkFailure>());
      expect(
        failureOf(
          await booking.joinWaitlist(
            WaitlistRequest(
              draft: free,
              days: [november(14)],
              periods: const [DayPart.morning],
            ),
          ),
        ),
        isA<NetworkFailure>(),
      );
    });
  });

  group('the agenda', () {
    // The blow-dry with Ana and the manicure with Carla, for whom 14:00 of
    // Friday is free; and the same with Juliana.
    final withAna = bookingDraft(first: ana, second: carla);
    final withJuliana = bookingDraft(first: juliana, second: carla);

    Future<List<ZonedDateTime>> friday(BookingDraft draft) async {
      final slots = await availability.slots(draft, november(13));
      return value<List<ZonedDateTime>>(slots);
    }

    test('a booked time leaves the free times of who attends, and is not '
        'booked twice', () async {
      expect(await friday(withAna), contains(november(13, 14)));

      final first = value(await booking.book(free));
      final twice = await booking.book(free);

      expect(first.appointment.services.first.professionalId, ana.id);
      expect(first.appointment.services.last.professionalId, bianca.id);
      expect(
        failureOf(twice),
        isA<ConflictFailure>().having(
          (failure) => failure.code,
          'code',
          ConflictCodes.slotUnavailable,
        ),
      );
      expect(value(await appointments.upcoming()).appointments, hasLength(4));
      expect(await friday(withAna), isNot(contains(november(13, 14))));
      expect(await friday(withJuliana), contains(november(13, 14)));
    });

    test('with no one known for the service, the place itself is not booked '
        'twice', () async {
      final anyone = bookingDraft(start: november(13, 14));

      final outcome = value(await booking.book(anyone));

      expect(outcome.appointment.services.first.professionalId, isNull);
      expect(failureOf(await booking.book(anyone)), isA<ConflictFailure>());
    });

    test('cancelling gives the time back, rescheduling swaps it', () async {
      final booked = value(await booking.book(free)).appointment;
      await appointments.cancel(booked.id);

      expect(await friday(withAna), contains(november(13, 14)));

      final again = value(await booking.book(free)).appointment;
      await appointments.reschedule(again.id, november(13, 16, 30));

      final slots = await friday(withAna);
      expect(slots, contains(november(13, 14)));
      expect(slots, isNot(contains(november(13, 16, 30))));
      final nearest = value(
        await availability.nearestSlots(withAna, november(13, 15, 30)),
      );
      expect(nearest, isNot(contains(november(13, 16, 30))));
    });

    test('with no preference, the first of the team who is free attends, '
        'and the appointments of the demonstration take their time', () async {
      final profile = DemoPlaceProfiles.studioBelaFlor;
      final escova = profile.services.firstWhere(
        (service) => service.id == 'bela-flor-escova-modelada',
      );
      final draft = BookingDraft(
        place: profile.place(isFavorite: false),
        lines: [BookingLine(choice: ServiceChoice(service: escova))],
      );

      // Ana Paula, the only one who does it, has a blow-dry at 15:00.
      expect(await friday(draft), [
        november(13, 9),
        november(13, 10, 30),
        november(13, 11),
        november(13, 14),
        november(13, 16, 30),
      ]);

      final outcome = value(
        await booking.book(draft.copyWith(start: november(13, 14))),
      );

      final service = outcome.appointment.services.single;
      expect(service.professionalId, 'pro-ana-paula');
      expect(service.professionalName, isNull);
      expect(await friday(draft), isNot(contains(november(13, 14))));
      final month = value(
        await availability.daysWithSlots(draft, year: 2026, month: 11),
      );
      expect(month.levelOf(november(13)), AvailabilityLevel.available);
    });
  });

  test('a booked time stops being the next free time of who does it', () async {
    final places = DemoPlaceRepository(demo, booked: () => appointments.booked);
    Future<ZonedDateTime?> nextOfAna() async =>
        value(await places.getProfessional('pro-ana-paula')).nextFreeSlot;
    final first = await nextOfAna();
    // Her morning is taken by other clients.
    expect(first, november(11, 16, 30));

    final place = value(await places.getPlace('studio-bela-flor'));
    final escova = value(await places.getServices(place.id))
        .firstWhere((service) => service.id == 'bela-flor-escova-modelada');
    final anaPaula = value(await places.getProfessional('pro-ana-paula'));
    await booking.book(
      BookingDraft(
        place: place,
        lines: [
          BookingLine(
            choice: ServiceChoice(service: escova),
            professional: anaPaula,
          ),
        ],
        start: first,
      ),
    );

    expect(await nextOfAna(), isNot(first));
    expect(await nextOfAna(), november(12, 9));
  });

  group('waitlist', () {
    test('puts her on the list of each day, and Agendamentos shows '
        'it', () async {
      final before = value(await appointments.upcoming()).waitlist.length;

      final result = await booking.joinWaitlist(
        WaitlistRequest(
          draft: free,
          days: [november(16, 10), november(14)],
          periods: const [DayPart.evening, DayPart.morning],
        ),
      );

      expect(result, isA<Success<void>>());
      final waitlist = value(await appointments.upcoming()).waitlist;
      expect(waitlist, hasLength(before + 2));
      final added = waitlist.sublist(before);
      expect(
        [for (final item in added) item.day],
        [november(14), november(16)],
      );
      expect(added.first.placeName, belaFlor.name);
      expect(added.first.serviceName, 'Escova modelada e Manicure em gel');
      expect(added.first.periods, const [DayPart.morning, DayPart.evening]);
      expect(added.first.id, isNot(added.last.id));
    });

    test('keeps who she waits for, when she chose', () async {
      final before = value(await appointments.upcoming()).waitlist.length;

      await booking.joinWaitlist(
        WaitlistRequest(
          draft: free.copyWith(
            lines: [
              for (final line in free.lines) line.copyWith(professional: ana),
            ],
          ),
          days: [november(16)],
          periods: const [DayPart.morning],
        ),
      );
      await booking.joinWaitlist(
        WaitlistRequest(
          draft: free,
          days: [november(17)],
          periods: const [DayPart.morning],
        ),
      );

      final added = value(await appointments.upcoming()).waitlist
          .sublist(before);
      expect(added.first.professionalName, ana.name);
      expect(added.last.professionalName, isNull);
    });

    test('refuses with no day or no part of the day', () async {
      for (final request in [
        WaitlistRequest(
          draft: free,
          days: const [],
          periods: const [DayPart.morning],
        ),
        WaitlistRequest(draft: free, days: [november(14)], periods: const []),
      ]) {
        expect(
          failureOf(await booking.joinWaitlist(request)),
          isA<ValidationFailure>(),
        );
      }
    });
  });
}

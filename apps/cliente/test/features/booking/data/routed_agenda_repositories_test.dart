import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/data/repositories/routed_agenda_repositories.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/flow_d_fixtures.dart';
import '../../../helpers/flow_e_fixtures.dart';

class _Availability extends Mock implements AvailabilityRepository;

class _Booking extends Mock implements BookingRepository;

/// Each draft on the agenda of its salon (spec 005): a real salon never on
/// the demonstration agenda, nor a demonstration one on the database.
void main() {
  const realId = '7d3b5f0e-1c2a-4b6d-9e8f-0a1b2c3d4e5f';
  final real = fridayDraft.copyWith(
    place: fridayDraft.place.copyWith(id: realId),
  );
  final demo = fridayDraft;
  final outcome = BookingOutcome(appointment: appointmentAt(november(13, 15)));

  late _Availability realAvailability;
  late _Availability demoAvailability;
  late _Booking realBooking;
  late _Booking demoBooking;

  setUp(() {
    registerFallbackValue(demo);
    registerFallbackValue(november(13));
    registerFallbackValue(
      WaitlistRequest(draft: demo, days: const [], periods: const []),
    );
    realAvailability = _Availability();
    demoAvailability = _Availability();
    realBooking = _Booking();
    demoBooking = _Booking();
    for (final repository in [realAvailability, demoAvailability]) {
      when(() => repository.slots(any(), any()))
          .thenAnswer((_) async => const Success([]));
      when(
        () => repository.nearestSlots(any(), any(), limit: any(named: 'limit')),
      ).thenAnswer((_) async => const Success([]));
      when(
        () => repository.daysWithSlots(
          any(),
          year: any(named: 'year'),
          month: any(named: 'month'),
        ),
      ).thenAnswer((_) async => Success(novemberMonth));
    }
    for (final repository in [realBooking, demoBooking]) {
      when(() => repository.book(any()))
          .thenAnswer((_) async => Success(outcome));
      when(() => repository.joinWaitlist(any()))
          .thenAnswer((_) async => const Success(null));
    }
  });

  test('tells a real salon by the UUID of the catalog', () {
    expect(isRealPlace(real), isTrue);
    expect(isRealPlace(demo), isFalse);
  });

  test('the free times go to the agenda of the salon', () async {
    final routed = RoutedAvailabilityRepository(
      real: realAvailability,
      demo: demoAvailability,
    );

    await routed.daysWithSlots(real, year: 2026, month: 11);
    await routed.slots(real, november(13));
    await routed.nearestSlots(real, november(13, 15));
    await routed.slots(demo, november(13));

    verify(() => realAvailability.daysWithSlots(real, year: 2026, month: 11))
        .called(1);
    verify(() => realAvailability.slots(real, november(13))).called(1);
    verify(() => realAvailability.nearestSlots(real, november(13, 15)))
        .called(1);
    verify(() => demoAvailability.slots(demo, november(13))).called(1);
    verifyNever(() => demoAvailability.slots(real, any()));
    verifyNever(() => realAvailability.slots(demo, any()));
  });

  test('booking and the waitlist go to the agenda of the salon', () async {
    final routed = RoutedBookingRepository(
      real: realBooking,
      demo: demoBooking,
    );
    final realRequest = WaitlistRequest(
      draft: real,
      days: [november(14)],
      periods: const [DayPart.morning],
    );

    await routed.book(real);
    await routed.joinWaitlist(realRequest);
    await routed.book(demo);

    verify(() => realBooking.book(real)).called(1);
    verify(() => realBooking.joinWaitlist(realRequest)).called(1);
    verify(() => demoBooking.book(demo)).called(1);
    verifyNever(() => demoBooking.book(real));
    verifyNever(() => demoBooking.joinWaitlist(any()));
  });

  test('without the real agenda a real salon is refused', () async {
    const closed = ClosedAgendaRepository();
    final results = <Result<Object?>>[
      await closed.daysWithSlots(real, year: 2026, month: 11),
      await closed.slots(real, november(13)),
      await closed.nearestSlots(real, november(13, 15)),
      await closed.book(real),
      await closed.joinWaitlist(
        WaitlistRequest(
          draft: real,
          days: [november(14)],
          periods: const [DayPart.morning],
        ),
      ),
    ];

    for (final result in results) {
      expect(
        (result.failureOrNull! as ConflictFailure).code,
        ConflictCodes.establishmentUnavailable,
      );
    }
  });
}

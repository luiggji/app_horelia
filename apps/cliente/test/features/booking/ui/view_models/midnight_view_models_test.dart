import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';

class _Places extends Mock implements PlaceRepository;

class _Availability extends Mock implements AvailabilityRepository;

class _Booking extends Mock implements BookingRepository;

/// Midnight of the place (005 T149, rule 7 and rule 15): Friday 30/04/2027,
/// the last day of April, at 23:50 in São Paulo is already Saturday, 1 May,
/// in UTC; and 00:10 of that Saturday. The clock and the links only give
/// instants in UTC and every day here is read in the zone of the place, so
/// the zone of the phone never counts: the file passes the same with
/// `TZ=Pacific/Kiritimati` (UTC+14) and `TZ=America/Los_Angeles`.
void main() {
  final zone = belaFlor.timeZone;
  final lateFriday = DateTime.utc(2027, 5, 1, 2, 50);
  final earlySaturday = DateTime.utc(2027, 5, 1, 3, 10);
  final friday = ZonedDateTime.local(zone, 2027, 4, 30);
  final saturday = ZonedDateTime.local(zone, 2027, 5, 1);

  MonthAvailability monthOf(int month) {
    final days = DateTime.utc(2027, month + 1, 0).day;
    return MonthAvailability(
      year: 2027,
      month: month,
      today: ZonedDateTime.fromUtc(lateFriday, zone).startOfDay(),
      hasPrevious: false,
      hasNext: true,
      days: [
        for (var day = 1; day <= days; day++)
          DayAvailability(
            day: ZonedDateTime.local(zone, 2027, month, day),
            level: AvailabilityLevel.available,
          ),
      ],
    );
  }

  late _Places places;
  late _Availability availability;
  late _Booking booking;

  setUp(() {
    registerFallbackValue(bookingDraft());
    registerFallbackValue(friday);
    places = _Places();
    availability = _Availability();
    booking = _Booking();
    when(() => places.getPlace(belaFlor.slug))
        .thenAnswer((_) async => Success(belaFlor));
    when(() => places.getServices(belaFlor.id))
        .thenAnswer((_) async => const Success(studioServices));
    when(() => places.getTeam(belaFlor.id))
        .thenAnswer((_) async => Success(bookingTeam));
    for (final month in [4, 5]) {
      when(() => availability.daysWithSlots(any(), year: 2027, month: month))
          .thenAnswer((_) async => Success(monthOf(month)));
    }
    when(() => availability.slots(any(), friday)).thenAnswer(
      (_) async => Success([ZonedDateTime.local(zone, 2027, 4, 30, 18)]),
    );
    when(() => availability.slots(any(), saturday)).thenAnswer(
      (_) async => Success([ZonedDateTime.local(zone, 2027, 5, 1, 9)]),
    );
  });

  group('booking (CLI-31)', () {
    // The link chose who does the only service: it goes straight to the
    // calendar, which opens on the current month of the place.
    Future<BookingReady> open(DateTime nowUtc, {DateTime? dayUtc}) async {
      final viewModel = BookingViewModel(
        places,
        availability,
        booking,
        FixedClock(nowUtc),
        slug: belaFlor.slug,
        serviceCodes: const ['escova'],
        professionalId: 'ana',
        dayUtc: dayUtc,
      );
      addTearDown(viewModel.close);
      await viewModel.load();
      return viewModel.state as BookingReady;
    }

    test('at 23:50 of Friday, 30 April, the calendar opens on April', () async {
      final state = await open(lateFriday);

      expect((state.month!.year, state.month!.month), (2027, 4));
      expect(state.nowUtc, lateFriday);
      verifyNever(
        () => availability.daysWithSlots(any(), year: 2027, month: 5),
      );
    });

    test('at 00:10 of Saturday, 1 May, the calendar opens on May', () async {
      final state = await open(earlySaturday);

      expect((state.month!.year, state.month!.month), (2027, 5));
      verifyNever(
        () => availability.daysWithSlots(any(), year: 2027, month: 4),
      );
    });

    test('a link at 23:50 of Friday opens Friday, with its times', () async {
      final state = await open(
        DateTime.utc(2027, 4, 20, 13),
        dayUtc: lateFriday,
      );

      expect((state.month!.year, state.month!.month), (2027, 4));
      expect(state.day, friday);
      expect(state.slots, [ZonedDateTime.local(zone, 2027, 4, 30, 18)]);
    });

    test('a link at 00:10 of Saturday opens Saturday, in May', () async {
      final state = await open(
        DateTime.utc(2027, 4, 20, 13),
        dayUtc: earlySaturday,
      );

      expect((state.month!.year, state.month!.month), (2027, 5));
      expect(state.day, saturday);
      expect(state.slots, [ZonedDateTime.local(zone, 2027, 5, 1, 9)]);
    });
  });

  group('waitlist (CLI-36)', () {
    Future<WaitlistReady> open(DateTime dayUtc) async {
      final viewModel = WaitlistViewModel(
        places,
        availability,
        booking,
        slug: belaFlor.slug,
        serviceCodes: const ['escova', 'manicure'],
        dayUtc: dayUtc,
      );
      addTearDown(viewModel.close);
      await viewModel.load();
      return viewModel.state as WaitlistReady;
    }

    test('"Quero a vaga" at 23:50 of Friday marks Friday, in April', () async {
      final state = await open(lateFriday);

      expect(state.days, [friday]);
      expect(state.dayOptions, [
        ZonedDateTime.local(zone, 2027, 4, 29),
        friday,
      ]);
      verifyNever(
        () => availability.daysWithSlots(any(), year: 2027, month: 5),
      );
    });

    test(
      '"Quero a vaga" at 00:10 of Saturday marks Saturday, in May',
      () async {
        final state = await open(earlySaturday);

        expect(state.days, [saturday]);
        expect(state.dayOptions, [
          saturday,
          ZonedDateTime.local(zone, 2027, 5, 2),
          ZonedDateTime.local(zone, 2027, 5, 3),
        ]);
      },
    );
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

class _MockAuth extends Mock implements AuthRepository;

/// Midnight of the place (005 T149, rule 7 and rule 15): Friday 30/04/2027,
/// the last day of April, at 23:50 in São Paulo is already Saturday, 1 May,
/// in UTC; and 00:10 of that Saturday. The clock only gives instants in UTC
/// and every day here is read in the zone of the place, so the zone of the
/// phone never counts: the file passes the same with `TZ=Asia/Tokyo` or
/// `TZ=Pacific/Kiritimati` (UTC+14, already Saturday afternoon there) and
/// `TZ=America/Los_Angeles` (still Friday evening there).
void main() {
  final lateFriday = FixedClock(DateTime.utc(2027, 5, 1, 2, 50));
  final earlySaturday = FixedClock(DateTime.utc(2027, 5, 1, 3, 10));

  test('the two clocks are on either side of midnight of the place', () {
    final friday = ZonedDateTime.fromUtc(lateFriday.nowUtc(), zone);
    final saturday = ZonedDateTime.fromUtc(earlySaturday.nowUtc(), zone);

    expect(lateFriday.nowUtc().day, 1, reason: 'already Saturday in UTC');
    expect(
      (friday.weekday, friday.day, friday.hour),
      (DateTime.friday, 30, 23),
    );
    expect(
      (saturday.weekday, saturday.day, saturday.hour),
      (DateTime.saturday, 1, 0),
    );
  });

  // Saturday at 09:00; the notice to cancel and to move it freely ends at
  // midnight of the place, as Friday becomes Saturday.
  final saturdayMorning =
      appointmentAt(
        ZonedDateTime.local(zone, 2027, 5, 1, 9),
        id: 'saturday-morning',
      ).copyWith(
        freeCancelUntil: ZonedDateTime.local(zone, 2027, 5, 1),
        cancelNoticeHours: 9,
      );

  MonthAvailability monthOf(int month) {
    final days = DateTime.utc(2027, month + 1, 0).day;
    return MonthAvailability(
      year: 2027,
      month: month,
      today: ZonedDateTime.local(zone, 2027, 4, 30),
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

  late _MockAppointments appointments;
  late StreamController<void> changes;

  setUp(() {
    appointments = _MockAppointments();
    changes = StreamController<void>.broadcast();
    when(() => appointments.watchChanges()).thenAnswer((_) => changes.stream);
    when(() => appointments.get(saturdayMorning.id))
        .thenAnswer((_) async => Success(saturdayMorning));
    for (final month in [4, 5]) {
      when(
        () => appointments.rescheduleDays(
          saturdayMorning.id,
          year: 2027,
          month: month,
        ),
      ).thenAnswer((_) async => Success(monthOf(month)));
    }
  });

  tearDown(() => changes.close());

  group('detail (CLI-41)', () {
    Future<AppointmentDetailSuccess> load(
      Clock clock, [
      Appointment? appointment,
    ]) async {
      if (appointment != null) {
        when(() => appointments.get(saturdayMorning.id))
            .thenAnswer((_) async => Success(appointment));
      }
      final viewModel = AppointmentDetailViewModel(
        appointments,
        clock,
        saturdayMorning.id,
      );
      addTearDown(viewModel.close);
      await viewModel.load();
      return viewModel.state as AppointmentDetailSuccess;
    }

    test('at 23:50 of Friday there is still the notice to cancel', () async {
      final state = await load(lateFriday);

      expect(state.withinNotice, isTrue);
      expect(state.canReschedule, isTrue);
      expect(state.canAddToCalendar, isTrue);
    });

    test('at 00:10 of Saturday the notice is over, even with the phone '
        'still on Friday', () async {
      final state = await load(earlySaturday);

      expect(state.withinNotice, isFalse);
      // Once after the notice is still there.
      expect(state.canReschedule, isTrue);
      expect(state.canAddToCalendar, isTrue);
    });

    test('at 00:10 of Saturday, with the late move used, only cancelling '
        'is left', () async {
      final used = saturdayMorning.copyWith(lateRescheduleAvailable: false);

      final friday = await load(lateFriday, used);
      final saturday = await load(earlySaturday, used);

      expect(friday.canReschedule, isTrue);
      expect(saturday.canReschedule, isFalse);
    });

    test('one at 23:55 of Friday can go to the calendar at 23:50, and not '
        'once it started', () async {
      final lateNight = appointmentAt(
        ZonedDateTime.local(zone, 2027, 4, 30, 23, 55),
        id: saturdayMorning.id,
      );

      final before = await load(lateFriday, lateNight);
      final after = await load(earlySaturday, lateNight);

      expect(before.canAddToCalendar, isTrue);
      expect(after.canAddToCalendar, isFalse);
    });
  });

  group('cancel (CLI-42)', () {
    Future<CancelSuccess> load(Clock clock) async {
      final viewModel = CancelViewModel(
        appointments,
        clock,
        saturdayMorning.id,
      );
      addTearDown(viewModel.close);
      await viewModel.load();
      return viewModel.state as CancelSuccess;
    }

    test('at 23:50 of Friday it cancels within the notice', () async {
      final state = await load(lateFriday);

      expect(state.late, isFalse);
      expect(state.canReschedule, isTrue);
    });

    test('at 00:10 of Saturday it warns that the notice is over', () async {
      final state = await load(earlySaturday);

      expect(state.late, isTrue);
    });
  });

  group('reschedule (CLI-43)', () {
    Future<RescheduleSuccess> load(Clock clock) async {
      final viewModel = RescheduleViewModel(
        appointments,
        clock,
        saturdayMorning.id,
      );
      addTearDown(viewModel.close);
      await viewModel.load();
      return viewModel.state as RescheduleSuccess;
    }

    test('at 23:50 of Friday, 30 April, the calendar opens on April and '
        'the move is free', () async {
      final state = await load(lateFriday);

      expect((state.month.year, state.month.month), (2027, 4));
      expect(state.late, isFalse);
      verify(
        () => appointments.rescheduleDays(
          saturdayMorning.id,
          year: 2027,
          month: 4,
        ),
      ).called(1);
      verifyNever(
        () => appointments.rescheduleDays(
          saturdayMorning.id,
          year: 2027,
          month: 5,
        ),
      );
    });

    test('at 00:10 of Saturday, 1 May, the calendar opens on May and it is '
        'the one late move', () async {
      final state = await load(earlySaturday);

      expect((state.month.year, state.month.month), (2027, 5));
      expect(state.late, isTrue);
    });
  });

  group('Agendamentos (CLI-40)', () {
    // What is still to come and what is over is decided by the back end
    // (rule 17): the list shows its answer as it is, with the day of the
    // place, and never moves an appointment by the day of the phone.
    test('one at 23:50 of Friday stays in Próximos, on Friday', () async {
      final lateNight = appointmentAt(
        ZonedDateTime.local(zone, 2027, 4, 30, 23, 50),
        id: 'late-night',
      );
      final auth = _MockAuth();
      when(auth.watchSession)
          .thenAnswer((_) => const Stream<AuthSession>.empty());
      when(() => appointments.upcoming()).thenAnswer(
        (_) async => Success(UpcomingAppointments(appointments: [lateNight])),
      );
      final viewModel = AppointmentsViewModel(appointments, auth);
      addTearDown(viewModel.close);

      await viewModel.load();

      final state = viewModel.state as AppointmentsSuccess;
      final shown = state.upcoming.appointments.single;
      expect(shown, lateNight);
      expect((shown.start.weekday, shown.start.day), (DateTime.friday, 30));
      expect(shown.start.utc, DateTime.utc(2027, 5, 1, 2, 50));
    });
  });
}

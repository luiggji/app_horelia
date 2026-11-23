import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';

import '../../../helpers/flow_e_fixtures.dart';

void main() {
  group('Appointment', () {
    test('is upcoming until it is done or cancelled', () {
      for (final status in AppointmentStatus.values) {
        final appointment = friday.copyWith(status: status);
        expect(
          appointment.isUpcoming,
          status != AppointmentStatus.completed &&
              status != AppointmentStatus.cancelledByClient,
          reason: status.name,
        );
      }
    });

    test('asks for her presence only when confirmed and the place asked', () {
      expect(friday.asksAttendance, isTrue);
      expect(
        friday.copyWith(attendanceRequested: false).asksAttendance,
        isFalse,
      );
      expect(
        friday
            .copyWith(status: AppointmentStatus.attendanceConfirmed)
            .asksAttendance,
        isFalse,
      );
      expect(
        friday.copyWith(status: AppointmentStatus.pending).asksAttendance,
        isFalse,
      );
    });

    test('can be reviewed once, after the visit', () {
      expect(done.canReview, isTrue);
      expect(rated.canReview, isFalse);
      expect(friday.canReview, isFalse);
      expect(cancelled.canReview, isFalse);
    });

    test('is within the notice until the deadline of the place', () {
      final deadline = friday.freeCancelUntil.utc;

      expect(
        friday.isWithinNotice(deadline.subtract(const Duration(seconds: 1))),
        isTrue,
      );
      expect(friday.isWithinNotice(deadline), isFalse);
      expect(today.isWithinNotice(wednesday.nowUtc()), isFalse);
    });

    test('knows how long it takes, its services and who attends', () {
      expect(friday.durationMinutes, 120);
      expect(friday.serviceNames, ['Escova modelada', 'Manicure em gel']);
      expect(friday.professionalNames, ['Ana Paula', 'Bianca']);

      final same = friday.copyWith(
        services: [
          friday.services.first,
          friday.services.last.copyWith(professionalName: 'Ana Paula'),
          friday.services.last.copyWith(professionalName: null),
        ],
      );
      expect(same.professionalNames, ['Ana Paula']);
    });
  });

  test('a reminder says how long before the start it comes', () {
    expect(ReminderLead.hours24.before, const Duration(hours: 24));
    expect(ReminderLead.minutes30.before, const Duration(minutes: 30));
    expect(ReminderLead.values, hasLength(4));
  });

  test('the part of the day of a time', () {
    expect(DayPart.of(november(16, 9)), DayPart.morning);
    expect(DayPart.of(november(16, 11, 59)), DayPart.morning);
    expect(DayPart.of(november(16, 12)), DayPart.afternoon);
    expect(DayPart.of(november(16, 17, 30)), DayPart.afternoon);
    expect(DayPart.of(november(16, 18)), DayPart.evening);
  });

  test('a month says how free each of its days is', () {
    expect(novemberMonth.levelOf(november(12)), AvailabilityLevel.available);
    expect(novemberMonth.levelOf(november(14)), AvailabilityLevel.full);
    expect(novemberMonth.levelOf(november(15)), AvailabilityLevel.closed);
    // A day of another month.
    expect(
      novemberMonth.levelOf(decemberMonth.days.first.day),
      AvailabilityLevel.closed,
    );
  });

  test('nothing to come is empty only without appointments and waitlist', () {
    expect(const UpcomingAppointments().isEmpty, isTrue);
    expect(upcomingList.isEmpty, isFalse);
    expect(UpcomingAppointments(waitlist: [saturday]).isEmpty, isFalse);
    expect(UpcomingAppointments(appointments: [friday]).isEmpty, isFalse);
  });
}

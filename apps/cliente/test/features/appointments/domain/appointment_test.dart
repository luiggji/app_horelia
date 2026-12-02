import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';

import '../../../helpers/flow_e_fixtures.dart';

void main() {
  group('Appointment', () {
    test('is upcoming until it is done or cancelled', () {
      for (final status in AppointmentStatus.values) {
        final appointment = friday.copyWith(status: status);
        expect(
          appointment.isUpcoming,
          status == AppointmentStatus.confirmed ||
              status == AppointmentStatus.attendanceConfirmed,
          reason: status.name,
        );
      }
    });

    test('is cancelled by her or by the place', () {
      for (final status in AppointmentStatus.values) {
        expect(
          friday.copyWith(status: status).isCancelled,
          status == AppointmentStatus.cancelledByClient ||
              status == AppointmentStatus.cancelledByEstablishment,
          reason: status.name,
        );
      }
    });

    test('a place that no longer takes bookings cannot receive it later', () {
      final now = wednesday.nowUtc();
      final suspended = friday.copyWith(placeAcceptsBookings: false);

      expect(friday.placeAcceptsBookings, isTrue);
      expect(suspended.canReschedule(now), isFalse);
      expect(suspended.isUpcoming, isTrue);
    });

    test('what is over waiting for the place is not to come', () {
      for (final status in [
        AppointmentStatus.awaitingClose,
        AppointmentStatus.noShow,
        AppointmentStatus.cancelledByEstablishment,
      ]) {
        final appointment = friday.copyWith(status: status);
        expect(appointment.canReschedule(wednesday.nowUtc()), isFalse);
        expect(appointment.asksAttendance, isFalse);
        expect(appointment.canReview, isFalse);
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
    });

    test('can be reviewed only when the back end says so (rule 17)', () {
      expect(done.canReview, isTrue);
      expect(rated.canReview, isFalse);
      expect(rated.review!.status, MyReviewStatus.published);
      // Not decided here: a visit with no word from the back end cannot.
      expect(friday.canReview, isFalse);
      expect(cancelled.canReview, isFalse);
      expect(done.copyWith(canReview: false).canReview, isFalse);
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

    test('moves freely within the notice and once after it', () {
      final now = wednesday.nowUtc();
      final used = today.copyWith(lateRescheduleAvailable: false);

      expect(friday.canReschedule(now), isTrue);
      expect(
        friday.copyWith(lateRescheduleAvailable: false).canReschedule(now),
        isTrue,
      );
      expect(today.canReschedule(now), isTrue);
      expect(used.canReschedule(now), isFalse);
      expect(
        today
            .copyWith(status: AppointmentStatus.cancelledByClient)
            .canReschedule(now),
        isFalse,
      );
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

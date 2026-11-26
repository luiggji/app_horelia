import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_availability.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [BookingRepository] of the demonstration (spec 002, FR-005). It plays the
/// part of the agenda, so the rules are here: only a signed in client books
/// and the time has to be free still (and far enough ahead) for whoever
/// attends. With a free time the appointment is confirmed at once and takes
/// her agenda; with no preference, the first of the team free for it. What
/// it books goes to the same memory Agendamentos and the free times read,
/// so it shows up there and the time is no longer offered.
class DemoBookingRepository implements BookingRepository {
  DemoBookingRepository(this._demo, this._appointments, this._notifications);

  final DemoController _demo;
  final DemoAppointmentsRepository _appointments;
  final NotificationsRepository _notifications;

  DateTime get _now => _demo.clock.nowUtc();

  @override
  Future<Result<BookingOutcome>> book(BookingDraft draft) async {
    final start = draft.start;
    if (start == null || draft.lines.isEmpty) {
      return const Failure(
        ValidationFailure(field: 'start', reason: ValidationReason.required),
      );
    }
    final waited = await _demo.respondBooking(() {});
    if (waited case Failure(:final failure)) return Failure(failure);
    if (_demo.session.value != DemoSession.signedIn) {
      return const Failure(UnauthenticatedFailure());
    }
    // Someone took the time, or it is too close now.
    final open = DemoAvailability.slots(start.startOfDay(), _now);
    final attends = DemoAvailabilityRepository.assign(
      draft,
      _appointments.booked,
      nowUtc: _now,
    );
    if (!open.contains(start) || attends == null) {
      return const Failure(
        ConflictFailure(code: ConflictCodes.slotUnavailable),
      );
    }
    final place = draft.place;
    final noticeHours =
        place.freeCancelHours ?? DemoAppointments.cancelNoticeHours;
    final starts = draft.lineStarts;
    final appointment = Appointment(
      id: _appointments.newId('appointment-agendado'),
      place: AppointmentPlace(
        id: place.id,
        slug: place.slug,
        name: place.name,
        initials: place.identity.initials,
        accentColor: place.identity.accentColor,
        addressLine: [
          ?place.address.street,
          place.address.neighborhood,
        ].join(' · '),
        logoRef: place.identity.logoRef,
        whatsapp: place.whatsapp,
      ),
      services: [
        for (final (index, line) in draft.lines.indexed)
          AppointmentService(
            name: line.choice.service.name,
            start: starts[index],
            durationMinutes: line.choice.durationMinutes,
            price: line.choice.price,
            professionalName: line.professional?.name,
            professionalId: attends[index],
          ),
      ],
      start: start,
      end: start.add(Duration(minutes: draft.totalMinutes)),
      status: AppointmentStatus.confirmed,
      freeCancelUntil: start.add(Duration(hours: -noticeHours)),
      cancelNoticeHours: noticeHours,
      total: draft.total,
      reminder: await _reminderLead(),
    );
    _appointments.addBooked(appointment);
    return Success(BookingOutcome(appointment: appointment));
  }

  @override
  Future<Result<void>> joinWaitlist(WaitlistRequest request) async {
    if (request.days.isEmpty || request.periods.isEmpty) {
      return const Failure(
        ValidationFailure(field: 'days', reason: ValidationReason.required),
      );
    }
    final waited = await _demo.respond(() {});
    if (waited case Failure(:final failure)) return Failure(failure);
    if (_demo.session.value != DemoSession.signedIn) {
      return const Failure(UnauthenticatedFailure());
    }
    final draft = request.draft;
    final days = [...request.days]..sort((a, b) => a.compareTo(b));
    // The professional she chose for every service, if she chose one.
    final chosen = {for (final line in draft.lines) line.professional?.name};
    _appointments.addWaitlist([
      for (final day in days)
        WaitlistItem(
          id: _appointments.newId('waitlist'),
          placeName: draft.place.name,
          serviceName: [
            for (final line in draft.lines) line.choice.service.name,
          ].join(' e '),
          day: day.startOfDay(),
          periods: [
            for (final period in DayPart.values)
              if (request.periods.contains(period)) period,
          ],
          professionalName: chosen.length == 1 ? chosen.single : null,
        ),
    ]);
    return const Success(null);
  }

  /// When she asked to be reminded (CLI-62); a day before when that cannot
  /// be read.
  Future<ReminderLead> _reminderLead() async =>
      switch (await _notifications.preferences()) {
        Success(:final value) => value.reminderLead,
        Failure() => ReminderLead.hours24,
      };
}

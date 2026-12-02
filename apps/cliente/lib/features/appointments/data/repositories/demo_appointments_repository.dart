import 'dart:async';

import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

/// [AppointmentsRepository] of the demonstration: the appointments of the V2
/// screens, changed only in memory (spec 002, FR-005). It plays the part of
/// the back end, so the rules are here and not in the screens: the notice to
/// cancel, which status allows what, and where a rescheduled appointment
/// lands. What is still to come takes the agenda of whoever attends
/// ([DemoAvailability]): cancelling gives the time back and rescheduling
/// swaps the old time for the new one. The "empty" scenario brings no
/// appointment.
class DemoAppointmentsRepository implements AppointmentsRepository {
  DemoAppointmentsRepository(this._demo);

  final DemoController _demo;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  DateTime get _now => _demo.clock.nowUtc();

  /// Closes the stream of changes.
  Future<void> dispose() => _changes.close();

  @override
  Stream<void> watchChanges() => _changes.stream;

  DemoAppointments get _data =>
      _demo.memory(() => DemoAppointments(_demo.clock.nowUtc()));

  int _created = 0;

  /// Every appointment in memory, as the agenda of the places sees them:
  /// what is still to come takes the time of whoever attends.
  List<Appointment> get booked => List.unmodifiable(_data.appointments);

  /// An id for what the demonstration creates, such as a booking.
  String newId(String prefix) => '$prefix-${++_created}';

  /// Keeps an appointment the demonstration booking created (flow D) and
  /// tells the screens.
  void addBooked(Appointment appointment) {
    _data.appointments.add(appointment);
    _changes.add(null);
  }

  /// Keeps the days the client joined the waitlist for (CLI-36) and tells
  /// the screens.
  void addWaitlist(Iterable<WaitlistItem> items) {
    _data.waitlist.addAll(items);
    _changes.add(null);
  }

  /// Shows on [id] the review the demonstration just kept or deleted
  /// (spec 007): its [rating], or none, and tells the screens.
  void applyReview(String id, {required int? rating}) {
    final list = _data.appointments;
    final index = list.indexWhere((item) => item.id == id);
    if (index < 0) return;
    list[index] = list[index].copyWith(rating: rating);
    _changes.add(null);
  }

  @override
  Future<Result<UpcomingAppointments>> upcoming() => _answer((data) {
    if (_demo.scenario.value == DemoScenario.empty) {
      return const Success(UpcomingAppointments());
    }
    return Success(
      UpcomingAppointments(
        appointments: [
          for (final appointment in data.appointments)
            if (appointment.isUpcoming) appointment,
        ]..sort((a, b) => a.start.compareTo(b.start)),
        waitlist: List.of(data.waitlist),
      ),
    );
  });

  @override
  Future<Result<List<Appointment>>> past() => _answer((data) {
    if (_demo.scenario.value == DemoScenario.empty) {
      return const Success([]);
    }
    return Success(
      [
        for (final appointment in data.appointments)
          if (!appointment.isUpcoming) appointment,
      ]..sort((a, b) => b.start.compareTo(a.start)),
    );
  });

  @override
  Future<Result<Appointment>> get(String id) =>
      _withAppointment(id, Success.new);

  @override
  Future<Result<Appointment>> confirmAttendance(String id) =>
      _withAppointment(id, (appointment) {
        return switch (appointment.status) {
          AppointmentStatus.attendanceConfirmed => Success(appointment),
          AppointmentStatus.confirmed => _save(
            appointment.copyWith(status: AppointmentStatus.attendanceConfirmed),
          ),
          _ => _invalidStatus,
        };
      });

  @override
  Future<Result<Appointment>> cancel(
    String id, {
    CancelReason? reason,
    bool acceptLate = false,
  }) => _withAppointment(id, (appointment) {
    if (!appointment.isUpcoming) return _invalidStatus;
    if (!appointment.isWithinNotice(_now) && !acceptLate) {
      return const Failure(
        ConflictFailure(code: AppointmentConflicts.cancelNoticePassed),
      );
    }
    return _save(
      appointment.copyWith(status: AppointmentStatus.cancelledByClient),
    );
  });

  @override
  Future<Result<MonthAvailability>> rescheduleDays(
    String id, {
    required int year,
    required int month,
  }) => _withMovable(
    id,
    (appointment) => Success(
      DemoAvailability.month(
        appointment.start.zone,
        _now,
        year: year,
        month: month,
        free: (day) => _freeSlots(appointment, day),
      ),
    ),
  );

  @override
  Future<Result<List<ZonedDateTime>>> rescheduleSlots(
    String id,
    ZonedDateTime day,
  ) => _withMovable(id, (appointment) => Success(_freeSlots(appointment, day)));

  @override
  Future<Result<Appointment>> reschedule(
    String id,
    ZonedDateTime start, {
    // The demonstration moves it at once: the screen already told her about
    // the notice before asking.
    bool acceptLate = false,
  }) => _withMovable(id, booking: true, (appointment) {
    if (!_freeSlots(appointment, start).contains(start)) {
      return const Failure(
        ConflictFailure(code: ConflictCodes.slotUnavailable),
      );
    }
    // After the notice she moves it once; the place is told at once.
    final late = !appointment.isWithinNotice(_now);
    final shift = start.utc.difference(appointment.start.utc);
    return _save(
      appointment.copyWith(
        start: start,
        end: appointment.end.add(shift),
        services: [
          for (final service in appointment.services)
            service.copyWith(start: service.start.add(shift)),
        ],
        freeCancelUntil: start.add(
          Duration(hours: -appointment.cancelNoticeHours),
        ),
        // A new time: she confirms her presence again when the place asks.
        status: AppointmentStatus.confirmed,
        attendanceRequested: false,
        lateRescheduleAvailable: appointment.lateRescheduleAvailable && !late,
      ),
    );
  });

  @override
  Future<Result<Appointment>> review(
    String id, {
    required int rating,
    List<ReviewPraise> praises = const [],
    String? text,
    List<String> photoRefs = const [],
  }) => _withAppointment(id, (appointment) {
    if (rating < 1 || rating > 5) {
      return const Failure(
        ValidationFailure(
          field: 'rating',
          reason: ValidationReason.invalidFormat,
        ),
      );
    }
    if (!appointment.canReview) return _invalidStatus;
    return _save(appointment.copyWith(rating: rating));
  });

  @override
  Future<Result<Appointment>> setReminder(String id, ReminderLead lead) =>
      _withUpcoming(
        id,
        (appointment) => _save(appointment.copyWith(reminder: lead)),
      );

  @override
  Future<Result<void>> leaveWaitlist(String itemId) => _answer((data) {
    final before = data.waitlist.length;
    data.waitlist.removeWhere((item) => item.id == itemId);
    if (data.waitlist.length == before) return const Failure(NotFoundFailure());
    _changes.add(null);
    return const Success(null);
  });

  static const Failure<Appointment> _invalidStatus = Failure(
    ConflictFailure(code: AppointmentConflicts.invalidStatus),
  );

  /// The free times of the day of [day] this appointment could move to,
  /// with the same professionals: the agenda as the other appointments
  /// leave it, without the time it already has.
  List<ZonedDateTime> _freeSlots(Appointment appointment, ZonedDateTime day) {
    final start = appointment.start.utc;
    return [
      for (final slot in DemoAvailability.freeSlots(
        day.startOfDay(),
        _now,
        placeId: appointment.place.id,
        seats: [
          for (final service in appointment.services)
            (
              offset: service.start.utc.difference(start),
              minutes: service.durationMinutes,
              professionalIds: [?service.professionalId],
            ),
        ],
        booked: [
          for (final other in _data.appointments)
            if (other.id != appointment.id) other,
        ],
      ))
        if (slot != appointment.start) slot,
    ];
  }

  /// Waits as the scenario says and answers only to a signed in client.
  Future<Result<T>> _answer<T>(
    Result<T> Function(DemoAppointments data) body, {
    bool booking = false,
  }) async {
    final waited = booking
        ? await _demo.respondBooking(() {})
        : await _demo.respond(() {});
    if (waited case Failure(:final failure)) return Failure(failure);
    if (_demo.session.value != DemoSession.signedIn) {
      return const Failure(UnauthenticatedFailure());
    }
    return body(_demo.memory(() => DemoAppointments(_demo.clock.nowUtc())));
  }

  Future<Result<T>> _withAppointment<T>(
    String id,
    Result<T> Function(Appointment appointment) body, {
    bool booking = false,
  }) => _answer(booking: booking, (data) {
    for (final appointment in data.appointments) {
      if (appointment.id == id) return body(appointment);
    }
    return const Failure(NotFoundFailure());
  });

  /// Like [_withAppointment], for what only an appointment still to come
  /// allows.
  Future<Result<T>> _withUpcoming<T>(
    String id,
    Result<T> Function(Appointment appointment) body, {
    bool booking = false,
  }) => _withAppointment(
    id,
    booking: booking,
    (appointment) => appointment.isUpcoming
        ? body(appointment)
        : const Failure(
            ConflictFailure(code: AppointmentConflicts.invalidStatus),
          ),
  );

  /// Like [_withUpcoming], for moving it: after the notice, only while she
  /// has not moved it once already (decision of 23/11/2026).
  Future<Result<T>> _withMovable<T>(
    String id,
    Result<T> Function(Appointment appointment) body, {
    bool booking = false,
  }) => _withUpcoming(
    id,
    booking: booking,
    (appointment) => appointment.canReschedule(_now)
        ? body(appointment)
        : const Failure(
            ConflictFailure(code: AppointmentConflicts.lateRescheduleUsed),
          ),
  );

  /// Keeps [appointment] in memory and tells the screens it changed.
  Result<Appointment> _save(Appointment appointment) {
    final list = _demo
        .memory(() => DemoAppointments(_demo.clock.nowUtc()))
        .appointments;
    list[list.indexWhere((item) => item.id == appointment.id)] = appointment;
    _changes.add(null);
    return Success(appointment);
  }
}

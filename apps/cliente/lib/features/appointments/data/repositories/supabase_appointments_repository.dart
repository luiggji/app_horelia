import 'dart:async';

import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/appointments/data/models/appointment_dto.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/availability_mapper.dart';
import 'package:horelia_cliente/features/booking/data/models/availability_dto.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

/// Listens to the live signals of a private topic (`HoreliaRealtime.watch`).
typedef TopicSignals = Stream<void> Function(String topic);

/// Hands a failure to the session, which ends it when the server refused it
/// (`account_deleted`, a session not valid anymore; spec 003, FR-024):
/// `SupabaseAuthRepository.endIfRefused`. True when it ended.
typedef SessionRefusal = Future<bool> Function(AppFailure failure);

/// [AppointmentsRepository] on the agenda of the database (spec 005,
/// contracts/rpc-cliente.md and contracts/app.md). Every rule (the notice,
/// the status that allows each action, the late move once) is the
/// database's; this asks and reads the answer (flow rule 17).
///
/// [watchChanges] joins three signals: the live topic `client:<id>` of the
/// account (the database says something changed, never what), the app back
/// in the foreground, and what this repository just changed. The topic
/// also signals once when it reconnects (`HoreliaRealtime`).
///
/// A refusal of the server (an account deleted elsewhere) goes to
/// [_onRefused], so the session ends here and the app tells her once
/// (spec 003, FR-024).
class SupabaseAppointmentsRepository implements AppointmentsRepository {
  SupabaseAppointmentsRepository(
    this._agenda, {
    required this._signals,
    required this._resumes,
    this._onRefused = _keepSession,
  });

  final AgendaService _agenda;
  final TopicSignals _signals;
  final Stream<void> Function() _resumes;
  final SessionRefusal _onRefused;

  static Future<bool> _keepSession(AppFailure _) async => false;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// The zone of each appointment read, for the free times of a move, whose
  /// answers bring no zone.
  final Map<String, EstablishmentTimeZone> _zones = {};

  /// The topic of the live signals of [accountId].
  static String topicOf(String accountId) => 'client:$accountId';

  /// Releases the signals of what this repository changed.
  Future<void> dispose() => _changes.close();

  @override
  Stream<void> watchChanges() {
    final subscriptions = <StreamSubscription<void>>[];
    late final StreamController<void> controller;
    controller = StreamController<void>(
      onListen: () {
        void add(void _) => controller.add(null);
        subscriptions
          ..add(_changes.stream.listen(add))
          ..add(_resumes().listen(add));
        final account = _agenda.accountId;
        if (account != null) {
          subscriptions.add(_signals(topicOf(account)).listen(add));
        }
      },
      onCancel: () async {
        final active = [...subscriptions];
        subscriptions.clear();
        await Future.wait([for (final item in active) item.cancel()]);
      },
    );
    return controller.stream;
  }

  @override
  Future<Result<UpcomingAppointments>> upcoming() => _signedIn(
    () => guardAgenda(() async {
      final answer = await _agenda.listMyAppointments('upcoming');
      final upcoming = AppointmentMapper.toUpcoming(
        MyAppointmentsDto.read(answer),
        mediaUrl: _agenda.mediaUrl,
      );
      upcoming.appointments.forEach(_remember);
      return upcoming;
    }),
  );

  @override
  Future<Result<List<Appointment>>> past() => _signedIn(
    () => guardAgenda(() async {
      final answer = await _agenda.listMyAppointments('past');
      return AppointmentMapper.toPast(
        MyAppointmentsDto.read(answer),
        mediaUrl: _agenda.mediaUrl,
      )..forEach(_remember);
    }),
  );

  @override
  Future<Result<Appointment>> get(String id) => _signedIn(
    () => guardAgenda(() async => _read(await _agenda.myAppointment(id))),
  );

  @override
  Future<Result<Appointment>> confirmAttendance(String id) =>
      _act(id, () => _agenda.confirmAttendance(id));

  @override
  Future<Result<Appointment>> cancel(
    String id, {
    CancelReason? reason,
    bool acceptLate = false,
  }) => _act(
    id,
    () => _agenda.cancelAppointment(
      id,
      acceptLate: acceptLate,
      reason: reason == null
          ? null
          : AppointmentMapper.cancelReasonParam(reason),
    ),
  );

  @override
  Future<Result<MonthAvailability>> rescheduleDays(
    String id, {
    required int year,
    required int month,
  }) => _withZone(
    id,
    (zone) => guardAgenda(() async {
      final answer = await _agenda.rescheduleMonth(
        id,
        year: year,
        month: month,
      );
      final dto = AvailabilityMonthDto.read(answer);
      return AvailabilityMapper.toMonth(
        dto,
        AvailabilityMapper.zoneOf(dto.timezone, zone),
      );
    }),
  );

  @override
  Future<Result<List<ZonedDateTime>>> rescheduleSlots(
    String id,
    ZonedDateTime day,
  ) => _withZone(
    id,
    (zone) => guardAgenda(() async {
      final answer = await _agenda.rescheduleSlots(
        id,
        AvailabilityMapper.dateParam(ZonedDateTime.fromUtc(day.utc, zone)),
      );
      final dto = SlotsDto.read(answer);
      return AvailabilityMapper.toSlots(
        dto,
        AvailabilityMapper.zoneOf(dto.timezone, zone),
      );
    }),
  );

  @override
  Future<Result<Appointment>> reschedule(
    String id,
    ZonedDateTime start, {
    bool acceptLate = false,
  }) => _act(
    id,
    () => _agenda.rescheduleAppointment(
      id,
      startsAtUtc: start.utc,
      acceptLate: acceptLate,
    ),
  );

  /// Reviews arrive with their own spec: "Avaliar" says "Em breve" until
  /// then, and nothing is sent (research R21).
  @override
  Future<Result<Appointment>> review(
    String id, {
    required int rating,
    List<ReviewPraise> praises = const [],
    String? text,
    List<String> photoRefs = const [],
  }) async => const Failure(
    ConflictFailure(code: AppointmentConflicts.reviewsUnavailable),
  );

  @override
  Future<Result<Appointment>> setReminder(String id, ReminderLead lead) => _act(
    id,
    () => _agenda.setAppointmentReminder(
      id,
      AppointmentMapper.reminderLeadParam(lead),
    ),
  );

  @override
  Future<Result<void>> leaveWaitlist(String itemId) => _signedIn(() async {
    final result = await guardAgenda(() => _agenda.leaveWaitlist(itemId));
    if (result is Success) _changes.add(null);
    return result.map((_) {});
  });

  /// An action on appointment [id]: on success the screens that show it
  /// load again. The functions answer the appointment as it is after the
  /// action; when an answer is not one, it is read again.
  Future<Result<Appointment>> _act(
    String id,
    Future<Object?> Function() action,
  ) => _signedIn(() async {
    final result = await guardAgenda(() async {
      final answer = await action();
      try {
        return _read(answer);
      } on FormatException {
        return _read(await _agenda.myAppointment(id));
      }
    });
    // A refusal because it is no longer in that situation (the place
    // cancelled it first, it started) also means the screens are stale.
    final stale = switch (result) {
      Success() => true,
      Failure(:final failure) =>
        failure is ConflictFailure &&
            failure.code == AppointmentConflicts.invalidStatus,
    };
    if (stale) _changes.add(null);
    return result;
  });

  Appointment _read(Object? answer) {
    final appointment = AppointmentMapper.toAppointment(
      AppointmentDto.read(answer),
      mediaUrl: _agenda.mediaUrl,
    );
    _remember(appointment);
    return appointment;
  }

  void _remember(Appointment appointment) =>
      _zones[appointment.id] = appointment.start.zone;

  /// Runs [body] with the zone of appointment [id], reading it first when
  /// it was not read yet (a move opened by a link, flow rule 15).
  Future<Result<T>> _withZone<T>(
    String id,
    Future<Result<T>> Function(EstablishmentTimeZone zone) body,
  ) => _signedIn(() async {
    final known = _zones[id];
    if (known != null) return await body(known);
    final read = await get(id);
    return switch (read) {
      Success(:final value) => await body(value.start.zone),
      Failure(:final failure) => Failure(failure),
    };
  });

  /// Without an account, nothing is asked: the screen invites her to sign
  /// in (flow rule 16). A refusal of the server ends the session (FR-024).
  Future<Result<T>> _signedIn<T>(Future<Result<T>> Function() body) async {
    if (_agenda.accountId == null) {
      return const Failure(UnauthenticatedFailure());
    }
    final result = await body();
    if (result case Failure(:final failure)) await _onRefused(failure);
    return result;
  }
}

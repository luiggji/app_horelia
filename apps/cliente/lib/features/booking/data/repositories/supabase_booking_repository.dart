import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/appointments/data/models/appointment_dto.dart';
import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/availability_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/booking_lines_mapper.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/booking/data/services/request_ids.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [BookingRepository] on the agenda of the database (spec 005,
/// contracts/rpc-cliente.md, "Marcar" and "Lista de espera"). The database
/// checks the time, the limit, the overlap and the note, and books once
/// (flow rule 17).
///
/// A booking keeps the id of its request (`p_request_id`, research R6)
/// while the answer is unknown: the first try of a draft makes it, a try
/// again of the same draft after the connection failed sends the same one
/// (so the database answers the appointment it may have already made), and
/// it is dropped once the database answers, with the appointment or with a
/// rule.
class SupabaseBookingRepository implements BookingRepository {
  SupabaseBookingRepository(this._agenda, {this._requestIds = randomRequestId});

  final AgendaService _agenda;
  final RequestIdFactory _requestIds;

  /// The draft whose answer is still unknown, with the id of its request.
  ({BookingDraft draft, String requestId})? _pending;

  @override
  Future<Result<BookingOutcome>> book(BookingDraft draft) async {
    final start = draft.start;
    if (start == null || draft.lines.isEmpty) {
      return const Failure(
        ValidationFailure(field: 'start', reason: ValidationReason.required),
      );
    }
    // A guest is invited to sign in before anything is sent (flow rule 16).
    if (_agenda.accountId == null) {
      return const Failure(UnauthenticatedFailure());
    }
    final pending = _pending;
    final requestId = pending != null && pending.draft == draft
        ? pending.requestId
        : _requestIds();
    _pending = (draft: draft, requestId: requestId);
    final result = await guardAgenda(() async {
      final answer = await _agenda.bookAppointment(
        establishmentId: draft.place.id,
        lines: BookingLinesMapper.toLines(draft),
        startsAtUtc: start.utc,
        requestId: requestId,
        note: draft.note,
      );
      return BookingOutcome(
        appointment: AppointmentMapper.toAppointment(
          AppointmentDto.read(answer),
          mediaUrl: _agenda.mediaUrl,
        ),
      );
    });
    if (!_answerUnknown(result)) _pending = null;
    return switch (result) {
      Failure(:final ConflictFailure failure)
          when failure.code == ConflictCodes.bookingLimitReached =>
        Failure(_withLimit(failure)),
      _ => result,
    };
  }

  /// The limit of the place, from the `detail` of the refusal, as the cause
  /// of the failure; as it came when the detail has no number.
  static ConflictFailure _withLimit(ConflictFailure failure) {
    final cause = failure.cause;
    final detail = cause is PostgrestException ? cause.details : null;
    final digits = RegExp(r'\d+').firstMatch('${detail ?? ''}')?.group(0);
    final count = digits == null ? null : int.tryParse(digits);
    if (count == null || count <= 0) return failure;
    return ConflictFailure(
      code: failure.code,
      cause: BookingLimit(count),
      stackTrace: failure.stackTrace,
    );
  }

  @override
  Future<Result<void>> joinWaitlist(WaitlistRequest request) async {
    if (request.days.isEmpty || request.periods.isEmpty) {
      return const Failure(
        ValidationFailure(field: 'days', reason: ValidationReason.required),
      );
    }
    if (_agenda.accountId == null) {
      return const Failure(UnauthenticatedFailure());
    }
    final draft = request.draft;
    final zone = draft.place.timeZone;
    final dates = <String>{
      for (final day in request.days)
        AvailabilityMapper.dateParam(ZonedDateTime.fromUtc(day.utc, zone)),
    }.toList()..sort();
    return await guardAgenda(() async {
      await _agenda.joinWaitlist(
        establishmentId: draft.place.id,
        lines: BookingLinesMapper.toLines(draft),
        dates: dates,
        periods: [
          for (final part in request.periods)
            AppointmentMapper.dayPartParam(part),
        ],
      );
    });
  }

  /// Whether the database may have booked without the app knowing: the
  /// connection failed, or the answer was not the one of the contract.
  static bool _answerUnknown(Result<BookingOutcome> result) => switch (result) {
    Success() => false,
    Failure(:final failure) =>
      failure is NetworkFailure ||
          failure is ServerFailure ||
          failure is UnexpectedFailure,
  };
}

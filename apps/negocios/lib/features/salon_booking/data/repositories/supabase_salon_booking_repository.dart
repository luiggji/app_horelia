import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/clients/data/repositories/supabase_clients_repository.dart';
import 'package:horelia_negocios/features/salon_booking/data/mappers/salon_booking_mapper.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/salon_booking_service.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SalonBookingRepository] over a [SalonBookingService] (Supabase, or the
/// demonstration), the catalog of spec 009 ([SalonServicesRepository]) and
/// the salons of the account ([EstablishmentsRepository]), through
/// `guardSupabase`.
///
/// Two refusals are answers, not failures: `outside_hours` asks for the
/// confirmation ([BookingNeedsConfirmation]) and `agenda_conflict` brings
/// what is in the way ([BookingConflict]).
class SupabaseSalonBookingRepository implements SalonBookingRepository {
  SupabaseSalonBookingRepository({
    required this._service,
    required this._services,
    required this._establishments,
  });

  final SalonBookingService _service;
  final SalonServicesRepository _services;
  final EstablishmentsRepository _establishments;

  @override
  Future<Result<BookingCatalog>> catalog(String establishmentId) async {
    final salons = await _establishments.list();
    final MyEstablishment? salon;
    switch (salons) {
      case Success(:final value):
        salon = value.byId(establishmentId);
      case Failure(:final failure):
        return Failure(failure);
    }
    if (salon == null) return const Failure(NotFoundFailure());
    final services = await _services.load(establishmentId);
    return switch (services) {
      Success(:final value) => Success(
        BookingCatalog(
          zone: value.zone,
          role: salon.role,
          ownStaffMemberId: salon.staffMemberId,
          services: SalonBookingMapper.services(value),
        ),
      ),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<MonthAvailability>> month(
    String establishmentId,
    List<BookingLine> lines, {
    required int year,
    required int month,
  }) => guardSupabase(
    () async => SalonBookingMapper.month(
      await _service.getAvailabilityMonth(
        establishmentId: establishmentId,
        lines: SalonBookingMapper.lines(lines),
        year: year,
        month: month,
      ),
      year: year,
      month: month,
    ),
  );

  @override
  Future<Result<List<DateTime>>> slots(
    String establishmentId,
    List<BookingLine> lines,
    SalonDate date,
  ) => guardSupabase(
    () async => SalonBookingMapper.slots(
      await _service.getAvailableSlots(
        establishmentId: establishmentId,
        lines: SalonBookingMapper.lines(lines),
        date: date.toIso(),
      ),
    ),
  );

  @override
  Future<Result<List<DateTime>>> nearest(
    String establishmentId,
    List<BookingLine> lines,
    DateTime around,
  ) => guardSupabase(
    () async => SalonBookingMapper.slots(
      await _service.getNearestSlots(
        establishmentId: establishmentId,
        lines: SalonBookingMapper.lines(lines),
        around: around,
      ),
    ),
  );

  @override
  Future<Result<BookingOutcome>> submit(BookingSubmission submission) async {
    final lines = SalonBookingMapper.lines(submission.lines);
    final note = submission.staffNote?.trim();
    final staffNote = note == null || note.isEmpty ? null : note;
    final fitIn = submission.fitIn;
    final result = await guardSupabase(
      () => fitIn == null
          ? _service.bookAppointmentByEstablishment(
              establishmentId: submission.establishmentId,
              clientId: submission.clientId,
              lines: lines,
              startsAt: submission.startsAt!,
              requestId: submission.requestId,
              staffNote: staffNote,
            )
          : _service.fitInAppointment(
              establishmentId: submission.establishmentId,
              clientId: submission.clientId,
              lines: lines,
              localDate: fitIn.date.toIso(),
              localTime: fitIn.time.iso,
              confirmOutsideHours: fitIn.confirmOutsideHours,
              requestId: submission.requestId,
              staffNote: staffNote,
            ),
    );
    return _outcome(result);
  }

  @override
  Future<Result<MonthAvailability>> rescheduleMonth(
    String appointmentId,
    List<RescheduleMove> moves, {
    required int year,
    required int month,
  }) => guardSupabase(
    () async => SalonBookingMapper.month(
      await _service.getSalonRescheduleMonth(
        appointmentId: appointmentId,
        moves: SalonBookingMapper.moves(moves),
        year: year,
        month: month,
      ),
      year: year,
      month: month,
    ),
  );

  @override
  Future<Result<List<DateTime>>> rescheduleSlots(
    String appointmentId,
    List<RescheduleMove> moves,
    SalonDate date,
  ) => guardSupabase(
    () async => SalonBookingMapper.slots(
      await _service.getSalonRescheduleSlots(
        appointmentId: appointmentId,
        moves: SalonBookingMapper.moves(moves),
        date: date.toIso(),
      ),
    ),
  );

  @override
  Future<Result<BookingOutcome>> reschedule(
    RescheduleSubmission submission,
  ) async {
    final fitIn = submission.fitIn;
    final result = await guardSupabase(
      () => _service.rescheduleAppointmentByEstablishment(
        appointmentId: submission.appointmentId,
        moves: SalonBookingMapper.moves(submission.moves),
        startsAt: submission.startsAt,
        localDate: fitIn?.date.toIso(),
        localTime: fitIn?.time.iso,
        confirmOutsideHours: fitIn?.confirmOutsideHours ?? false,
      ),
    );
    if (result case Failure(
      failure: ConflictFailure(
        code: ConflictCodes.invalidAppointmentStatus,
        :final cause,
        :final stackTrace,
      ),
    )) {
      final detail = refusalDetail(cause) ?? _rawDetail(cause);
      return Failure(
        ConflictFailure(
          code: ConflictCodes.invalidAppointmentStatus,
          detail: detail is String ? detail : null,
          cause: cause,
          stackTrace: stackTrace,
        ),
      );
    }
    return _outcome(result);
  }

  /// A plain detail (not JSON), such as the situation of an appointment.
  static Object? _rawDetail(Object? cause) =>
      cause is PostgrestException ? cause.details : null;

  /// The answer of a booking or a reschedule: the detail, the question of
  /// `outside_hours`, what is in the way, or a refusal.
  static Result<BookingOutcome> _outcome(Result<Object?> result) {
    switch (result) {
      case Success(:final value):
        final appointment = SalonAppointmentMapper.fromJson(value);
        return appointment == null
            ? const Failure(UnexpectedFailure())
            : Success(BookingDone(appointment));
      case Failure(
        failure: ConflictFailure(
          code: ConflictCodes.outsideHours,
          :final cause,
        ),
      ):
        return Success(
          BookingNeedsConfirmation(
            SalonBookingMapper.outsideHours(refusalDetail(cause)),
          ),
        );
      case Failure(
        failure: ConflictFailure(
          code: ConflictCodes.agendaConflict,
          :final cause,
        ),
      ):
        return Success(
          BookingConflict(
            SalonAgendaMapper.conflictItems(refusalDetail(cause)),
          ),
        );
      case Failure(
        failure: ConflictFailure(
          code: ConflictCodes.clientOverlap,
          :final cause,
          :final stackTrace,
        ),
      ):
        final startsAt = JsonReader.instant(
          JsonReader.map(refusalDetail(cause))['starts_at'],
        );
        return Failure(
          ConflictFailure(
            code: ConflictCodes.clientOverlap,
            detail: startsAt?.toIso8601String(),
            cause: cause,
            stackTrace: stackTrace,
          ),
        );
      case Failure(:final failure):
        return Failure(failure);
    }
  }
}

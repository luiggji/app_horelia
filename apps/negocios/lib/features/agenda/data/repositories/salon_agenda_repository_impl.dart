import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/services/agenda_signals.dart';
import 'package:horelia_negocios/features/agenda/data/services/salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SalonAgendaRepository] over a [SalonAgendaService] (Supabase, or the
/// demonstration shaped by the same contract) and the live [AgendaSignals].
class SalonAgendaRepositoryImpl implements SalonAgendaRepository {
  SalonAgendaRepositoryImpl({required this._service, required this._signals});

  final SalonAgendaService _service;
  final AgendaSignals _signals;

  @override
  Future<Result<SalonAgenda>> agenda({
    required String establishmentId,
    required SalonDate from,
    required AgendaView view,
    String? staffMemberId,
  }) => guardSupabase(
    () async => SalonAgendaMapper.fromJson(
      await _service.getSalonAgenda(
        establishmentId: establishmentId,
        from: from.toIso(),
        days: view.days,
        staffMemberId: staffMemberId,
      ),
    ),
  );

  @override
  Future<Result<SalonAppointment>> appointment(String appointmentId) async {
    final result = await guardSupabase(
      () async => SalonAppointmentMapper.fromJson(
        await _service.getSalonAppointment(appointmentId),
      ),
    );
    return switch (result) {
      Success(:final SalonAppointment value) => Success(value),
      Success() => const Failure(NotFoundFailure()),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Stream<void> watchChanges(String establishmentId, {String? staffMemberId}) =>
      _signals.watch(
        agendaTopic(establishmentId, staffMemberId: staffMemberId),
      );

  @override
  Future<Result<BlockOutcome>> blockTime({
    required String establishmentId,
    required String staffMemberId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  }) async {
    final result = await guardSupabase(
      () => _service.blockAgendaTime(
        establishmentId: establishmentId,
        staffMemberId: staffMemberId,
        startsAt: startsAt,
        endsAt: endsAt,
        note: note,
      ),
    );
    return switch (result) {
      Success(:final value) => Success(BlockCreated('$value')),
      // `agenda_conflict` is an answer, not a failure: it brings the list
      // of what is in the way, which the sheet shows.
      Failure(
        failure: ConflictFailure(
          code: ConflictCodes.agendaConflict,
          :final cause,
        ),
      ) =>
        Success(BlockConflict(SalonAgendaMapper.conflictItems(_detail(cause)))),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<void>> releaseBlock(String blockId) =>
      guardSupabase(() => _service.releaseAgendaBlock(blockId));

  @override
  Future<Result<void>> cancelBySalon(String appointmentId, String reason) =>
      guardSupabase(
        () => _service.cancelAppointmentByEstablishment(appointmentId, reason),
      );

  @override
  Future<Result<void>> close(String appointmentId, CloseOutcome outcome) =>
      guardSupabase(
        () => _service.closeAppointment(
          appointmentId,
          outcome == CloseOutcome.completed ? 'completed' : 'no_show',
        ),
      );

  /// The `detail` of a refusal: Postgres sends it as text (JSON) or as an
  /// object.
  static Object? _detail(Object? cause) {
    if (cause is! PostgrestException) return null;
    return cause.details;
  }
}

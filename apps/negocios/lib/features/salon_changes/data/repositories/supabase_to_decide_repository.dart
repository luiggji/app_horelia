import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/salon_changes/data/mappers/flagged_appointments_mapper.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/to_decide_service.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/to_decide_repository.dart';

/// [ToDecideRepository] over a [ToDecideService], through `guardSupabase`.
class SupabaseToDecideRepository implements ToDecideRepository {
  SupabaseToDecideRepository(this._service);

  final ToDecideService _service;

  @override
  Future<Result<FlaggedAppointments>> listFlagged(String establishmentId) =>
      guardSupabase(
        () async => FlaggedAppointmentsMapper.fromJson(
          await _service.listFlaggedAppointments(establishmentId),
        ),
      );

  @override
  Future<Result<void>> keep(String appointmentId) =>
      guardSupabase(() => _service.keepFlaggedAppointment(appointmentId));
}

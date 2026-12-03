import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/services/data/mappers/salon_services_mapper.dart';
import 'package:horelia_negocios/features/services/data/models/salon_services_dto.dart';
import 'package:horelia_negocios/features/services/data/services/salon_services_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SalonServicesRepository] over a [SalonServicesService] (Supabase, or
/// the demonstration shaped by the same contract), through
/// `guardSupabase`. A refusal keeps the field it points at (`detail`).
class SupabaseSalonServicesRepository implements SalonServicesRepository {
  SupabaseSalonServicesRepository(this._service);

  final SalonServicesService _service;

  /// Adds the `detail` of the database to a refusal ([ConflictFailure]).
  static Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    final result = await guardSupabase(body);
    if (result case Failure(:final ConflictFailure failure)) {
      final cause = failure.cause;
      final detail = cause is PostgrestException ? cause.details : null;
      if (detail is String && detail.trim().isNotEmpty) {
        return Failure(
          ConflictFailure(
            code: failure.code,
            detail: detail.trim(),
            cause: failure.cause,
            stackTrace: failure.stackTrace,
          ),
        );
      }
    }
    return result;
  }

  @override
  Future<Result<SalonServices>> load(String establishmentId) => _guard(
    () async => SalonServicesMapper.services(
      SalonServicesDto.fromJson(
        await _service.getSalonServices(establishmentId),
      ),
    ),
  );

  @override
  Future<Result<SalonServices>> loadService(
    String establishmentId,
    String serviceId,
  ) async {
    final result = await _guard(
      () async => SalonServicesMapper.services(
        SalonServicesDto.fromJson(
          await _service.getSalonServices(
            establishmentId,
            serviceId: serviceId,
          ),
        ),
      ),
    );
    // Deleted or of another salon: it is not in the answer.
    if (result case Success(:final value) when value.byId(serviceId) == null) {
      return const Failure(NotFoundFailure());
    }
    return result;
  }

  @override
  Future<Result<String>> save(String establishmentId, ServiceDraft draft) =>
      _guard(() async {
        final id = await _service.saveService(
          establishmentId,
          SalonServicesMapper.draft(draft),
        );
        if (id is! String) throw const FormatException('save_service');
        return id;
      });

  @override
  Future<Result<void>> setStatus(String serviceId, ServiceStatus status) =>
      _guard(
        () => _service.setServiceStatus(
          serviceId,
          SalonServicesMapper.statusCode(status),
        ),
      );

  @override
  Future<Result<void>> delete(String serviceId) =>
      _guard(() => _service.setServiceStatus(serviceId, 'deleted'));

  @override
  Future<Result<void>> reorder(
    String establishmentId,
    String nicheId,
    List<String> serviceIds,
  ) => _guard(
    () => _service.reorderServices(establishmentId, nicheId, serviceIds),
  );

  @override
  Future<Result<void>> reorderCategories(
    String establishmentId,
    List<String> nicheIds,
  ) => _guard(() => _service.reorderNiches(establishmentId, nicheIds));

  @override
  Future<Result<void>> setStaff(String serviceId, List<String> staffIds) =>
      _guard(() => _service.setServiceStaff(serviceId, staffIds));

  @override
  Future<Result<List<Niche>>> niches() => _guard(
    () async => SalonServicesMapper.niches(await _service.listNiches()),
  );

  @override
  Future<Result<List<ServiceType>>> serviceTypes(String nicheId) => _guard(
    () async => SalonServicesMapper.serviceTypes(
      await _service.listServiceTypes(nicheId),
    ),
  );

  @override
  Future<Result<List<ServiceStaff>>> team(String establishmentId) => _guard(
    () async =>
        SalonServicesMapper.team(await _service.getSalonTeam(establishmentId)),
  );
}

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';

/// The services of a salon (spec 009, US-090; contracts/rpc.md). Every
/// refusal comes as `ConflictFailure(code, detail)`.
abstract interface class SalonServicesRepository {
  /// The services by category, with `can_edit` (`get_salon_services`).
  Future<Result<SalonServices>> load(String establishmentId);

  /// The salon's services with [serviceId] read whole, for the form. A
  /// service deleted or of another salon: `NotFoundFailure`.
  Future<Result<SalonServices>> loadService(
    String establishmentId,
    String serviceId,
  );

  /// Creates or updates the service (`save_service`); returns its id.
  Future<Result<String>> save(String establishmentId, ServiceDraft draft);

  /// Pauses or reactivates (`set_service_status`).
  Future<Result<void>> setStatus(String serviceId, ServiceStatus status);

  /// Deletes, for good (`set_service_status` with `deleted`).
  Future<Result<void>> delete(String serviceId);

  /// The new order of the services of a niche (`reorder_services`).
  Future<Result<void>> reorder(
    String establishmentId,
    String nicheId,
    List<String> serviceIds,
  );

  /// The new order of the categories (`reorder_niches`).
  Future<Result<void>> reorderCategories(
    String establishmentId,
    List<String> nicheIds,
  );

  /// Who does the service (`set_service_staff`).
  Future<Result<void>> setStaff(String serviceId, List<String> staffIds);

  /// The niches of Horélia, in their order (spec 004, platform data).
  Future<Result<List<Niche>>> niches();

  /// The kinds of service of [nicheId], in their order.
  Future<Result<List<ServiceType>>> serviceTypes(String nicheId);

  /// The professionals of the salon, for "Quem faz" (`get_salon_team`).
  Future<Result<List<ServiceStaff>>> team(String establishmentId);
}

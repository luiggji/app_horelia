import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the service functions (contracts/rpc.md) and the two platform
/// tables of spec 004 (`niches`, `service_types`, readable by any signed-in
/// account). Answers come raw. No rule here.
abstract interface class SalonServicesService {
  Future<Object?> getSalonServices(String establishmentId, {String? serviceId});

  Future<Object?> saveService(
    String establishmentId,
    Map<String, Object?> service,
  );

  Future<void> setServiceStatus(String serviceId, String status);

  Future<void> reorderServices(
    String establishmentId,
    String nicheId,
    List<String> serviceIds,
  );

  Future<void> reorderNiches(String establishmentId, List<String> nicheIds);

  Future<void> setServiceStaff(String serviceId, List<String> staffIds);

  Future<Object?> listNiches();

  Future<Object?> listServiceTypes(String nicheId);

  Future<Object?> getSalonTeam(String establishmentId);
}

/// [SalonServicesService] on Supabase.
class SupabaseSalonServicesService implements SalonServicesService {
  SupabaseSalonServicesService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> getSalonServices(
    String establishmentId, {
    String? serviceId,
  }) => _client.rpc<Object?>(
    'get_salon_services',
    params: {'p_establishment_id': establishmentId, 'p_service_id': ?serviceId},
  );

  @override
  Future<Object?> saveService(
    String establishmentId,
    Map<String, Object?> service,
  ) => _client.rpc<Object?>(
    'save_service',
    params: {'p_establishment_id': establishmentId, 'p_service': service},
  );

  @override
  Future<void> setServiceStatus(String serviceId, String status) =>
      _client.rpc<void>(
        'set_service_status',
        params: {'p_service_id': serviceId, 'p_status': status},
      );

  @override
  Future<void> reorderServices(
    String establishmentId,
    String nicheId,
    List<String> serviceIds,
  ) => _client.rpc<void>(
    'reorder_services',
    params: {
      'p_establishment_id': establishmentId,
      'p_niche_id': nicheId,
      'p_service_ids': serviceIds,
    },
  );

  @override
  Future<void> reorderNiches(String establishmentId, List<String> nicheIds) =>
      _client.rpc<void>(
        'reorder_niches',
        params: {
          'p_establishment_id': establishmentId,
          'p_niche_ids': nicheIds,
        },
      );

  @override
  Future<void> setServiceStaff(String serviceId, List<String> staffIds) =>
      _client.rpc<void>(
        'set_service_staff',
        params: {'p_service_id': serviceId, 'p_staff_member_ids': staffIds},
      );

  @override
  Future<Object?> listNiches() => _client
      .from('niches')
      .select('id, name, code')
      .eq('active', true)
      .order('position');

  @override
  Future<Object?> listServiceTypes(String nicheId) => _client
      .from('service_types')
      .select('id, name')
      .eq('niche_id', nicheId)
      .eq('active', true)
      .order('position');

  @override
  Future<Object?> getSalonTeam(String establishmentId) => _client.rpc<Object?>(
    'get_salon_team',
    params: {'p_establishment_id': establishmentId},
  );
}

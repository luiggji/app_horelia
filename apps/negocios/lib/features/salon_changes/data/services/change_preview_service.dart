import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps `preview_salon_change` (contracts/rpc.md, "A prévia"). The answer
/// comes raw; the DTO reads it. No rule here.
abstract interface class ChangePreviewService {
  Future<Object?> previewSalonChange(
    String establishmentId,
    Map<String, Object> change,
  );
}

/// [ChangePreviewService] on Supabase.
class SupabaseChangePreviewService implements ChangePreviewService {
  SupabaseChangePreviewService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> previewSalonChange(
    String establishmentId,
    Map<String, Object> change,
  ) => _client.rpc<Object?>(
    'preview_salon_change',
    params: {'p_establishment_id': establishmentId, 'p_change': change},
  );
}

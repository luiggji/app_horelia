import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_core/horelia_core.dart';

/// Asks the phone for a permission. A refusal is an answer (false), not a
/// failure.
abstract interface class PermissionsRepository {
  Future<Result<bool>> request(PermissionKind kind);
}

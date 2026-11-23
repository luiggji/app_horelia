import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_core/horelia_core.dart';

/// Asks the phone for a permission. A refusal is an answer (false), not a
/// failure.
abstract interface class PermissionsRepository {
  Future<Result<bool>> request(PermissionKind kind);

  /// Records "Agora não": she was offered [kind] and said no for now.
  Future<Result<void>> decline(PermissionKind kind);

  /// Whether she already answered [kind], on the phone or with "Agora
  /// não": a screen offers a permission only once.
  Future<Result<bool>> isAnswered(PermissionKind kind);
}

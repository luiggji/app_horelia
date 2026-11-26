import 'package:horelia_cliente/features/permissions/data/repositories/device_location_repository.dart';
import 'package:horelia_cliente/features/permissions/data/services/device_location_service.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [PermissionsRepository] with the real catalog (spec 004, contracts/app.md):
/// the location is asked of the phone for real; the notifications, and what
/// was already answered, stay with [_others] until their spec.
class DevicePermissionsRepository implements PermissionsRepository {
  DevicePermissionsRepository({
    required this._others,
    required this._location,
    required this._positions,
  });

  final PermissionsRepository _others;
  final DeviceLocationService _location;
  final DeviceLocationRepository _positions;

  @override
  Future<Result<bool>> request(PermissionKind kind) async {
    if (kind != PermissionKind.location) return await _others.request(kind);
    final granted = await _location.request();
    _positions.forget();
    // The screen offers it once: the answer is kept as with "Agora não".
    if (granted) {
      await _others.request(kind);
    } else {
      await _others.decline(kind);
    }
    return Success(granted);
  }

  @override
  Future<Result<void>> decline(PermissionKind kind) => _others.decline(kind);

  @override
  Future<Result<bool>> isAnswered(PermissionKind kind) =>
      _others.isAnswered(kind);
}

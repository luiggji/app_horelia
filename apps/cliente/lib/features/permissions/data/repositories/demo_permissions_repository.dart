import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [PermissionsRepository] of the demonstration: records the answer without
/// asking the phone. The real request comes with the specs of Descobrir
/// (location) and notifications.
class DemoPermissionsRepository implements PermissionsRepository {
  DemoPermissionsRepository(this._demo);

  final DemoController _demo;

  /// Each answer so far: granted, or declined with "Agora não".
  Map<PermissionKind, bool> get _answers =>
      _demo.memory<Map<PermissionKind, bool>>(() => <PermissionKind, bool>{});

  @override
  Future<Result<bool>> request(PermissionKind kind) =>
      _demo.respond(() => _answers[kind] = true);

  @override
  Future<Result<void>> decline(PermissionKind kind) =>
      _demo.respond(() => _answers.putIfAbsent(kind, () => false));

  @override
  Future<Result<bool>> isAnswered(PermissionKind kind) =>
      _demo.respond(() => _answers.containsKey(kind));
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';

/// One permission screen of CLI-06. Whatever the answer (or a failure), the
/// flow goes on: the app works without the permission.
class PermissionViewModel extends Cubit<PermissionState> {
  PermissionViewModel(this._permissions, {required this.kind})
    : super(const PermissionState.initial());

  final PermissionsRepository _permissions;

  /// Which permission this screen asks.
  final PermissionKind kind;

  Future<void> allow() async {
    emit(const PermissionState.loading());
    await _permissions.request(kind);
    if (!isClosed) emit(const PermissionState.success());
  }

  void skip() => emit(const PermissionState.success());
}

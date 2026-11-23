import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_core/horelia_core.dart';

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

  /// "Agora não": recorded, so it is not offered again.
  void skip() {
    unawaited(_permissions.decline(kind));
    emit(const PermissionState.success());
  }

  /// Offers the permission only if she never answered it (CLI-35 asks for
  /// notifications once, after the first booking of a new account):
  /// answered before, or unknown, it is done at once.
  Future<void> offerOnce() async {
    emit(const PermissionState.checking());
    final answered = await _permissions.isAnswered(kind);
    if (isClosed) return;
    emit(switch (answered) {
      Success(value: false) => const PermissionState.initial(),
      _ => const PermissionState.success(),
    });
  }
}

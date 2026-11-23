import 'package:freezed_annotation/freezed_annotation.dart';

part 'permission_state.freezed.dart';

@freezed
sealed class PermissionState with _$PermissionState {
  /// Explaining why the permission helps.
  const factory PermissionState.initial() = PermissionInitial;

  /// Finding out whether she answered it before, on a screen that offers
  /// it only once.
  const factory PermissionState.checking() = PermissionChecking;

  /// Asking the phone.
  const factory PermissionState.loading() = PermissionLoading;

  /// Answered or skipped: the next step comes. A refusal is fine too.
  const factory PermissionState.success() = PermissionSuccess;
}

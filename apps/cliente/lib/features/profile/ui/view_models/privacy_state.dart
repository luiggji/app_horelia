import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'privacy_state.freezed.dart';

/// Privacidade (CLI-63) is mostly fixed text; what it reads is whether news
/// and offers are on.
@freezed
sealed class PrivacyState with _$PrivacyState {
  /// Before the first load.
  const factory PrivacyState.initial() = PrivacyInitial;

  /// Reading what she chose.
  const factory PrivacyState.loading() = PrivacyLoading;

  /// Whether she receives news and offers.
  const factory PrivacyState.success({required bool marketingEnabled}) =
      PrivacySuccess;

  /// It could not be read: the row shows without the "on" or "off".
  const factory PrivacyState.failure(AppFailure failure) = PrivacyFailure;
}

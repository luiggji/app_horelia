import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'privacy_state.freezed.dart';

/// Privacidade (CLI-63) is mostly fixed text; what it reads is whether news
/// and offers are on.
/// Where the request for a copy of her data is (FR-037).
enum DataCopyStatus {
  /// Nothing asked, or the last answer was already shown.
  idle,

  /// Asking: a second tap does nothing.
  requesting,

  /// Received: "Pedido recebido…" shows once.
  requested,

  /// It failed: the general error shows, and the row asks again.
  failed,
}

@freezed
sealed class PrivacyState with _$PrivacyState {
  /// Before the first load.
  const factory PrivacyState.initial({
    @Default(DataCopyStatus.idle) DataCopyStatus copy,
  }) = PrivacyInitial;

  /// Reading what she chose.
  const factory PrivacyState.loading({
    @Default(DataCopyStatus.idle) DataCopyStatus copy,
  }) = PrivacyLoading;

  /// Whether she receives news and offers.
  const factory PrivacyState.success({
    required bool marketingEnabled,
    @Default(DataCopyStatus.idle) DataCopyStatus copy,
  }) = PrivacySuccess;

  /// It could not be read: the row shows without the "on" or "off". A
  /// guest (`UnauthenticatedFailure`) sees the invitation to sign in.
  const factory PrivacyState.failure(
    AppFailure failure, {
    @Default(DataCopyStatus.idle) DataCopyStatus copy,
  }) = PrivacyFailure;
}

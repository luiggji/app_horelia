import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';

part 'terms_state.freezed.dart';

/// NGW-32, the terms of the version in force.
@freezed
sealed class TermsState with _$TermsState {
  const factory TermsState.loading() = TermsLoading;

  /// What to accept, as `get_my_access` says. [outdated]: the version
  /// changed while she read; [failure]: the last acceptance failed.
  const factory TermsState.ready({
    required SalonAccess access,
    String? salonName,
    @Default(false) bool outdated,
    AppFailure? failure,
  }) = TermsReady;

  /// Accepting: everything waits for the answer (rule 13).
  const factory TermsState.accepting({
    required SalonAccess access,
    String? salonName,
  }) = TermsAccepting;

  /// Accepted, or nothing to accept: she goes on.
  const factory TermsState.done() = TermsDone;

  /// It could not be read.
  const factory TermsState.failure(AppFailure failure) = TermsFailure;
}

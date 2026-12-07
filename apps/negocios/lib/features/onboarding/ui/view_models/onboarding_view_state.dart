import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';

part 'onboarding_view_state.freezed.dart';

/// NGW-33, the first steps of the salon.
@freezed
sealed class OnboardingViewState with _$OnboardingViewState {
  const factory OnboardingViewState.loading() = OnboardingLoading;

  /// The list as the database answered it. [submitting]: sending to the
  /// review, everything waits (rule 13); [refusal]: the last submission
  /// was refused, with [stillMissing] when the database said what.
  const factory OnboardingViewState.ready(
    OnboardingState state, {
    @Default(false) bool submitting,
    AppFailure? refusal,
    @Default(<String>[]) List<String> stillMissing,
  }) = OnboardingReady;

  /// It could not be read.
  const factory OnboardingViewState.failure(AppFailure failure) =
      OnboardingFailure;
}

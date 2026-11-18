import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'welcome_state.freezed.dart';

@freezed
sealed class WelcomeState with _$WelcomeState {
  /// The welcome screens, waiting for a choice.
  const factory WelcomeState.initial() = WelcomeInitial;

  /// Starting the guest session.
  const factory WelcomeState.loading() = WelcomeLoading;

  /// Going on as a guest: Início comes next.
  const factory WelcomeState.success() = WelcomeSuccess;

  /// The guest session could not start.
  const factory WelcomeState.failure(AppFailure failure) = WelcomeFailure;
}

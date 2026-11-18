import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'sign_up_state.freezed.dart';

@freezed
sealed class SignUpState with _$SignUpState {
  /// Filling the form. Errors show under each field after "Concluir";
  /// [nameValid] shows the check on the name.
  const factory SignUpState.initial({
    @Default(false) bool nameValid,
    ValidationReason? nameError,
    ValidationReason? phoneError,
    @Default(false) bool adultMissing,
  }) = SignUpInitial;

  /// Saving the profile.
  const factory SignUpState.loading() = SignUpLoading;

  /// The profile could not be saved.
  const factory SignUpState.failure(AppFailure failure) = SignUpFailure;

  /// Saved: the permissions come next.
  const factory SignUpState.success() = SignUpSuccess;
}

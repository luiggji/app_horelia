import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_core/horelia_core.dart';

part 'sign_up_state.freezed.dart';

@freezed
sealed class SignUpState with _$SignUpState {
  /// Filling the form. Errors show under each field after "Concluir";
  /// [nameValid] shows the check on the name. [draft], when it comes, is
  /// what the form starts with: the name Google or Apple sent, or what was
  /// saved before.
  const factory SignUpState.initial({
    @Default(false) bool nameValid,
    ValidationReason? nameError,
    ValidationReason? phoneError,
    ClientProfileDraft? draft,
  }) = SignUpInitial;

  /// Opened with no session, by a link: the entry screen comes next.
  const factory SignUpState.noSession() = SignUpNoSession;

  /// Opened with the sign-up already done: the destination comes next.
  const factory SignUpState.alreadyComplete() = SignUpAlreadyComplete;

  /// Leaving the sign-up: the session is ending.
  const factory SignUpState.leaving() = SignUpLeaving;

  /// Left the sign-up: the session ended and the entry screen comes next
  /// (FR-019).
  const factory SignUpState.left() = SignUpLeft;

  /// Saving the profile.
  const factory SignUpState.loading() = SignUpLoading;

  /// The profile could not be saved.
  const factory SignUpState.failure(AppFailure failure) = SignUpFailure;

  /// Saved: the permissions come next.
  const factory SignUpState.success() = SignUpSuccess;
}

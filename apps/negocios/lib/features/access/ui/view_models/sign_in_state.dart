import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'sign_in_state.freezed.dart';

/// The e-mail step of NGW-01.
@freezed
sealed class SignInState with _$SignInState {
  /// Typing the e-mail. [sessionEnded]: the server ended her session (her
  /// account was refused), told once until she starts signing in
  /// (spec 003, FR-024).
  const factory SignInState.initial({@Default(false) bool sessionEnded}) =
      SignInInitial;

  /// The e-mail is not valid (stays in the field).
  const factory SignInState.invalidEmail() = SignInInvalidEmail;

  /// Sending the code: the field and the button are locked (rule 13).
  const factory SignInState.sending() = SignInSending;

  /// Sending failed; the e-mail stays in the field.
  const factory SignInState.failure(AppFailure failure) = SignInFailure;

  /// The code went to [email]: the code step comes next.
  const factory SignInState.sent(EmailAddress email) = SignInSent;
}

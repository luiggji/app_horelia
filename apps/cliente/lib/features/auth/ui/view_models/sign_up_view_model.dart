import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The sign-up (CLI-05): full name and mobile with WhatsApp (ADR-0011). A
/// valid name and a valid mobile are all it takes.
///
/// There is no age rule (the owner's decision), and the terms are accepted
/// on the sign-in screen. The sign-up does not ask about marketing either:
/// the profile is saved without that consent, which is given later, per
/// channel.
class SignUpViewModel extends Cubit<SignUpState> {
  SignUpViewModel(this._profiles) : super(const SignUpState.initial());

  final ProfileRepository _profiles;

  /// Shows the check on the name as soon as it is a valid full name.
  void nameChanged(String name) {
    if (state case final SignUpInitial current) {
      emit(
        current.copyWith(
          nameValid: PersonName.parse(name) is Success,
          nameError: null,
        ),
      );
    }
  }

  /// Validates and saves the profile.
  Future<void> submit({required String name, required String phone}) async {
    final parsedName = PersonName.parse(name);
    final parsedPhone = BrazilianMobilePhone.parse(phone);
    ValidationReason? reasonOf<T>(Result<T> result) => switch (result) {
      Failure(failure: ValidationFailure(:final reason)) => reason,
      _ => null,
    };
    if (parsedName case Success(value: final validName)) {
      if (parsedPhone case Success(value: final validPhone)) {
        emit(const SignUpState.loading());
        final result = await _profiles.saveProfile(
          ClientProfile(
            name: validName,
            phone: validPhone,
            acceptsMarketing: false,
          ),
        );
        if (isClosed) return;
        emit(switch (result) {
          Success() => const SignUpState.success(),
          Failure(:final failure) => SignUpState.failure(failure),
        });
        return;
      }
    }
    emit(
      SignUpState.initial(
        nameValid: parsedName is Success,
        nameError: reasonOf(parsedName),
        phoneError: reasonOf(parsedPhone),
      ),
    );
  }

  /// Back to the form after a failure was shown.
  void reset() => emit(const SignUpState.initial());
}

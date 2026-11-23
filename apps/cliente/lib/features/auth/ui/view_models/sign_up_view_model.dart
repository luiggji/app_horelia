import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The sign-up (CLI-05): full name, mobile with WhatsApp and the age and
/// terms confirmation (ADR-0011).
///
/// The sign-up does not ask about marketing: the profile is saved without
/// that consent, which is given later, per channel, apart from the sign-up.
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
  Future<void> submit({
    required String name,
    required String phone,
    required bool adult,
  }) async {
    final parsedName = PersonName.parse(name);
    final parsedPhone = BrazilianMobilePhone.parse(phone);
    ValidationReason? reasonOf<T>(Result<T> result) => switch (result) {
      Failure(failure: ValidationFailure(:final reason)) => reason,
      _ => null,
    };
    if (parsedName case Success(value: final validName)) {
      if (parsedPhone case Success(value: final validPhone) when adult) {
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
        adultMissing: !adult,
      ),
    );
  }

  /// Back to the form after a failure was shown.
  void reset() => emit(const SignUpState.initial());
}

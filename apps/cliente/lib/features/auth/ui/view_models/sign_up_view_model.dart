import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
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
  SignUpViewModel(
    this._profiles,
    this._auth, {
    this._analytics = const DisabledAnalytics(),
  }) : super(const SignUpState.initial());

  final ProfileRepository _profiles;
  final AuthRepository _auth;
  final Analytics _analytics;

  /// Checks the session and fills the form with what the account has: the
  /// name Google or Apple sent, even one that does not pass the rule, so the
  /// error shows in the field (spec 003, FR-018). With no session it sends
  /// her to the entry screen; with the sign-up done, to the destination.
  Future<void> load() async {
    final session = await _auth.currentSession();
    if (isClosed) return;
    switch (session) {
      case Success(value: AuthSession.none || AuthSession.guest):
        emit(const SignUpState.noSession());
        return;
      case Success(value: AuthSession.signedIn):
        emit(const SignUpState.alreadyComplete());
        return;
      case Success(value: AuthSession.needsProfile) || Failure():
        break;
    }
    final draft = await _profiles.getProfile();
    if (isClosed || state is! SignUpInitial) return;
    if (draft case Success(:final value)) {
      final name = value.name.trim();
      final parsed = PersonName.parse(name);
      emit(
        SignUpState.initial(
          draft: value,
          nameValid: parsed is Success,
          nameError: name.isEmpty
              ? null
              : switch (parsed) {
                  Failure(failure: ValidationFailure(:final reason)) => reason,
                  _ => null,
                },
        ),
      );
    }
  }

  /// Back from the sign-up before finishing: the session ends and the entry
  /// screen comes next (FR-019). Nothing happens while saving.
  Future<void> leave() async {
    if (state is SignUpLoading || state is SignUpLeaving) return;
    emit(const SignUpState.leaving());
    await _auth.abandonSignUp();
    if (isClosed) return;
    emit(const SignUpState.left());
  }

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

  /// Validates and saves the profile. A second tap while saving does
  /// nothing (rule 13).
  Future<void> submit({required String name, required String phone}) async {
    if (state is SignUpLoading || state is SignUpLeaving) return;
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
          ClientProfile(name: validName, phone: validPhone),
        );
        if (isClosed) return;
        switch (result) {
          case Success():
            emit(const SignUpState.success());
            unawaited(_trackCompleted());
          // The database refused the name or the mobile: the error goes to
          // its field, and what she typed stays.
          case Failure(
            failure: ValidationFailure(field: PersonName.field, :final reason),
          ):
            emit(SignUpState.initial(nameError: reason));
          case Failure(
            failure: ValidationFailure(
              field: BrazilianMobilePhone.field,
              :final reason,
            ),
          ):
            emit(SignUpState.initial(nameValid: true, phoneError: reason));
          case Failure(:final failure):
            emit(SignUpState.failure(failure));
        }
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

  Future<void> _trackCompleted() async {
    final method = switch (await _auth.lastSignInMethod()) {
      Success(value: SignInMethod.google) => 'google',
      Success(value: SignInMethod.apple) => 'apple',
      _ => 'email_code',
    };
    unawaited(
      _analytics.track('sign_up_completed', properties: {'method': method}),
    );
  }

  /// Back to the form after a failure was shown.
  void reset() => emit(const SignUpState.initial());
}

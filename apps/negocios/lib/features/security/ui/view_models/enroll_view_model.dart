import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/panel_events.dart';
import 'package:horelia_negocios/features/security/data/mappers/second_step_mapper.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/second_step_state.dart';

/// NGW-31, creating the second step (FR-024): the authenticator app is
/// confirmed with its first code, then the 10 recovery codes come once.
/// The codes never go to a log.
class EnrollViewModel extends Cubit<EnrollState> {
  EnrollViewModel(
    this._repository, {
    this._analytics = const DisabledAnalytics(),
  }) : super(const EnrollState.loading());

  final Analytics _analytics;

  final SecondFactorRepository _repository;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  Future<void> start() async {
    emit(const EnrollState.loading());
    final result = await _repository.enroll();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => EnrollState.scanning(value),
      Failure(:final failure) => EnrollState.failure(failure),
    });
  }

  /// Clears the mark of a wrong code while she types again.
  void edit() {
    final current = state;
    if (current is EnrollScanning && current.wrongCode) {
      emit(EnrollState.scanning(current.enrollment));
    }
  }

  /// Confirms with the first [code]; anything but six digits is ignored,
  /// and so is a second call while one is on its way (rule 13).
  Future<void> confirm(String code) async {
    final current = state;
    if (current is! EnrollScanning || !_sixDigits.hasMatch(code)) return;
    final enrollment = current.enrollment;
    emit(EnrollState.confirming(enrollment));
    final result = await _repository.confirm(enrollment, code);
    if (isClosed) return;
    switch (result) {
      case Success():
        unawaited(_analytics.track(PanelEvents.secondFactorEnrolled));
        await _codes();
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.secondStepInvalid) ||
            // The same wrong code, as horelia_auth tells it.
            ValidationFailure(reason: ValidationReason.invalidCode),
      ):
        emit(EnrollState.scanning(enrollment, wrongCode: true));
      case Failure(:final failure)
          when SecondStepMapper.lockedUntil(failure) != null:
        emit(
          EnrollState.scanning(
            enrollment,
            lockedUntil: SecondStepMapper.lockedUntil(failure),
          ),
        );
      case Failure(:final failure):
        emit(EnrollState.scanning(enrollment, failure: failure));
    }
  }

  /// Asks the codes again after they failed to come.
  Future<void> retryCodes() async {
    if (state is! EnrollCodesFailed) return;
    await _codes();
  }

  Future<void> _codes() async {
    final codes = await _repository.createRecoveryCodes();
    if (isClosed) return;
    emit(switch (codes) {
      Success(:final value) => EnrollState.codes(value),
      Failure(:final failure) => EnrollState.codesFailed(failure),
    });
  }
}

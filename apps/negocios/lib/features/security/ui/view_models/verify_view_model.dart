import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/security/data/mappers/second_step_mapper.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/second_step_state.dart';

/// NGW-31, the second step on the entry (FR-025): the code of the app or
/// a recovery code. The function counts the attempts and locks after five;
/// the screen only shows what it answers.
class VerifyViewModel extends Cubit<VerifyState> {
  VerifyViewModel(this._repository, {this._endSession})
    : super(const VerifyState.ready());

  final SecondFactorRepository _repository;

  /// Tells the sign-in that the session ended and signs her out
  /// (EndedSessionNotice and the account).
  final Future<void> Function()? _endSession;
  bool _leaving = false;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  VerifyMode get _mode => switch (state) {
    VerifyReady(:final mode) || VerifyChecking(:final mode) => mode,
    _ => VerifyMode.app,
  };

  /// "Usar um código de recuperação" and back.
  void useMode(VerifyMode mode) {
    if (state is VerifyChecking) return;
    emit(VerifyState.ready(mode: mode));
  }

  /// Clears the mark of a wrong code while she types again.
  void edit() {
    final current = state;
    if (current is VerifyReady &&
        (current.wrongCode || current.failure != null)) {
      emit(VerifyState.ready(mode: current.mode));
    }
  }

  /// Checks the code of the app.
  Future<void> verify(String code) async {
    if (state is! VerifyReady || !_sixDigits.hasMatch(code)) return;
    emit(const VerifyState.checking(VerifyMode.app));
    _settle(await _repository.verify(code), VerifyMode.app);
  }

  /// Enters with a recovery code.
  Future<void> recover(String code) async {
    if (state is VerifyChecking || code.trim().isEmpty) return;
    emit(const VerifyState.checking(VerifyMode.recovery));
    final result = await _repository.recover(code);
    if (isClosed) return;
    if (result is Success) {
      emit(const VerifyState.recovered());
      return;
    }
    _settle(result, VerifyMode.recovery);
  }

  void _settle(Result<void> result, VerifyMode mode) {
    if (isClosed) return;
    emit(switch (result) {
      Success() => const VerifyState.done(),
      Failure(
        failure: ConflictFailure(code: ConflictCodes.secondStepInvalid) ||
            // The same wrong code, as horelia_auth tells it.
            ValidationFailure(reason: ValidationReason.invalidCode),
      ) =>
        VerifyState.ready(mode: mode, wrongCode: true),
      Failure(:final failure)
          when SecondStepMapper.lockedUntil(failure) != null =>
        VerifyState.locked(SecondStepMapper.lockedUntil(failure)!),
      Failure(:final failure) => VerifyState.ready(
        mode: mode,
        failure: failure,
      ),
    });
  }

  /// After a recovery code: the reset of the factor signed her out
  /// everywhere, this tab included (contracts/rpc.md, reset_second_factor),
  /// so she enters again, and the sign-in says why. A second tap does
  /// nothing (rule 13).
  Future<void> signInAgain() async {
    if (state is! VerifyRecovered || _leaving) return;
    _leaving = true;
    await _endSession?.call();
  }

  /// After the lock, she tries again.
  void unlock() {
    if (state is VerifyLocked) emit(VerifyState.ready(mode: _mode));
  }
}

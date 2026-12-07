import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/account_security_state.dart';

/// NGW-39: the second step of the account, new recovery codes, "Sair de
/// todos os lugares" and the salon computer (FR-024, FR-028, FR-029). An
/// action on its way locks the others (rule 13).
class AccountSecurityViewModel extends Cubit<AccountSecurityState> {
  AccountSecurityViewModel(this._secondFactor, this._session)
    : super(const AccountSecurityState.loading());

  final SecondFactorRepository _secondFactor;
  final SessionRepository _session;

  Future<void> load() async {
    emit(const AccountSecurityState.loading());
    final status = await _secondFactor.status();
    if (isClosed) return;
    emit(switch (status) {
      Success(:final value) => AccountSecurityState.ready(
        status: value,
        sharedDevice: _session.sharedDevice,
      ),
      Failure(:final failure) => AccountSecurityState.failure(failure),
    });
  }

  /// The screen with nothing on its way, the notices of the last action
  /// gone; null while an action goes.
  AccountSecurityReady? get _idle {
    final current = state;
    return current is AccountSecurityReady &&
            current.action == AccountSecurityAction.none
        ? current.copyWith(failure: null, codes: null, signedOutHereOnly: false)
        : null;
  }

  /// 10 new recovery codes; the old ones stop working.
  Future<void> createCodes() async {
    final current = _idle;
    if (current == null) return;
    emit(current.copyWith(action: AccountSecurityAction.creatingCodes));
    final result = await _secondFactor.createRecoveryCodes();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => current.copyWith(codes: value),
      Failure(:final failure) => current.copyWith(failure: failure),
    });
  }

  /// The codes were seen: they go from the screen.
  void codesSeen() {
    final current = state;
    if (current is AccountSecurityReady) emit(current.copyWith(codes: null));
  }

  /// "Sair de todos os lugares". On success the session ends and the router
  /// goes to the sign-in.
  Future<void> signOutEverywhere() async {
    final current = _idle;
    if (current == null) return;
    emit(current.copyWith(action: AccountSecurityAction.leaving));
    final result = await _session.signOutEverywhere();
    if (isClosed) return;
    emit(switch (result) {
      Success() => current,
      Failure(
        failure: ConflictFailure(code: SessionRepository.signedOutHereOnly),
      ) =>
        current.copyWith(signedOutHereOnly: true),
      Failure(:final failure) => current.copyWith(failure: failure),
    });
  }
}

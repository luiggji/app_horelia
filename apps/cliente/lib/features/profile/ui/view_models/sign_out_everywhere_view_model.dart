import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/sign_out_everywhere_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// "Sair de todos os lugares" in Meus dados (spec 010, FR-029): every
/// session of the account ends; on the other phones with the app, within an
/// hour at most (the life of the token, T008). The notifications of this
/// phone go with it (spec 006).
class SignOutEverywhereViewModel extends Cubit<SignOutEverywhereState> {
  SignOutEverywhereViewModel(
    this._auth, {
    required this._signOut,
    this._analytics = const DisabledAnalytics(),
  }) : super(const SignOutEverywhereState.initial());

  final AuthRepository _auth;

  /// Ends every session, with the notifications of this phone.
  final Future<Result<void>> Function() _signOut;
  final Analytics _analytics;

  /// Ends every session. A second tap while it is on its way, or after it
  /// went through, does nothing (rule 13).
  Future<void> confirm() async {
    if (state is SignOutEverywhereLeaving || state is SignOutEverywhereDone) {
      return;
    }
    emit(const SignOutEverywhereState.leaving());
    final result = await _signOut();
    if (isClosed) return;
    switch (result) {
      case Success():
        unawaited(_analytics.track('signed_out_everywhere'));
        emit(const SignOutEverywhereState.done(othersEnded: true));
      case Failure(:final failure):
        // The server may have ended this session and not the others: this
        // phone is out all the same, and the entry screen says so.
        final here = await _auth.currentSession();
        if (isClosed) return;
        emit(switch (here) {
          Success(value: AuthSession.none || AuthSession.guest) =>
            const SignOutEverywhereState.done(othersEnded: false),
          _ => SignOutEverywhereState.failure(failure),
        });
    }
  }
}

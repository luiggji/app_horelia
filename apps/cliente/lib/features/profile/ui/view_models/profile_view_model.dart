import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Perfil (CLI-60 with an account and for a guest).
class ProfileViewModel extends Cubit<ProfileState> {
  ProfileViewModel(
    this._accounts,
    this._auth, {
    Future<Result<void>> Function()? signOut,
    this._analytics = const DisabledAnalytics(),
  }) : _signOut = signOut ?? _auth.signOut,
       super(const ProfileState.initial()) {
    // A guest sees the invitation; an account, its data.
    _session = _auth.watchSession().listen((_) {
      if (state is! ProfileSignedOut) unawaited(load());
    });
  }

  final AccountRepository _accounts;
  final AuthRepository _auth;
  final Analytics _analytics;

  /// "Sair da conta" with the notifications of this phone
  /// (`SignOutAndForgetDevice`, spec 006, FR-020).
  final Future<Result<void>> Function() _signOut;
  late final StreamSubscription<AuthSession> _session;

  @override
  Future<void> close() async {
    await _session.cancel();
    await super.close();
  }

  /// Loads the account, also to try again.
  Future<void> load() async {
    emit(const ProfileState.loading());
    await refresh();
  }

  /// Reads the account again without the loading state, after "Meus dados"
  /// may have changed it. When it fails, a Perfil that was on screen stays
  /// as it was: only a first load shows the failure.
  Future<void> refresh() async {
    final result = await _accounts.getAccount();
    if (isClosed || state is ProfileSignedOut) return;
    switch (result) {
      case Success(:final value):
        emit(ProfileState.success(value));
      case Failure(failure: UnauthenticatedFailure()):
        emit(const ProfileState.guest());
      case Failure(:final failure):
        if (state is! ProfileSuccess) emit(ProfileState.failure(failure));
    }
  }

  /// "Sair da conta": on this device, right away, also without a connection
  /// (FR-027), with its notifications (spec 006, FR-020). A second tap does
  /// nothing.
  Future<void> signOut() async {
    final before = state;
    if (before is! ProfileSuccess || before.signingOut) return;
    emit(ProfileState.success(before.account, signingOut: true));
    final result = await _signOut();
    if (isClosed) return;
    if (result is Success) unawaited(_analytics.track('signed_out'));
    emit(switch (result) {
      Success() => const ProfileState.signedOut(),
      Failure(:final failure) => ProfileState.success(
        before.account,
        signOutFailure: failure,
      ),
    });
  }
}

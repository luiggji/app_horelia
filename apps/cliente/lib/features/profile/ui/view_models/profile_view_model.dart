import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Perfil (CLI-60 with an account and for a guest).
class ProfileViewModel extends Cubit<ProfileState> {
  ProfileViewModel(this._accounts, this._auth)
    : super(const ProfileState.initial()) {
    // A guest sees the invitation; an account, its data.
    _session = _auth.watchSession().listen((_) {
      if (state is! ProfileSignedOut) unawaited(load());
    });
  }

  final AccountRepository _accounts;
  final AuthRepository _auth;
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
  /// may have changed it.
  Future<void> refresh() async {
    final result = await _accounts.getAccount();
    if (isClosed || state is ProfileSignedOut) return;
    emit(switch (result) {
      Success(:final value) => ProfileState.success(value),
      Failure(failure: UnauthenticatedFailure()) => const ProfileState.guest(),
      Failure(:final failure) => ProfileState.failure(failure),
    });
  }

  /// "Sair da conta".
  Future<void> signOut() async {
    final before = state;
    if (before is! ProfileSuccess || before.signingOut) return;
    emit(ProfileState.success(before.account, signingOut: true));
    final result = await _auth.signOut();
    if (isClosed) return;
    emit(switch (result) {
      Success() => const ProfileState.signedOut(),
      Failure(:final failure) => ProfileState.success(
        before.account,
        signOutFailure: failure,
      ),
    });
  }
}

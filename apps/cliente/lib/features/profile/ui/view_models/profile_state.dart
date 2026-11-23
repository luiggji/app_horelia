import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';

part 'profile_state.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  /// Before the first load.
  const factory ProfileState.initial() = ProfileInitial;

  /// Loading the account.
  const factory ProfileState.loading() = ProfileLoading;

  /// The account of who is signed in. [signingOut] while "Sair da conta"
  /// is on its way; [signOutFailure] when it could not be done.
  const factory ProfileState.success(
    Account account, {
    @Default(false) bool signingOut,
    AppFailure? signOutFailure,
  }) = ProfileSuccess;

  /// A guest: the invitation to sign in takes the place of the account.
  const factory ProfileState.guest() = ProfileGuest;

  /// The account could not load.
  const factory ProfileState.failure(AppFailure failure) = ProfileFailure;

  /// Signed out: the entry screens come next.
  const factory ProfileState.signedOut() = ProfileSignedOut;
}

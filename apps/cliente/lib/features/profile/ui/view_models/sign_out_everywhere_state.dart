import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'sign_out_everywhere_state.freezed.dart';

/// The confirmation of "Sair de todos os lugares" (spec 010, FR-029).
@freezed
sealed class SignOutEverywhereState with _$SignOutEverywhereState {
  /// Waiting for her answer.
  const factory SignOutEverywhereState.initial() = SignOutEverywhereInitial;

  /// Ending every session: nothing on the sheet answers (rule 13).
  const factory SignOutEverywhereState.leaving() = SignOutEverywhereLeaving;

  /// Nothing changed (no connection, error): the sheet stays, to try again.
  const factory SignOutEverywhereState.failure(AppFailure failure) =
      SignOutEverywhereFailure;

  /// The session here ended: the entry screen comes next. [othersEnded] is
  /// false when the server could not end the other sessions.
  const factory SignOutEverywhereState.done({required bool othersEnded}) =
      SignOutEverywhereDone;
}

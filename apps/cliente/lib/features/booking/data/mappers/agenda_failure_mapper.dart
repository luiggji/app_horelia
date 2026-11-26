import 'dart:async';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// Runs a call of the agenda functions with `guardSupabase` (ADR-0019) and
/// reads the failures the way the client functions say them
/// (contracts/rpc-cliente.md, "Regras comuns"):
///
/// - `42501` is the first check of every function, "logada": without an
///   account it is [UnauthenticatedFailure], so the screen invites her to
///   sign in (flow rule 16);
/// - `not_found` is said by some functions as a rule code: it is
///   [NotFoundFailure], the same as `P0002`, never telling whether it exists
///   for someone else (FR-062);
/// - `23P01` and `slot_unavailable` already arrive as
///   `ConflictFailure(slot_unavailable)`.
Future<Result<T>> guardAgenda<T>(FutureOr<T> Function() body) async {
  final result = await guardSupabase(body);
  return switch (result) {
    Success() => result,
    Failure(:final failure) => Failure(agendaFailure(failure)),
  };
}

/// The failure of the agenda functions as the app reads it.
AppFailure agendaFailure(AppFailure failure) => switch (failure) {
  PermissionFailure(:final cause, :final stackTrace) => UnauthenticatedFailure(
    cause: cause,
    stackTrace: stackTrace,
  ),
  ConflictFailure(code: 'not_found', :final cause, :final stackTrace) =>
    NotFoundFailure(cause: cause, stackTrace: stackTrace),
  ConflictFailure(
    code: 'waitlist_periods_required',
    :final cause,
    :final stackTrace,
  ) =>
    ValidationFailure(
      field: 'periods',
      reason: ValidationReason.required,
      cause: cause,
      stackTrace: stackTrace,
    ),
  _ => failure,
};

import 'dart:async';

import 'package:horelia_core/horelia_core.dart';

/// What the session does when the server refuses the account: ends it on
/// the device and tells the app once (spec 003, FR-024). True when the
/// session ended because of it (or had already ended for the same reason).
typedef AccountRefusalHandler = Future<bool> Function(AppFailure failure);

/// The bridge between `guardSupabase` and the session (spec 003, FR-024;
/// ADR-0019 and ADR-0027).
///
/// Every guarded call that comes back refused with `account_deleted` is
/// handed to the [AccountRefusalHandler] the app registered at bootstrap, so
/// no repository has to remember it. Once the session ended, the call
/// returns [UnauthenticatedFailure] (with the refusal as its cause): every
/// screen already reads that as "no account" and shows its invitation where
/// the account is needed, keeping what she typed (flow rules 13 and 16).
///
/// This package knows nothing of the session: the account package
/// (`horelia_auth`) registers its handler, and a guest, who has no session,
/// is never touched by it.
abstract final class AccountRefusals {
  static AccountRefusalHandler? _handler;

  /// Hands every refused account to [handler] from now on; the last one
  /// registered wins.
  // A method, not a setter: it pairs with [unregister] (and is read as an
  // action at bootstrap).
  // ignore: use_setters_to_change_properties
  static void register(AccountRefusalHandler handler) => _handler = handler;

  /// Stops handing refusals to [handler], when it is still the registered
  /// one.
  static void unregister(AccountRefusalHandler handler) {
    if (_handler == handler) _handler = null;
  }

  /// Whether a handler is registered.
  static bool get hasHandler => _handler != null;

  /// Whether [failure] is the server refusing the account: the refusal
  /// itself (`account_deleted`), or the [UnauthenticatedFailure] a guarded
  /// call returned for it after the session ended.
  static bool refuses(AppFailure failure) => switch (failure) {
    ConflictFailure(code: ConflictCodes.accountDeleted) => true,
    UnauthenticatedFailure(:final AppFailure cause) => refuses(cause),
    _ => false,
  };

  /// Hands [failure] to the handler when it refuses the account, and
  /// returns the failure the call gives back: [UnauthenticatedFailure] when
  /// the session ended, [failure] itself otherwise. A handler that throws
  /// never breaks the call that was refused.
  static Future<AppFailure> report(AppFailure failure) async {
    final handler = _handler;
    if (handler == null ||
        failure is! ConflictFailure ||
        failure.code != ConflictCodes.accountDeleted) {
      return failure;
    }
    bool ended;
    try {
      ended = await handler(failure);
    } on Object {
      // The refusal still reaches the screen; the next call tries again.
      ended = false;
    }
    return ended
        ? UnauthenticatedFailure(cause: failure, stackTrace: failure.stackTrace)
        : failure;
  }
}

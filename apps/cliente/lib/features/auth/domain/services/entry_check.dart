import 'package:horelia_core/horelia_core.dart';

/// Where the entry check is, for the screen that hosts it.
enum EntryCheckStage {
  /// Not checking.
  idle,

  /// Checking without asking anything (almost always).
  invisible,

  /// The check asks something of her: the screen shows it in a sheet,
  /// reachable by keyboard and screen reader (FR-030).
  challenge,
}

/// The codes of the failures of the entry check.
abstract final class EntryCheckCodes {
  /// The check did not answer in time, or answered with an error: "Não
  /// conseguimos confirmar agora. Tente de novo em instantes."
  static const String failed = 'entry_check_failed';

  /// She closed the challenge: back to the form, with no message.
  static const String cancelled = 'entry_check_cancelled';

  /// The Auth refused the token (`captcha_failed`, ADR-0039), which says
  /// the same to her as [failed].
  static const String refusedByServer = 'captcha_failed';

  /// Whether [failure] is the entry check failing, by the app or by the
  /// server.
  static bool isFailure(AppFailure failure) => switch (failure) {
    ConflictFailure(code: failed) => true,
    ServerFailure(code: refusedByServer) => true,
    _ => false,
  };
}

/// The check that a person, not a program, asks for the code by e-mail
/// (Turnstile, spec 010, FR-030, ADR-0039). Only the request of the code
/// needs it: checking the code does not (T006).
abstract interface class EntryCheck {
  /// Whether this build checks; off, [token] answers null right away and
  /// the code is asked for as before.
  bool get enabled;

  /// The stage now, and every change from now on.
  EntryCheckStage get stage;
  Stream<EntryCheckStage> get stages;

  /// A new token, good for one request. Null when the check is off.
  /// Fails with `ConflictFailure(code: EntryCheckCodes.failed)` when the
  /// check errs or takes too long, and with [EntryCheckCodes.cancelled]
  /// when she closes the challenge. A second call while one is on its way
  /// waits for the same answer.
  Future<Result<String?>> token();

  /// She closed the challenge: the token on its way fails as cancelled.
  void cancel();
}

/// The entry check of a build without the keys: nothing is checked.
class NoEntryCheck implements EntryCheck {
  const NoEntryCheck();

  @override
  bool get enabled => false;

  @override
  EntryCheckStage get stage => EntryCheckStage.idle;

  @override
  Stream<EntryCheckStage> get stages => const Stream.empty();

  @override
  Future<Result<String?>> token() async => const Success(null);

  @override
  void cancel() {}
}

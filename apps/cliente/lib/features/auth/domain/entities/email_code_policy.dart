/// The rules of the six-digit code by e-mail that the app shows (spec 003,
/// FR-010). The server decides; these mirror Supabase Auth
/// (contracts/auth-config.md).
abstract final class EmailCodePolicy {
  /// The wait before a new code can be asked: the `max_frequency` of the
  /// Auth (60 s).
  static const Duration resendInterval = Duration(seconds: 60);

  /// How many digits the code has.
  static const int length = 6;
}

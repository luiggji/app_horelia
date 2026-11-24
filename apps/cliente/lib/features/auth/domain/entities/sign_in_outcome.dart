/// How a sign-in ended (spec 003, contracts/app.md).
enum SignInOutcome {
  /// Signed in with a complete profile: the destination comes next.
  signedIn,

  /// Signed in, and the sign-up (name and mobile) comes next.
  needsProfile,

  /// She closed the window of Google or Apple: back to the entry screen,
  /// with no message (FR-015). The code by e-mail never ends like this.
  cancelled,
}

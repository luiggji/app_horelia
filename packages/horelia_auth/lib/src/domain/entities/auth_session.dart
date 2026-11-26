/// Who is using the app (spec 003, data-model, "Ciclos").
enum AuthSession {
  /// Nobody yet: the app opens on the entry screen.
  none,

  /// "Continuar como convidada": browses, but signs in to book, save and
  /// review.
  guest,

  /// Signed in, with the sign-up still to finish (name and mobile): the
  /// sign-up screen comes next, and the rest of the app sees a guest
  /// (FR-019).
  needsProfile,

  /// Signed in, with a complete profile.
  signedIn,
}

/// How the person signed in, to mark the "Último acesso" button.
enum SignInMethod {
  /// Google.
  google,

  /// Apple (iPhone only, ADR-0011).
  apple,

  /// The six-digit code by e-mail.
  emailCode,
}

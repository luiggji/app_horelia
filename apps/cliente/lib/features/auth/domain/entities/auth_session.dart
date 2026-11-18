/// Who is using the app.
enum AuthSession {
  /// Nobody yet: the app opens on the welcome screens.
  none,

  /// "Continuar como convidada": browses, but signs in to book, save and
  /// review.
  guest,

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

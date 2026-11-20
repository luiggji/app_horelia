/// How a tap on the heart ended, for the screen that asked.
enum FavoriteToggle {
  /// Saved or removed.
  done,

  /// A guest tapped it: saving needs an account, so the sign-in comes.
  needsSignIn,

  /// It could not be saved; the heart went back to what it was.
  failed,
}

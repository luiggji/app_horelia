/// Where the app goes when the splash ends.
enum StartDestination {
  /// The entry screen (CLI-03): nobody is using the app yet.
  entry,

  /// The sign-up (CLI-05): signed in, with the name and mobile still to
  /// fill (FR-019).
  signUp,

  /// The Início tab, for a guest or a signed-in client.
  home,
}

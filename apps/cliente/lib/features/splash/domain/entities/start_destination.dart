/// Where the app goes when the splash ends.
enum StartDestination {
  /// The entry screen (CLI-03): nobody is using the app yet.
  entry,

  /// The Início tab, for a guest or a signed-in client.
  home,
}

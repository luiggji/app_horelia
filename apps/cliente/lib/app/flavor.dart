/// The environment the app was built for. Each one has its own Supabase
/// project, its own config file and, on Android, its own app id, so the
/// three can live on the same phone.
enum AppFlavor {
  /// Local development, against the local Supabase.
  dev,

  /// Staging, for internal testers.
  stg,

  /// Production, the store app.
  prod;

  /// Whether the app marks the screen with the environment name, so a test
  /// build is never mistaken for the real one.
  bool get showsEnvironment => this != prod;
}

/// The environment the app was built for. Each one has its own Supabase
/// project and its own config file (`config/<flavor>.json`).
enum AppFlavor {
  /// Local development.
  dev,

  /// Staging: the beta salons and the internal tests (ADR-0021).
  stg,

  /// Production.
  prod;

  /// Whether the app marks the screen with the environment name, so a test
  /// build is never mistaken for the real one.
  bool get showsEnvironment => this != prod;

  /// Whether a build of this flavor is published to salons, so it must run on
  /// the real data and never on the demonstration (spec 005, T147).
  bool get requiresRealData => this != dev;
}

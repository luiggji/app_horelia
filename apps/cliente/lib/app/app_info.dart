/// What the app says about itself.
abstract final class AppInfo {
  /// The version shown in Perfil ("Sobre a Horélia"). The build can pass
  /// `--dart-define=APP_VERSION=<version>`; reading it from the installed
  /// package comes with the release work.
  static const String version = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '0.1.0',
  );
}

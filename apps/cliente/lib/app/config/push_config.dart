import 'package:flutter/foundation.dart';

/// The keys of the push service (Firebase Cloud Messaging), read from the
/// build config file (`--dart-define-from-file=config/<flavor>.json`; spec
/// 006, research R1).
///
/// They are public values: they ship inside the app, as the keys of
/// Supabase and Sentry do. A build without any one of the four has no push
/// and runs as before (FR-011).
@immutable
class PushConfig {
  const PushConfig({
    this.apiKey,
    this.appId,
    this.projectId,
    this.messagingSenderId,
  });

  /// Builds the config from raw values, turning blank ones into `null`.
  factory PushConfig.fromValues({
    String apiKey = '',
    String appId = '',
    String projectId = '',
    String messagingSenderId = '',
  }) => PushConfig(
    apiKey: _orNull(apiKey),
    appId: _orNull(appId),
    projectId: _orNull(projectId),
    messagingSenderId: _orNull(messagingSenderId),
  );

  /// Reads the four keys from the build defines.
  ///
  /// The analyzer sees each define as empty, the default; the build may not.
  // ignore_for_file: avoid_redundant_argument_values
  factory PushConfig.fromEnvironment() => PushConfig.fromValues(
    apiKey: const String.fromEnvironment(apiKeyKey),
    appId: const String.fromEnvironment(appIdKey),
    projectId: const String.fromEnvironment(projectIdKey),
    messagingSenderId: const String.fromEnvironment(messagingSenderIdKey),
  );

  static const String apiKeyKey = 'FIREBASE_API_KEY';
  static const String appIdKey = 'FIREBASE_APP_ID';
  static const String projectIdKey = 'FIREBASE_PROJECT_ID';
  static const String messagingSenderIdKey = 'FIREBASE_MESSAGING_SENDER_ID';

  final String? apiKey;
  final String? appId;
  final String? projectId;
  final String? messagingSenderId;

  /// Whether this build can receive push: all four keys are there.
  bool get enabled =>
      apiKey != null &&
      appId != null &&
      projectId != null &&
      messagingSenderId != null;

  static String? _orNull(String value) {
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  /// Never prints the keys.
  @override
  String toString() => 'PushConfig(enabled: $enabled)';
}

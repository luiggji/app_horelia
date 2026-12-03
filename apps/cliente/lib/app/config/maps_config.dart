import 'package:flutter/foundation.dart';

/// Where the app runs, for the key of the real map.
enum MapsPlatform {
  android,
  ios,
  web,
  other;

  /// The platform of this build.
  static MapsPlatform get current {
    if (kIsWeb) return MapsPlatform.web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => MapsPlatform.android,
      TargetPlatform.iOS => MapsPlatform.ios,
      _ => MapsPlatform.other,
    };
  }
}

/// Whether this build has the key of the real map of Descobrir (spec 004,
/// US-030, ADR-0028), read from the build config file
/// (`--dart-define-from-file=config/<flavor>.json`).
///
/// One key per platform: `GOOGLE_MAPS_ANDROID_KEY`, `GOOGLE_MAPS_IOS_KEY` and
/// `GOOGLE_MAPS_WEB_KEY`. The map SDK reads the key itself (on Android, from
/// the manifest, which Gradle fills from the same define); the app only needs
/// to know whether there is one. Without it, the switch between the list and
/// the map is hidden (Q11). The values are never logged nor printed.
@immutable
class MapsConfig {
  const MapsConfig({
    this.hasAndroidKey = false,
    this.hasIosKey = false,
    this.hasWebKey = false,
    this.platform = MapsPlatform.other,
  });

  /// Builds the config from the raw keys; a blank key is no key.
  factory MapsConfig.fromValues({
    String androidKey = '',
    String iosKey = '',
    String webKey = '',
    MapsPlatform platform = MapsPlatform.other,
  }) => MapsConfig(
    hasAndroidKey: androidKey.trim().isNotEmpty,
    hasIosKey: iosKey.trim().isNotEmpty,
    hasWebKey: webKey.trim().isNotEmpty,
    platform: platform,
  );

  /// Reads the three keys from the build defines, for this platform.
  ///
  /// The analyzer sees each define as empty, the default; the build may not.
  // ignore_for_file: avoid_redundant_argument_values
  factory MapsConfig.fromEnvironment() => MapsConfig.fromValues(
    androidKey: const String.fromEnvironment(androidKeyKey),
    iosKey: const String.fromEnvironment(iosKeyKey),
    webKey: const String.fromEnvironment(webKeyKey),
    platform: MapsPlatform.current,
  );

  static const String androidKeyKey = 'GOOGLE_MAPS_ANDROID_KEY';
  static const String iosKeyKey = 'GOOGLE_MAPS_IOS_KEY';
  static const String webKeyKey = 'GOOGLE_MAPS_WEB_KEY';

  final bool hasAndroidKey;
  final bool hasIosKey;
  final bool hasWebKey;

  /// Where this build runs.
  final MapsPlatform platform;

  /// Whether the real map can be shown here.
  ///
  /// Only Android reads its key so far (Gradle puts it in the manifest). The
  /// iPhone (`xcconfig` generated at build time) and the web (the script of
  /// the Maps before the app starts) are not wired yet, so the map stays off
  /// there even with a key, instead of opening a map that fails.
  bool get available => switch (platform) {
    MapsPlatform.android => hasAndroidKey,
    MapsPlatform.ios || MapsPlatform.web || MapsPlatform.other => false,
  };

  @override
  bool operator ==(Object other) =>
      other is MapsConfig &&
      other.hasAndroidKey == hasAndroidKey &&
      other.hasIosKey == hasIosKey &&
      other.hasWebKey == hasWebKey &&
      other.platform == platform;

  @override
  int get hashCode =>
      Object.hash(hasAndroidKey, hasIosKey, hasWebKey, platform);

  @override
  String toString() =>
      'MapsConfig(android: $hasAndroidKey, ios: $hasIosKey, web: $hasWebKey, '
      'platform: ${platform.name})';
}

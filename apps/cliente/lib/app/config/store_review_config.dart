import 'package:flutter/foundation.dart';

/// Whether this build may ask the system for the store review dialog after
/// a good review (spec 007, US-077, research R14), read from the build
/// config file (`--dart-define-from-file=config/<flavor>.json`).
///
/// Off unless `STORE_REVIEW_ENABLED` is `true`: a build without the field,
/// or with anything else in it, never asks (US-077, scenario 5).
@immutable
class StoreReviewConfig {
  const StoreReviewConfig({this.enabled = false});

  /// Builds the config from the raw [value] of the define: only `true`
  /// (any case, around spaces) turns it on.
  factory StoreReviewConfig.fromValue(String value) =>
      StoreReviewConfig(enabled: value.trim().toLowerCase() == 'true');

  /// Reads `STORE_REVIEW_ENABLED` from the build defines.
  factory StoreReviewConfig.fromEnvironment() =>
      StoreReviewConfig.fromValue(const String.fromEnvironment(enabledKey));

  static const String enabledKey = 'STORE_REVIEW_ENABLED';

  /// Whether the store review dialog may be asked for.
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      other is StoreReviewConfig && other.enabled == enabled;

  @override
  int get hashCode => enabled.hashCode;

  @override
  String toString() => 'StoreReviewConfig(enabled: $enabled)';
}

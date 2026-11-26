import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';

/// The location of the phone (spec 004, ADR-0028, part 2): asks "while
/// using the app" (Android takes the approximate one), reads the current
/// position once, at most in [timeLimit], and rounds it to three decimal
/// places before anything else sees it. No tracking in the background, and
/// nothing is logged, kept on the phone or sent to Sentry or PostHog
/// (FR-046, SC-011).
class DeviceLocationService {
  DeviceLocationService({GeolocatorPlatform? platform})
    : _platform = platform ?? GeolocatorPlatform.instance;

  final GeolocatorPlatform _platform;

  static const Duration timeLimit = Duration(seconds: 5);

  /// Three decimal places, about 110 m.
  static double round(double degrees) =>
      (degrees * 1000).roundToDouble() / 1000;

  /// Whether the client already allowed it.
  Future<bool> isGranted() async {
    try {
      return _granted(await _platform.checkPermission());
    } on Object {
      return false;
    }
  }

  /// Asks the phone; true when she allowed it, even only the approximate
  /// one. A refusal, or a phone that cannot ask, is false.
  Future<bool> request() async {
    try {
      final current = await _platform.checkPermission();
      if (_granted(current)) return true;
      if (current == LocationPermission.deniedForever) return false;
      return _granted(await _platform.requestPermission());
    } on Object {
      return false;
    }
  }

  /// Where she is now, rounded; null when not allowed, with the location
  /// off, after [timeLimit] or on any error. It never asks.
  Future<GeoPosition?> current() async {
    try {
      if (!await isGranted()) return null;
      if (!await _platform.isLocationServiceEnabled()) return null;
      final position = await _platform
          .getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: timeLimit,
            ),
          )
          .timeout(timeLimit);
      return GeoPosition(
        latitude: round(position.latitude),
        longitude: round(position.longitude),
      );
    } on Object {
      return null;
    }
  }

  static bool _granted(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;
}

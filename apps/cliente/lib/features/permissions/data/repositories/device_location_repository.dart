import 'package:horelia_cliente/features/permissions/data/services/device_location_service.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [LocationRepository] of the phone. The position is read again after
/// [maxAge], so a list and the profile opened after it agree, without
/// waiting for the location each time; it lives only in memory and goes
/// with the app (FR-046).
class DeviceLocationRepository implements LocationRepository {
  DeviceLocationRepository(
    this._service, {
    this._clock = const SystemClock(),
    this.maxAge = const Duration(minutes: 5),
  });

  final DeviceLocationService _service;
  final Clock _clock;
  final Duration maxAge;

  GeoPosition? _last;
  DateTime? _readAt;

  @override
  Future<GeoPosition?> currentPosition() async {
    final now = _clock.nowUtc();
    final readAt = _readAt;
    if (readAt != null && now.difference(readAt) < maxAge) return _last;
    _last = await _service.current();
    _readAt = now;
    return _last;
  }

  /// Forgets the last reading: after she allows the location, the next
  /// search reads it.
  void forget() {
    _last = null;
    _readAt = null;
  }
}

import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';

/// Where the client is, when she allowed it (spec 004, US-026, Q10a). A
/// refusal, a phone with the location off or a reading that takes too long
/// all answer null: the search falls back to the default city, which is an
/// answer, not a failure.
abstract interface class LocationRepository {
  Future<GeoPosition?> currentPosition();
}

/// [LocationRepository] that never knows: the demonstration, and the real
/// catalog until the phone is asked (T075).
class UnknownLocationRepository implements LocationRepository {
  const UnknownLocationRepository();

  @override
  Future<GeoPosition?> currentPosition() async => null;
}

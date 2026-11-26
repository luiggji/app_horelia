import 'package:freezed_annotation/freezed_annotation.dart';

part 'geo_position.freezed.dart';

/// Where the client is, in degrees, already rounded to three decimal places
/// (about 110 m) before any use (FR-046, ADR-0028). Never logged, never
/// stored.
@freezed
abstract class GeoPosition with _$GeoPosition {
  const factory GeoPosition({
    required double latitude,
    required double longitude,
  }) = _GeoPosition;

  const GeoPosition._();

  // No coordinates in text: a log line never carries where she is.
  @override
  String toString() => 'GeoPosition';
}

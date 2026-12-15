import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'place_summary.freezed.dart';

/// What the cards of Início and Descobrir show about an establishment
/// (spec 002, data-model.md). The profile of the place has the rest.
@freezed
abstract class PlaceSummary with _$PlaceSummary {
  const factory PlaceSummary({
    required String id,

    /// The address of its profile: `/places/<slug>`.
    required String slug,
    required String name,

    /// The types of service it offers, in the order shown on the card.
    required List<String> nicheNames,

    /// Where its cover photo is: an asset path or a URL.
    required String coverRef,
    required int reviewCount,

    /// Null while the salon has no point on the map: it stays in the lists
    /// and out of the map.
    double? latitude,
    double? longitude,

    /// How far it is from the client, in meters; null when her location is
    /// not known (Q10a).
    int? distanceMeters,

    /// From 1 to 5; null while it has no reviews.
    double? rating,

    /// The next time it can attend, in its own time zone; null when the
    /// agenda is full or closed.
    ZonedDateTime? nextFreeSlot,

    /// Saved by this client.
    @Default(false) bool isFavorite,
  }) = _PlaceSummary;

  const PlaceSummary._();

  /// Whether it has a point on the map.
  bool get onMap => latitude != null && longitude != null;
}

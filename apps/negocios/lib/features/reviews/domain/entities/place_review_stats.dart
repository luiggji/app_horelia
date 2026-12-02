import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';

part 'place_review_stats.freezed.dart';

/// A highlight and how many reviews on the air praised it.
@freezed
abstract class HighlightCount with _$HighlightCount {
  const factory HighlightCount({
    required ReviewHighlight highlight,
    required int count,
  }) = _HighlightCount;
}

/// What the clients see about the reviews of the salon (the public read of
/// its place, `get_public_place_reviews`): the reviews for each number of
/// stars and the highlights most praised, plus the salon's time zone.
@freezed
abstract class PlaceReviewStats with _$PlaceReviewStats {
  const factory PlaceReviewStats({
    /// Reviews with 5, 4, 3, 2 and 1 stars; null below the threshold of 3.
    List<int>? starCounts,
    @Default(<HighlightCount>[]) List<HighlightCount> topHighlights,

    /// The salon's zone, when the read brings one this app knows.
    EstablishmentTimeZone? zone,
  }) = _PlaceReviewStats;

  const PlaceReviewStats._();

  /// The share of each number of stars, from 5 to 1, each 0 to 1; null
  /// without the counts.
  List<double>? get shares {
    final counts = starCounts;
    if (counts == null || counts.length != 5) return null;
    final total = counts.fold<int>(0, (sum, count) => sum + count);
    if (total == 0) return null;
    return [for (final count in counts) count / total];
  }
}

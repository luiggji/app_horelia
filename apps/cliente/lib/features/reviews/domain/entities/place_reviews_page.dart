import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_author.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_reply.dart';
import 'package:horelia_core/horelia_core.dart';

part 'place_reviews_page.freezed.dart';

/// A review on the profile of a place, as everyone sees it (FR-023): never
/// with who wrote it beyond "Juliana M.", nor the professional.
@freezed
abstract class PublicReview with _$PublicReview {
  const factory PublicReview({
    required String id,

    /// "Juliana M.".
    required String authorName,

    /// In the time zone of the place.
    required ZonedDateTime publishedAt,

    /// From 1 to 5.
    required int rating,

    /// "JM"; drawn from the name when the answer does not bring them.
    String? initials,
    @Default(<String>[]) List<String> serviceNames,
    @Default(<ReviewHighlight>[]) List<ReviewHighlight> highlights,
    @Default(<ReviewPhoto>[]) List<ReviewPhoto> photos,
    String? body,
    ReviewReply? reply,
  }) = _PublicReview;

  const PublicReview._();

  /// The letters of the circle beside the name.
  String get authorInitials {
    final given = initials?.trim();
    return given == null || given.isEmpty
        ? ReviewAuthor.initialsOf(authorName)
        : given;
  }
}

/// How many reviews marked one highlight: "Pontualidade (32)".
@freezed
abstract class HighlightCount with _$HighlightCount {
  const factory HighlightCount({
    required ReviewHighlight highlight,
    required int count,
  }) = _HighlightCount;
}

/// The rating of a place, only from 3 reviews on (answer 5).
@freezed
abstract class RatingSummary with _$RatingSummary {
  const factory RatingSummary({
    /// From 1 to 5, with one decimal place.
    required double average,
    required int count,

    /// How many gave 5, 4, 3, 2 and 1 stars, in this order.
    required List<int> starCounts,

    /// "As clientes destacam", the most marked first.
    @Default(<HighlightCount>[]) List<HighlightCount> topHighlights,
  }) = _RatingSummary;

  const RatingSummary._();

  /// The share of reviews with 5, 4, 3, 2 and 1 stars, each from 0 to 1.
  List<double> get starShares => [
    for (final stars in starCounts)
      if (count == 0) 0 else stars / count,
  ];
}

/// One page of the reviews of a place (CLI-24), the latest first.
@freezed
abstract class PlaceReviewsPage with _$PlaceReviewsPage {
  const factory PlaceReviewsPage({
    /// Null while the place has fewer than 3 reviews on the air.
    required RatingSummary? summary,

    /// The filters with reviews; "Todas" and "Com fotos" always come.
    required List<ReviewFilterOption> filters,
    required List<PublicReview> reviews,

    /// How many reviews are on the air, even below 3: the title of the tab.
    required int totalLive,

    /// Where the next page starts; null on the last one.
    String? nextCursor,

    /// The color of the place, as 0xAARRGGBB, for the border of the reply
    /// (DS-02); null when it chose none.
    int? accentColor,
  }) = _PlaceReviewsPage;

  const PlaceReviewsPage._();

  /// There is a page after this one.
  bool get hasMore => nextCursor != null;

  /// The place has no review on the air.
  bool get isEmpty => totalLive == 0;
}

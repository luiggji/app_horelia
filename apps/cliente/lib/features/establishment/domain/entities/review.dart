import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';

part 'review.freezed.dart';

/// What a client wrote about a place after being attended there (spec 002,
/// data-model.md; CLI-24). The rating is of the place, never of the
/// professional.
@freezed
abstract class Review with _$Review {
  const factory Review({
    required String id,

    /// Her first name and the initial of the last: "Juliana M."
    required String authorName,

    /// From 1 to 5.
    required int rating,
    required String text,

    /// The service she did: "Manicure em gel".
    required String serviceName,

    /// The type of that service: "Unhas".
    required String category,

    /// When she wrote it, in UTC.
    required DateTime createdAt,
    @Default(<PlacePhoto>[]) List<PlacePhoto> photos,

    /// What the salon answered.
    String? reply,
  }) = _Review;
}

/// The reviews of a place with their summary (CLI-24).
@freezed
abstract class PlaceReviews with _$PlaceReviews {
  const factory PlaceReviews({
    /// How many reviews the place has; [reviews] may bring only the latest.
    required int total,

    /// How many of them gave 5, 4, 3, 2 and 1 stars, in this order.
    required List<int> starCounts,
    required List<Review> reviews,

    /// The average, from 1 to 5; null while there is no review.
    double? average,
  }) = _PlaceReviews;

  const PlaceReviews._();

  /// A place nobody reviewed yet.
  static const PlaceReviews none = PlaceReviews(
    total: 0,
    starCounts: [0, 0, 0, 0, 0],
    reviews: [],
  );

  /// Whether nobody reviewed the place yet.
  bool get isEmpty => total == 0 || reviews.isEmpty;

  /// The share of reviews with 5, 4, 3, 2 and 1 stars, each from 0 to 1.
  List<double> get starShares => [
    for (final count in starCounts)
      if (total == 0) 0 else count / total,
  ];

  /// The types of service the reviews are about, in the order they appear.
  List<String> get categories {
    final seen = <String>[];
    for (final review in reviews) {
      if (!seen.contains(review.category)) seen.add(review.category);
    }
    return seen;
  }
}

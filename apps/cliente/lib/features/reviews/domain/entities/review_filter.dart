import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_filter.freezed.dart';

/// A filter of the reviews of a place (CLI-24): all, with photos, or the
/// code of a niche. The database says which ones exist (`filters`).
@freezed
abstract class ReviewFilter with _$ReviewFilter {
  /// The filter of [code], as the database names it.
  const factory ReviewFilter(String code) = _ReviewFilter;

  const ReviewFilter._();

  /// "Todas".
  static const ReviewFilter all = ReviewFilter('all');

  /// "Com fotos".
  static const ReviewFilter photos = ReviewFilter('photos');

  /// Neither "Todas" nor "Com fotos": a niche, such as "unhas".
  bool get isNiche => this != all && this != photos;
}

/// One filter the place offers, with how many reviews it shows.
@freezed
abstract class ReviewFilterOption with _$ReviewFilterOption {
  const factory ReviewFilterOption({
    required ReviewFilter filter,
    required int count,

    /// The name of the niche ("Unhas"); null for "Todas" and "Com fotos",
    /// which the app names.
    String? name,
  }) = _ReviewFilterOption;
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_photo.freezed.dart';

/// A photo of a review, with the address of each of its two versions.
@freezed
abstract class ReviewPhoto with _$ReviewPhoto {
  const factory ReviewPhoto({
    /// The large version, up to 2048 px.
    required String url,

    /// The small version, up to 800 px, for the thumbnails.
    required String smallUrl,
    required int width,
    required int height,

    /// Null in the public reads, which never say which photo is which.
    String? id,

    /// Taken down by Horélia; only the author sees it, marked as such.
    @Default(false) bool takenDown,
  }) = _ReviewPhoto;
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'professional.freezed.dart';

/// A photo of a work done by a professional (CLI-23). When it points to a
/// service, the client can book the same.
@freezed
abstract class PortfolioItem with _$PortfolioItem {
  const factory PortfolioItem({
    required String id,

    /// An asset path or a URL.
    required String imageRef,

    /// What was done: "Penteado meio preso".
    required String title,

    /// The same in one word, over the small photo: "Penteado".
    String? tag,

    /// What the photo shows, for screen readers.
    String? description,

    /// A larger version for the full screen; [imageRef] when null.
    String? largeImageRef,

    /// The service of the place this work is.
    String? serviceId,
  }) = _PortfolioItem;
}

/// Who attends at a place (spec 002, data-model.md; CLI-22, CLI-23). She has
/// no rating of her own: the stars belong to the place (CLAUDE.md, section 8).
@freezed
abstract class Professional with _$Professional {
  const factory Professional({
    required String id,
    required String placeId,
    required String name,

    /// What she does, in short: "Cabeleireira · cor e cachos".
    required String role,
    required String bio,

    /// The services of the place she does.
    required List<String> serviceIds,

    /// The longer version of [role] for her own page; [role] when null.
    String? fullRole,

    /// An asset path or a URL; null while she has no photo.
    String? photoRef,
    @Default(<PortfolioItem>[]) List<PortfolioItem> portfolio,

    /// Her next free time, in the zone of the place; null when her agenda
    /// is full.
    ZonedDateTime? nextFreeSlot,
  }) = _Professional;

  const Professional._();

  /// The first letters of her first and last names, for when there is no
  /// photo.
  String get initials => initialsOf(name);
}

/// The first letters of the first and the last word of [name], in upper
/// case: "Juliana M." gives "JM".
String initialsOf(String name) {
  final words = [
    for (final word in name.trim().split(RegExp(r'\s+')))
      if (word.isNotEmpty) word,
  ];
  if (words.isEmpty) return '';
  final first = words.first.substring(0, 1);
  final last = words.length > 1 ? words.last.substring(0, 1) : '';
  return (first + last).toUpperCase();
}

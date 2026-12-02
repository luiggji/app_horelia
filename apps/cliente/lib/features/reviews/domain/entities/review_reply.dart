import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'review_reply.freezed.dart';

/// What the salon answered to a review (US-075), under it.
@freezed
abstract class ReviewReply with _$ReviewReply {
  const factory ReviewReply({
    required String body,

    /// "Resposta do {name}".
    required String establishmentName,

    /// When it was written or last edited, in the time zone of the place.
    required ZonedDateTime updatedAt,
    @Default(false) bool edited,
  }) = _ReviewReply;
}

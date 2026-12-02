import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';

part 'review_models.freezed.dart';

/// The answers of the review functions for the client (spec 007,
/// contracts/rpc-cliente.md, "Avaliar" and "Avaliações do lugar"). Each
/// reads its JSON; a field missing or of another type throws a
/// [FormatException], which `guardSupabase` turns into an
/// `UnexpectedFailure`.

/// A photo of a review: its two paths in the bucket `review-media`.
@freezed
abstract class ReviewPhotoDto with _$ReviewPhotoDto {
  const factory ReviewPhotoDto({
    required String path,
    required int width,
    required int height,
    String? id,
    String? smallPath,
    @Default(false) bool takenDown,
  }) = _ReviewPhotoDto;

  factory ReviewPhotoDto.read(Map<String, Object?> json) => ReviewPhotoDto(
    id: JsonFields.optionalText(json, 'id'),
    path: JsonFields.text(json, 'path'),
    smallPath: JsonFields.optionalText(json, 'small_path'),
    width: JsonFields.integer(json, 'width'),
    height: JsonFields.integer(json, 'height'),
    takenDown: JsonFields.flag(json, 'taken_down', fallback: false),
  );
}

/// The reply of the salon under a review.
@freezed
abstract class ReviewReplyDto with _$ReviewReplyDto {
  const factory ReviewReplyDto({
    required String body,
    required String establishmentName,
    required DateTime updatedAt,
    @Default(false) bool edited,
  }) = _ReviewReplyDto;

  factory ReviewReplyDto.read(Map<String, Object?> json) => ReviewReplyDto(
    body: JsonFields.text(json, 'body'),
    establishmentName: JsonFields.text(json, 'establishment_name'),
    updatedAt: JsonFields.instant(json, 'updated_at'),
    edited: JsonFields.flag(json, 'edited', fallback: false),
  );

  /// The reply under [key] of [json], or null.
  static ReviewReplyDto? optional(Map<String, Object?> json, String key) =>
      json[key] == null
      ? null
      : ReviewReplyDto.read(JsonFields.object(json[key], key));
}

/// A review of the client in the `author` shape: the answer of
/// `submit_review` and the `review` of `get_review_context`.
@freezed
abstract class AuthorReviewDto with _$AuthorReviewDto {
  const factory AuthorReviewDto({
    required String id,
    required String appointmentId,

    /// `published`, `replaced`, `cancelled_no_show` or `taken_down`.
    required String status,
    required int rating,
    required String authorName,
    required DateTime publishedAt,
    @Default(<String>[]) List<String> highlights,
    @Default(<String>[]) List<String> serviceNames,
    @Default(<ReviewPhotoDto>[]) List<ReviewPhotoDto> photos,
    String? body,
    String? replacedReviewId,
    String? takenDownReason,
    DateTime? replacedByPublishedAt,
    ReviewReplyDto? reply,
    @Default(false) bool storePromptEligible,
  }) = _AuthorReviewDto;

  factory AuthorReviewDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'review');
    return AuthorReviewDto(
      id: JsonFields.text(json, 'id'),
      appointmentId: JsonFields.text(json, 'appointment_id'),
      status: JsonFields.text(json, 'status'),
      rating: JsonFields.integer(json, 'rating'),
      authorName: JsonFields.text(json, 'author_name'),
      publishedAt: JsonFields.instant(json, 'published_at'),
      highlights: texts(json, 'highlights'),
      serviceNames: texts(json, 'service_names'),
      photos: [
        for (final photo in JsonFields.objects(json, 'photos'))
          ReviewPhotoDto.read(photo),
      ],
      body: JsonFields.optionalText(json, 'body'),
      replacedReviewId: JsonFields.optionalText(json, 'replaced_review_id'),
      takenDownReason: JsonFields.optionalText(json, 'taken_down_reason'),
      replacedByPublishedAt: JsonFields.optionalInstant(
        json,
        'replaced_by_published_at',
      ),
      reply: ReviewReplyDto.optional(json, 'reply'),
      storePromptEligible: JsonFields.flag(
        json,
        'store_prompt_eligible',
        fallback: false,
      ),
    );
  }
}

/// The place in the answer of `get_review_context`.
@freezed
abstract class ReviewPlaceDto with _$ReviewPlaceDto {
  const factory ReviewPlaceDto({
    required String id,
    required String slug,
    required String name,
    required String initials,

    /// The IANA zone of the place.
    required String timezone,

    /// `#RRGGBB`.
    String? accentColor,

    /// The small version of the logo in the bucket of the catalog, or the
    /// large one when it has none.
    String? logoPath,
  }) = _ReviewPlaceDto;

  factory ReviewPlaceDto.read(Map<String, Object?> json) {
    final logo = json['logo'] == null
        ? null
        : JsonFields.object(json['logo'], 'logo');
    return ReviewPlaceDto(
      id: JsonFields.text(json, 'id'),
      slug: JsonFields.optionalText(json, 'slug') ?? '',
      name: JsonFields.text(json, 'name'),
      initials: JsonFields.optionalText(json, 'initials') ?? '',
      timezone: JsonFields.text(json, 'timezone'),
      accentColor: JsonFields.optionalText(json, 'accent_color'),
      logoPath: logo == null
          ? null
          : JsonFields.optionalText(logo, 'small_path') ??
                JsonFields.optionalText(logo, 'path'),
    );
  }
}

/// The answer of `get_review_context`.
@freezed
abstract class ReviewContextDto with _$ReviewContextDto {
  const factory ReviewContextDto({
    required String appointmentId,

    /// `can_review`, `reviewed`, `not_yet`, `not_allowed` or
    /// `window_closed`.
    required String state,
    required ReviewPlaceDto place,
    @Default(<String>[]) List<String> services,
    DateTime? deadline,
    AuthorReviewDto? review,
  }) = _ReviewContextDto;

  factory ReviewContextDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'review context');
    return ReviewContextDto(
      appointmentId: JsonFields.text(json, 'appointment_id'),
      state: JsonFields.text(json, 'state'),
      place: ReviewPlaceDto.read(JsonFields.object(json['place'], 'place')),
      services: texts(json, 'services'),
      deadline: JsonFields.optionalInstant(json, 'deadline'),
      review: json['review'] == null
          ? null
          : AuthorReviewDto.read(json['review']),
    );
  }
}

/// The answer of `delete_my_review`.
@freezed
abstract class DeletedReviewDto with _$DeletedReviewDto {
  const factory DeletedReviewDto({
    required String appointmentId,
    required bool canReview,
  }) = _DeletedReviewDto;

  factory DeletedReviewDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'deleted review');
    return DeletedReviewDto(
      appointmentId: JsonFields.text(json, 'appointment_id'),
      canReview: JsonFields.flag(json, 'can_review', fallback: false),
    );
  }
}

/// A review in the public shape of `get_public_place_reviews`.
@freezed
abstract class PublicReviewDto with _$PublicReviewDto {
  const factory PublicReviewDto({
    required String id,
    required String authorName,
    required DateTime publishedAt,
    required int rating,
    String? initials,
    @Default(<String>[]) List<String> serviceNames,
    @Default(<String>[]) List<String> highlights,
    @Default(<ReviewPhotoDto>[]) List<ReviewPhotoDto> photos,
    String? body,
    ReviewReplyDto? reply,
  }) = _PublicReviewDto;

  factory PublicReviewDto.read(Map<String, Object?> json) => PublicReviewDto(
    id: JsonFields.text(json, 'id'),
    authorName: JsonFields.text(json, 'author_name'),
    publishedAt: JsonFields.instant(json, 'published_at'),
    rating: JsonFields.integer(json, 'rating'),
    initials: JsonFields.optionalText(json, 'initials'),
    serviceNames: texts(json, 'service_names'),
    highlights: texts(json, 'highlights'),
    photos: [
      for (final photo in JsonFields.objects(json, 'photos'))
        ReviewPhotoDto.read(photo),
    ],
    body: JsonFields.optionalText(json, 'body'),
    reply: ReviewReplyDto.optional(json, 'reply'),
  );
}

/// A highlight with how many reviews marked it.
@freezed
abstract class HighlightCountDto with _$HighlightCountDto {
  const factory HighlightCountDto({required String code, required int count}) =
      _HighlightCountDto;

  factory HighlightCountDto.read(Map<String, Object?> json) =>
      HighlightCountDto(
        code: JsonFields.text(json, 'code'),
        count: JsonFields.integer(json, 'count'),
      );
}

/// The `summary` of `get_public_place_reviews`.
@freezed
abstract class RatingSummaryDto with _$RatingSummaryDto {
  const factory RatingSummaryDto({
    required int count,
    required int totalLive,
    double? average,
    List<int>? starCounts,
    List<HighlightCountDto>? topHighlights,
  }) = _RatingSummaryDto;

  factory RatingSummaryDto.read(Map<String, Object?> json) => RatingSummaryDto(
    count: JsonFields.optionalInteger(json, 'count') ?? 0,
    totalLive: JsonFields.optionalInteger(json, 'total_live') ?? 0,
    average: decimal(json, 'average'),
    starCounts: json['star_counts'] == null
        ? null
        : [
            for (final count in JsonFields.list(json, 'star_counts'))
              if (count is num) count.toInt(),
          ],
    topHighlights: json['top_highlights'] == null
        ? null
        : [
            for (final item in JsonFields.objects(json, 'top_highlights'))
              HighlightCountDto.read(item),
          ],
  );
}

/// One filter of `get_public_place_reviews`.
@freezed
abstract class ReviewFilterDto with _$ReviewFilterDto {
  const factory ReviewFilterDto({
    required String code,
    required int count,
    String? name,
  }) = _ReviewFilterDto;

  factory ReviewFilterDto.read(Map<String, Object?> json) => ReviewFilterDto(
    code: JsonFields.text(json, 'code'),
    count: JsonFields.optionalInteger(json, 'count') ?? 0,
    name: JsonFields.optionalText(json, 'name'),
  );
}

/// The answer of `get_public_place_reviews`.
@freezed
abstract class PlaceReviewsDto with _$PlaceReviewsDto {
  const factory PlaceReviewsDto({
    required RatingSummaryDto summary,

    /// The IANA zone of the place.
    required String timezone,
    @Default(<ReviewFilterDto>[]) List<ReviewFilterDto> filters,
    @Default(<PublicReviewDto>[]) List<PublicReviewDto> reviews,
    String? nextCursor,
    String? accentColor,
  }) = _PlaceReviewsDto;

  factory PlaceReviewsDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'place reviews');
    return PlaceReviewsDto(
      summary: RatingSummaryDto.read(
        json['summary'] == null
            ? const {}
            : JsonFields.object(json['summary'], 'summary'),
      ),
      timezone: JsonFields.text(json, 'timezone'),
      filters: [
        for (final item in JsonFields.objects(json, 'filters'))
          ReviewFilterDto.read(item),
      ],
      reviews: [
        for (final item in JsonFields.objects(json, 'reviews'))
          PublicReviewDto.read(item),
      ],
      nextCursor: JsonFields.optionalText(json, 'next_cursor'),
      accentColor: JsonFields.optionalText(json, 'accent_color'),
    );
  }
}

/// The texts of the list under [key], blanks left out.
List<String> texts(Map<String, Object?> json, String key) => [
  for (final value in JsonFields.list(json, key))
    if (value is String && value.trim().isNotEmpty) value.trim(),
];

/// The number under [key], whole or not, or null.
double? decimal(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is num) return value.toDouble();
  throw FormatException('$key is not a number');
}

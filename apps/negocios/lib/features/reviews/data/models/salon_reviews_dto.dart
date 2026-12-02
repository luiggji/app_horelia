import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'salon_reviews_dto.freezed.dart';

/// The raw answers of the review functions of the salon
/// (rpc-salao-e-admin.md, "Salão"), read field by field: a value of the
/// wrong type reads as missing, so one odd row never breaks the screen. The
/// mappers turn them into entities.

@freezed
abstract class ReviewPhotoDto with _$ReviewPhotoDto {
  const factory ReviewPhotoDto({
    String? id,
    String? path,
    String? smallPath,
    @Default(false) bool takenDown,
  }) = _ReviewPhotoDto;

  factory ReviewPhotoDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ReviewPhotoDto(
      id: JsonReader.string(map['id']),
      path: JsonReader.string(map['path']),
      smallPath: JsonReader.string(map['small_path']),
      takenDown: JsonReader.boolean(map['taken_down']),
    );
  }
}

@freezed
abstract class ReviewReplyDto with _$ReviewReplyDto {
  const factory ReviewReplyDto({
    String? body,
    String? updatedAt,
    @Default(false) bool edited,
    @Default(true) bool public,
    String? notPublicReason,
  }) = _ReviewReplyDto;

  factory ReviewReplyDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ReviewReplyDto(
      body: JsonReader.string(map['body']),
      updatedAt: JsonReader.string(map['updated_at']),
      edited: JsonReader.boolean(map['edited']),
      // A reply is public unless the contract says it is not.
      public: map['public'] != false,
      notPublicReason: JsonReader.string(map['not_public_reason']),
    );
  }
}

@freezed
abstract class ReviewReportDto with _$ReviewReportDto {
  const factory ReviewReportDto({
    String? id,
    String? status,
    String? reason,
    String? decisionReason,
    String? decidedAt,
    String? createdAt,
  }) = _ReviewReportDto;

  factory ReviewReportDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ReviewReportDto(
      id: JsonReader.string(map['id']),
      status: JsonReader.string(map['status']),
      reason: JsonReader.string(map['reason']),
      decisionReason: JsonReader.string(map['decision_reason']),
      decidedAt: JsonReader.string(map['decided_at']),
      createdAt: JsonReader.string(map['created_at']),
    );
  }
}

@freezed
abstract class SalonReviewDto with _$SalonReviewDto {
  const factory SalonReviewDto({
    String? id,
    String? authorName,
    String? initials,
    String? publishedAt,
    @Default(<String>[]) List<String> serviceNames,
    int? rating,
    @Default(<String>[]) List<String> highlights,
    String? body,
    @Default(<ReviewPhotoDto>[]) List<ReviewPhotoDto> photos,
    String? status,
    String? takenDownReason,
    ReviewReplyDto? reply,
    ReviewReportDto? report,
    @Default(false) bool authorAccountDeleted,
  }) = _SalonReviewDto;

  factory SalonReviewDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final reply = map['reply'];
    final report = map['report'];
    final rating = map['rating'];
    return SalonReviewDto(
      id: JsonReader.string(map['id']),
      authorName: JsonReader.string(map['author_name']),
      initials: JsonReader.string(map['initials']),
      publishedAt: JsonReader.string(map['published_at']),
      serviceNames: JsonReader.strings(map['service_names']),
      rating: rating is num ? rating.toInt() : null,
      highlights: JsonReader.strings(map['highlights']),
      body: JsonReader.string(map['body']),
      photos: [
        for (final item in JsonReader.list(map['photos']))
          ReviewPhotoDto.fromJson(item),
      ],
      status: JsonReader.string(map['status']),
      takenDownReason: JsonReader.string(map['taken_down_reason']),
      reply: reply is Map ? ReviewReplyDto.fromJson(reply) : null,
      report: report is Map ? ReviewReportDto.fromJson(report) : null,
      // Added later to the answer: a missing field means false.
      authorAccountDeleted: JsonReader.boolean(map['author_account_deleted']),
    );
  }
}

@freezed
abstract class SalonReviewsSummaryDto with _$SalonReviewsSummaryDto {
  const factory SalonReviewsSummaryDto({
    double? average,
    @Default(0) int count,
    @Default(0) int unanswered,
    @Default(3) int publicThreshold,
  }) = _SalonReviewsSummaryDto;

  factory SalonReviewsSummaryDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final average = map['average'];
    return SalonReviewsSummaryDto(
      average: average is num ? average.toDouble() : null,
      count: JsonReader.integer(map['count']),
      unanswered: JsonReader.integer(map['unanswered']),
      publicThreshold: JsonReader.integer(map['public_threshold'], 3),
    );
  }
}

@freezed
abstract class SalonReviewsPageDto with _$SalonReviewsPageDto {
  const factory SalonReviewsPageDto({
    String? role,
    @Default(false) bool canReply,
    @Default(SalonReviewsSummaryDto()) SalonReviewsSummaryDto summary,
    @Default(<SalonReviewDto>[]) List<SalonReviewDto> reviews,
    String? nextCursor,
  }) = _SalonReviewsPageDto;

  factory SalonReviewsPageDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return SalonReviewsPageDto(
      role: JsonReader.string(map['role']),
      canReply: JsonReader.boolean(map['can_reply']),
      summary: SalonReviewsSummaryDto.fromJson(map['summary']),
      reviews: [
        for (final item in JsonReader.list(map['reviews']))
          SalonReviewDto.fromJson(item),
      ],
      nextCursor: JsonReader.string(map['next_cursor']),
    );
  }
}

/// The summary and the zone of `get_public_place_reviews` (rpc-cliente.md).
@freezed
abstract class PlaceReviewStatsDto with _$PlaceReviewStatsDto {
  const factory PlaceReviewStatsDto({
    List<int>? starCounts,
    @Default(<(String, int)>[]) List<(String, int)> topHighlights,
    String? timezone,
  }) = _PlaceReviewStatsDto;

  factory PlaceReviewStatsDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final summary = JsonReader.map(map['summary']);
    final stars = summary['star_counts'];
    return PlaceReviewStatsDto(
      starCounts: stars is List
          ? [for (final count in stars) JsonReader.integer(count)]
          : null,
      topHighlights: [
        for (final item in JsonReader.list(summary['top_highlights']))
          if (JsonReader.string(JsonReader.map(item)['code'])
              case final String code)
            (code, JsonReader.integer(JsonReader.map(item)['count'])),
      ],
      timezone: JsonReader.string(map['timezone']),
    );
  }
}

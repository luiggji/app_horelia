import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/reviews/data/models/salon_reviews_dto.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/place_review_stats.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';

/// DTO → entity for the reviews of the salon. Times stay UTC; the screen
/// writes them in the salon's zone.
abstract final class SalonReviewsMapper {
  static SalonReviewsPage page(SalonReviewsPageDto dto) => SalonReviewsPage(
    // An unknown role reads as the professional: nothing to act on.
    role: EstablishmentsMapper.roleOf(dto.role) ?? MembershipRole.professional,
    canReply: dto.canReply,
    summary: SalonReviewsSummary(
      count: dto.summary.count,
      unanswered: dto.summary.unanswered,
      publicThreshold: dto.summary.publicThreshold,
      average: dto.summary.average,
    ),
    reviews: [
      for (final item in dto.reviews)
        if (review(item) case final SalonReview value) value,
    ],
    nextCursor: dto.nextCursor,
  );

  /// The public numbers; counts of another size than five and unknown
  /// highlights or zones are left out.
  static PlaceReviewStats stats(PlaceReviewStatsDto dto) {
    final counts = dto.starCounts;
    final zone = dto.timezone == null
        ? null
        : EstablishmentTimeZone.parse(dto.timezone!).valueOrNull;
    return PlaceReviewStats(
      starCounts: counts != null && counts.length == 5 ? counts : null,
      topHighlights: [
        for (final (code, count) in dto.topHighlights)
          if (highlightOf(code) case final ReviewHighlight highlight)
            HighlightCount(highlight: highlight, count: count),
      ],
      zone: zone,
    );
  }

  /// The review, or null when a field the screen needs is missing or has a
  /// value this version does not know (a status the salon never sees).
  static SalonReview? review(SalonReviewDto dto) {
    final id = dto.id;
    final publishedAt = DateTime.tryParse(dto.publishedAt ?? '')?.toUtc();
    final status = statusOf(dto.status);
    final rating = dto.rating;
    if (id == null ||
        publishedAt == null ||
        status == null ||
        rating == null ||
        rating < 1 ||
        rating > 5) {
      return null;
    }
    final author = dto.authorName ?? '';
    return SalonReview(
      id: id,
      authorName: author,
      initials: dto.initials ?? '',
      publishedAt: publishedAt,
      rating: rating,
      status: status,
      serviceNames: dto.serviceNames,
      highlights: [
        for (final code in dto.highlights)
          if (highlightOf(code) case final ReviewHighlight value) value,
      ],
      body: _text(dto.body),
      photos: [
        for (final photo in dto.photos)
          if (_photo(photo) case final ReviewPhoto value) value,
      ],
      takenDownReason: status == SalonReviewStatus.takenDown
          ? _text(dto.takenDownReason)
          : null,
      reply: dto.reply == null ? null : _reply(dto.reply!),
      report: dto.report == null ? null : report(dto.report!),
      authorAccountDeleted: dto.authorAccountDeleted,
    );
  }

  /// The request, or null for an entry the salon never sees (the one the
  /// system opens, `no_show_after_review`) or a shape it does not know.
  static ReviewReport? report(ReviewReportDto dto) {
    final id = dto.id;
    final status = reportStatusOf(dto.status);
    final reason = reasonOf(dto.reason);
    if (id == null || status == null || reason == null) return null;
    return ReviewReport(
      id: id,
      status: status,
      reason: reason,
      decisionReason: _text(dto.decisionReason),
      decidedAt: DateTime.tryParse(dto.decidedAt ?? '')?.toUtc(),
      createdAt: DateTime.tryParse(dto.createdAt ?? '')?.toUtc(),
    );
  }

  static ReviewReply? _reply(ReviewReplyDto dto) {
    final body = _text(dto.body);
    final updatedAt = DateTime.tryParse(dto.updatedAt ?? '')?.toUtc();
    if (body == null || updatedAt == null) return null;
    return ReviewReply(
      body: body,
      updatedAt: updatedAt,
      edited: dto.edited,
      public: dto.public,
      notPublicReason: dto.public
          ? null
          : switch (dto.notPublicReason) {
              'author_account_deleted' =>
                ReplyNotPublicReason.authorAccountDeleted,
              _ => ReplyNotPublicReason.other,
            },
    );
  }

  static ReviewPhoto? _photo(ReviewPhotoDto dto) {
    final id = dto.id;
    final path = dto.path;
    if (id == null || path == null) return null;
    return ReviewPhoto(
      id: id,
      path: path,
      smallPath: dto.smallPath ?? path,
      takenDown: dto.takenDown,
    );
  }

  static String? _text(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }

  static SalonReviewStatus? statusOf(String? value) => switch (value) {
    'published' => SalonReviewStatus.published,
    'taken_down' => SalonReviewStatus.takenDown,
    _ => null,
  };

  static ReviewHighlight? highlightOf(String? value) => switch (value) {
    'service' => ReviewHighlight.service,
    'punctuality' => ReviewHighlight.punctuality,
    'result' => ReviewHighlight.result,
    'ambience' => ReviewHighlight.ambience,
    'fair_price' => ReviewHighlight.fairPrice,
    _ => null,
  };

  static ReviewReportStatus? reportStatusOf(String? value) => switch (value) {
    'open' => ReviewReportStatus.open,
    'upheld' => ReviewReportStatus.upheld,
    'dismissed' => ReviewReportStatus.dismissed,
    _ => null,
  };

  /// The reason named [value]; `no_show_after_review` (the system's entry)
  /// and unknown ones read as null.
  static ReviewReportReason? reasonOf(String? value) => switch (value) {
    'offensive' => ReviewReportReason.offensive,
    'personal_data' => ReviewReportReason.personalData,
    'advertising' => ReviewReportReason.advertising,
    'inappropriate_photo' => ReviewReportReason.inappropriatePhoto,
    'wrong_place' => ReviewReportReason.wrongPlace,
    'other' => ReviewReportReason.other,
    _ => null,
  };

  /// The name of [reason] in the database (`public.review_report_reason`).
  static String reasonCode(ReviewReportReason reason) => switch (reason) {
    ReviewReportReason.offensive => 'offensive',
    ReviewReportReason.personalData => 'personal_data',
    ReviewReportReason.advertising => 'advertising',
    ReviewReportReason.inappropriatePhoto => 'inappropriate_photo',
    ReviewReportReason.wrongPlace => 'wrong_place',
    ReviewReportReason.other => 'other',
  };

  /// The name of [filter] in `list_salon_reviews`.
  static String filterCode(ReviewFilter filter) => switch (filter) {
    ReviewFilter.all => 'all',
    ReviewFilter.unanswered => 'unanswered',
  };
}

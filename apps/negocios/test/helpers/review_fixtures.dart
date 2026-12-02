import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';

/// A review of the salon for the tests, on the air and without a reply
/// unless said.
SalonReview salonReview(
  String id, {
  String author = 'Patrícia G.',
  int rating = 3,
  SalonReviewStatus status = SalonReviewStatus.published,
  ReviewReply? reply,
  ReviewReport? report,
  List<ReviewPhoto> photos = const [],
  String? body = 'O resultado ficou lindo.',
  DateTime? publishedAt,
}) => SalonReview(
  id: id,
  authorName: author,
  initials: author.substring(0, 2).toUpperCase(),
  publishedAt: publishedAt ?? DateTime.utc(2026, 11, 26, 15),
  rating: rating,
  status: status,
  serviceNames: const ['Coloração'],
  highlights: const [ReviewHighlight.result],
  body: body,
  reply: reply,
  report: report,
  photos: photos,
  takenDownReason: status == SalonReviewStatus.takenDown
      ? 'Dado pessoal'
      : null,
);

ReviewReply reviewReply([String body = 'Obrigada!']) =>
    ReviewReply(body: body, updatedAt: DateTime.utc(2026, 11, 27, 12));

ReviewReport reviewReport(
  ReviewReportStatus status, {
  ReviewReportReason reason = ReviewReportReason.offensive,
}) => ReviewReport(
  id: 'report-$status',
  status: status,
  reason: reason,
  createdAt: DateTime.utc(2026, 11, 27, 12),
  decidedAt: status == ReviewReportStatus.open
      ? null
      : DateTime.utc(2026, 11, 28, 12),
);

/// A page of [reviews] for the owner (or the professional).
SalonReviewsPage reviewsPage(
  List<SalonReview> reviews, {
  bool owner = true,
  String? nextCursor,
  int? count,
  double? average = 4.6,
}) => SalonReviewsPage(
  role: owner ? MembershipRole.owner : MembershipRole.professional,
  canReply: owner,
  summary: SalonReviewsSummary(
    count: count ?? reviews.where((r) => r.isPublished).length,
    unanswered: reviews.where((r) => r.unanswered).length,
    publicThreshold: 3,
    average: average,
  ),
  reviews: reviews,
  nextCursor: nextCursor,
);

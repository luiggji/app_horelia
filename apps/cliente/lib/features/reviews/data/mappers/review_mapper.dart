import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/models/review_models.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_reply.dart';
import 'package:horelia_core/horelia_core.dart';

/// Turns the answers of the review functions into entities (spec 007,
/// contracts/app.md). Every instant comes in UTC and is read in the time
/// zone of the place, never in the one of the device.
class ReviewMapper {
  const ReviewMapper({
    required this.catalogMediaUrl,
    required this.reviewMediaUrl,
  });

  /// The address of a path of the bucket of the catalog (the logo).
  final String Function(String path) catalogMediaUrl;

  /// The address of a path of the bucket `review-media`.
  final String Function(String path) reviewMediaUrl;

  /// The zone named [name]; an unknown one breaks the contract.
  static EstablishmentTimeZone zone(String name) =>
      AppointmentMapper.timeZone(name);

  /// What the screen of reviewing a visit needs.
  ReviewContext context(ReviewContextDto dto) {
    final zone = ReviewMapper.zone(dto.place.timezone);
    final logo = dto.place.logoPath;
    return ReviewContext(
      appointmentId: dto.appointmentId,
      state: contextState(dto.state),
      place: ReviewPlace(
        id: dto.place.id,
        slug: dto.place.slug,
        name: dto.place.name,
        initials: dto.place.initials,
        accentColor: AppointmentMapper.accent(dto.place.accentColor),
        logoUrl: logo == null ? null : catalogMediaUrl(logo),
      ),
      services: dto.services,
      deadline: switch (dto.deadline) {
        final deadline? => ZonedDateTime.fromUtc(deadline, zone),
        null => null,
      },
      review: switch (dto.review) {
        final review? => myReview(review, zone),
        null => null,
      },
    );
  }

  /// A review of the client, read in [zone].
  MyReview myReview(AuthorReviewDto dto, EstablishmentTimeZone zone) =>
      MyReview(
        id: dto.id,
        appointmentId: dto.appointmentId,
        status: status(dto.status),
        rating: dto.rating,
        authorName: dto.authorName,
        publishedAt: ZonedDateTime.fromUtc(dto.publishedAt, zone),
        highlights: highlights(dto.highlights),
        serviceNames: dto.serviceNames,
        photos: [for (final photo in dto.photos) this.photo(photo)],
        body: dto.body,
        replacedReviewId: dto.replacedReviewId,
        takenDownReason: dto.takenDownReason,
        replacedByPublishedAt: switch (dto.replacedByPublishedAt) {
          final at? => ZonedDateTime.fromUtc(at, zone),
          null => null,
        },
        reply: switch (dto.reply) {
          final reply? => this.reply(reply, zone),
          null => null,
        },
        storePromptEligible: dto.storePromptEligible,
      );

  /// One page of the reviews of a place.
  PlaceReviewsPage placeReviews(PlaceReviewsDto dto) {
    final zone = ReviewMapper.zone(dto.timezone);
    final summary = dto.summary;
    final average = summary.average;
    final stars = summary.starCounts;
    return PlaceReviewsPage(
      // Below 3 reviews the database sends no rating (answer 5).
      summary: average == null || stars == null || stars.length != 5
          ? null
          : RatingSummary(
              average: average,
              count: summary.count,
              starCounts: stars,
              topHighlights: [
                for (final item
                    in summary.topHighlights ?? <HighlightCountDto>[])
                  if (ReviewHighlight.fromCode(item.code) case final highlight?)
                    HighlightCount(highlight: highlight, count: item.count),
              ],
            ),
      filters: [
        for (final filter in dto.filters)
          ReviewFilterOption(
            filter: ReviewFilter(filter.code),
            count: filter.count,
            name: filter.name,
          ),
      ],
      reviews: [for (final review in dto.reviews) publicReview(review, zone)],
      totalLive: summary.totalLive,
      nextCursor: dto.nextCursor,
      accentColor: dto.accentColor == null
          ? null
          : AppointmentMapper.accent(dto.accentColor),
    );
  }

  /// A review as everyone sees it, read in [zone].
  PublicReview publicReview(PublicReviewDto dto, EstablishmentTimeZone zone) =>
      PublicReview(
        id: dto.id,
        authorName: dto.authorName,
        initials: dto.initials,
        publishedAt: ZonedDateTime.fromUtc(dto.publishedAt, zone),
        rating: dto.rating,
        serviceNames: dto.serviceNames,
        highlights: highlights(dto.highlights),
        photos: [for (final photo in dto.photos) this.photo(photo)],
        body: dto.body,
        reply: switch (dto.reply) {
          final reply? => this.reply(reply, zone),
          null => null,
        },
      );

  /// A photo, with the address of each version.
  ReviewPhoto photo(ReviewPhotoDto dto) => ReviewPhoto(
    id: dto.id,
    url: reviewMediaUrl(dto.path),
    smallUrl: reviewMediaUrl(dto.smallPath ?? dto.path),
    width: dto.width,
    height: dto.height,
    takenDown: dto.takenDown,
  );

  /// The reply of the salon, read in [zone].
  ReviewReply reply(ReviewReplyDto dto, EstablishmentTimeZone zone) =>
      ReviewReply(
        body: dto.body,
        establishmentName: dto.establishmentName,
        updatedAt: ZonedDateTime.fromUtc(dto.updatedAt, zone),
        edited: dto.edited,
      );

  /// The highlights the build knows, in the order of the screen.
  static List<ReviewHighlight> highlights(List<String> codes) =>
      ReviewHighlight.ordered([
        for (final code in codes) ?ReviewHighlight.fromCode(code),
      ]);

  /// The situation of a review.
  static MyReviewStatus status(String value) => switch (value) {
    'published' => MyReviewStatus.published,
    'replaced' => MyReviewStatus.replaced,
    'cancelled_no_show' => MyReviewStatus.cancelledNoShow,
    'taken_down' => MyReviewStatus.takenDown,
    _ => throw FormatException('unknown review status $value'),
  };

  /// Whether a visit can be reviewed.
  static ReviewContextState contextState(String value) => switch (value) {
    'can_review' => ReviewContextState.canReview,
    'reviewed' => ReviewContextState.reviewed,
    'not_yet' => ReviewContextState.notYet,
    'not_allowed' => ReviewContextState.notAllowed,
    'window_closed' => ReviewContextState.windowClosed,
    _ => throw FormatException('unknown review state $value'),
  };
}

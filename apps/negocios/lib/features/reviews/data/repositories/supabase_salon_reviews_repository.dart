import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/reviews/data/mappers/salon_reviews_mapper.dart';
import 'package:horelia_negocios/features/reviews/data/models/salon_reviews_dto.dart';
import 'package:horelia_negocios/features/reviews/data/services/salon_reviews_service.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/place_review_stats.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';

/// [SalonReviewsRepository] over a [SalonReviewsService] (Supabase, or the
/// demonstration shaped by the same contract). Every call goes through
/// `guardSupabase`: `forbidden` reads as `PermissionFailure`, `not_found`
/// as `NotFoundFailure` and the business refusals as `ConflictFailure`.
class SupabaseSalonReviewsRepository implements SalonReviewsRepository {
  SupabaseSalonReviewsRepository(this._service);

  final SalonReviewsService _service;

  @override
  Future<Result<SalonReviewsPage>> list(
    String establishmentId, {
    ReviewFilter filter = ReviewFilter.all,
    String? cursor,
  }) => guardSupabase(
    () async => SalonReviewsMapper.page(
      SalonReviewsPageDto.fromJson(
        await _service.listSalonReviews(
          establishmentId: establishmentId,
          filter: SalonReviewsMapper.filterCode(filter),
          cursor: cursor,
        ),
      ),
    ),
  );

  @override
  Future<Result<SalonReview>> saveReply(String reviewId, String body) =>
      _review(() => _service.saveReviewReply(reviewId, body));

  @override
  Future<Result<SalonReview>> deleteReply(String reviewId) =>
      _review(() => _service.deleteReviewReply(reviewId));

  @override
  Future<Result<ReviewReport>> requestAnalysis(
    String reviewId,
    ReviewReportReason reason, {
    String? note,
  }) async {
    final clean = note?.trim();
    final result = await guardSupabase(
      () => _service.requestReviewAnalysis(
        reviewId,
        SalonReviewsMapper.reasonCode(reason),
        clean == null || clean.isEmpty ? null : clean,
      ),
    );
    return switch (result) {
      Success(:final value) => switch (SalonReviewsMapper.report(
        ReviewReportDto.fromJson(JsonReader.map(value)['report']),
      )) {
        final ReviewReport report => Success(report),
        null => const Failure(UnexpectedFailure()),
      },
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<PlaceReviewStats>> publicStats(String establishmentId) =>
      guardSupabase(
        () async => SalonReviewsMapper.stats(
          PlaceReviewStatsDto.fromJson(
            await _service.getPublicPlaceReviews(establishmentId),
          ),
        ),
      );

  @override
  ReviewPhotoRequest? photo(String path) => _service.photo(path);

  Future<Result<SalonReview>> _review(Future<Object?> Function() call) async {
    final result = await guardSupabase(call);
    return switch (result) {
      Success(:final value) => switch (SalonReviewsMapper.review(
        SalonReviewDto.fromJson(value),
      )) {
        final SalonReview review => Success(review),
        null => const Failure(UnexpectedFailure()),
      },
      Failure(:final failure) => Failure(failure),
    };
  }
}

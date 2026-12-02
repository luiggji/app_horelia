import 'package:horelia_cliente/features/appointments/domain/repositories/appointment_changes.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/models/review_models.dart';
import 'package:horelia_cliente/features/reviews/data/services/reviews_service.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [ReviewsRepository] on the database (spec 007, contracts/app.md). The
/// refusals of the functions come as failures through `guardSupabase`:
/// `not_found` as `NotFoundFailure`, every rule as `ConflictFailure(code)`.
class SupabaseReviewsRepository implements ReviewsRepository {
  SupabaseReviewsRepository({
    required this._service,
    required this._mapper,
    this._appointments,
  });

  final ReviewsService _service;
  final ReviewMapper _mapper;

  /// Told after a review is sent or deleted: no live signal comes for it,
  /// and "Anteriores" and the detail must show it at once (rule 17).
  final AppointmentChanges? _appointments;

  /// How many reviews of a place a page brings.
  static const int pageSize = 20;

  /// The zone of each appointment whose context was read: the answer of
  /// `submit_review` does not bring it.
  final Map<String, EstablishmentTimeZone> _zones = {};

  static const Failure<Never> _guest = Failure(UnauthenticatedFailure());

  @override
  Future<Result<ReviewContext>> context(String appointmentId) async {
    if (_service.accountId == null) return _guest;
    return await guardSupabase(() async {
      final dto = ReviewContextDto.read(await _service.context(appointmentId));
      _zones[dto.appointmentId] = ReviewMapper.zone(dto.place.timezone);
      return _mapper.context(dto);
    });
  }

  @override
  Future<Result<UploadedPhoto>> uploadPhoto(
    ReviewPhotoDraft photo, {
    required String appointmentId,
  }) async {
    if (_service.accountId == null) return _guest;
    final path = '${photo.id}.jpg';
    final small = '${photo.id}.sm.jpg';
    for (final (name, bytes) in [(path, photo.large), (small, photo.small)]) {
      final sent = await guardSupabase(() => _service.upload(name, bytes));
      switch (sent) {
        // Already there from an attempt that failed halfway: the name is
        // random and hers, so it is the same file.
        case Failure(
          failure: ConflictFailure(code: ConflictCodes.alreadyExists),
        ):
        case Success():
          break;
        case Failure(:final failure):
          return Failure(failure);
      }
    }
    return Success(
      UploadedPhoto(
        path: path,
        width: photo.width,
        height: photo.height,
        byteSize: photo.large.length,
      ),
    );
  }

  @override
  Future<Result<MyReview>> submit(ReviewDraft draft) async {
    if (_service.accountId == null) return _guest;
    final photos = <Map<String, Object>>[];
    for (final photo in draft.photos) {
      final uploaded = photo.uploaded;
      // The use case uploads every photo first; one still missing would be
      // refused by the database anyway.
      if (uploaded == null) {
        return const Failure(
          ConflictFailure(code: ConflictCodes.reviewPhotoInvalid),
        );
      }
      photos.add({
        'path': uploaded.path,
        'width': uploaded.width,
        'height': uploaded.height,
        'byte_size': uploaded.byteSize,
      });
    }
    final result = await guardSupabase(() async {
      final answer = await _service.submit(
        appointmentId: draft.appointmentId,
        rating: draft.rating,
        highlights: [
          for (final highlight in ReviewHighlight.ordered(draft.highlights))
            highlight.code,
        ],
        body: draft.trimmedBody,
        photos: photos,
        photosAuthorized: photos.isNotEmpty && draft.photosAuthorized,
        requestId: draft.requestId,
      );
      return _mapper.myReview(
        AuthorReviewDto.read(answer),
        _zones[draft.appointmentId] ?? EstablishmentTimeZone.saoPaulo,
      );
    });
    if (result case Success(:final value)) {
      _appointments?.appointmentChanged(value.appointmentId);
    }
    return result;
  }

  @override
  Future<Result<void>> delete(String reviewId) async {
    if (_service.accountId == null) return _guest;
    final result = await guardSupabase(
      () async => DeletedReviewDto.read(await _service.delete(reviewId)),
    );
    if (result case Success(:final value)) {
      _appointments?.appointmentChanged(value.appointmentId);
    }
    return result.map((_) {});
  }

  @override
  Future<Result<PlaceReviewsPage>> placeReviews(
    String placeId, {
    ReviewFilter filter = ReviewFilter.all,
    String? cursor,
  }) => guardSupabase(() async {
    final answer = await _service.placeReviews(
      placeId,
      filter: filter.code,
      cursor: cursor,
      limit: pageSize,
    );
    return _mapper.placeReviews(PlaceReviewsDto.read(answer));
  });
}

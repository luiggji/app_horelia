import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [ReviewsRepository] of the demonstration (spec 002 and 007): the reviews
/// of the fictitious places and the ones the client writes, only in memory.
/// It plays the part of the database, so its rules are here and not in the
/// screens: who can review, until when, once per visit. It never calls
/// Supabase.
class DemoReviewsRepository implements ReviewsRepository {
  DemoReviewsRepository(this._demo, this._appointments);

  final DemoController _demo;
  final DemoAppointmentsRepository _appointments;

  /// How many reviews of a place a page brings.
  static const int pageSize = 20;

  _DemoReviews get _memory => _demo.memory(_DemoReviews.new);

  DateTime get _now => _demo.clock.nowUtc();

  @override
  Future<Result<ReviewContext>> context(String appointmentId) async {
    final found = await _appointments.get(appointmentId);
    return switch (found) {
      Success(value: final appointment) => Success(_context(appointment)),
      Failure(:final failure) => Failure(failure),
    };
  }

  ReviewContext _context(Appointment appointment) {
    final review = _reviewOf(appointment);
    final deadline = deadlineOf(appointment);
    return ReviewContext(
      appointmentId: appointment.id,
      state: review != null
          ? ReviewContextState.reviewed
          : _state(appointment, deadline),
      place: ReviewPlace(
        id: appointment.place.id,
        slug: appointment.place.slug,
        name: appointment.place.name,
        initials: appointment.place.initials,
        accentColor: appointment.place.accentColor,
        logoUrl: appointment.place.logoRef,
      ),
      services: appointment.serviceNames,
      deadline: deadline,
      review: review,
    );
  }

  ReviewContextState _state(Appointment appointment, ZonedDateTime deadline) {
    if (appointment.isUpcoming ||
        appointment.status == AppointmentStatus.awaitingClose) {
      return ReviewContextState.notYet;
    }
    if (appointment.status != AppointmentStatus.completed) {
      return ReviewContextState.notAllowed;
    }
    return _now.isBefore(deadline.utc)
        ? ReviewContextState.canReview
        : ReviewContextState.windowClosed;
  }

  /// The end of the 30th day after the visit, in the zone of the place.
  static ZonedDateTime deadlineOf(Appointment appointment) =>
      DemoAppointments.reviewDeadline(appointment);

  /// Her review of [appointment]: the one she wrote here or, for the visits
  /// the demonstration brings already rated, one made from that rating.
  MyReview? _reviewOf(Appointment appointment) {
    final kept = _memory.reviews[appointment.id];
    if (kept != null || _memory.deleted.contains(appointment.id)) return kept;
    final rating = appointment.rating;
    if (rating == null) return null;
    return MyReview(
      id: 'demo-review-${appointment.id}',
      appointmentId: appointment.id,
      status: MyReviewStatus.published,
      rating: rating,
      authorName: _authorName,
      publishedAt: appointment.end.add(const Duration(hours: 2)),
      highlights: const [ReviewHighlight.service, ReviewHighlight.result],
      serviceNames: appointment.serviceNames,
    );
  }

  /// "Lívia S.", from the name of the account.
  String get _authorName {
    final words = (_demo.accountProfile?.name.value ?? 'Cliente').trim().split(
      RegExp(r'\s+'),
    );
    return words.length == 1
        ? words.single
        : '${words.first} ${words.last.substring(0, 1).toUpperCase()}.';
  }

  @override
  Future<Result<UploadedPhoto>> uploadPhoto(
    ReviewPhotoDraft photo, {
    required String appointmentId,
  }) async {
    final waited = await _demo.respond(() {});
    if (waited case Failure(:final failure)) return Failure(failure);
    if (_demo.session.value != DemoSession.signedIn) {
      return const Failure(UnauthenticatedFailure());
    }
    _memory.photos[photo.id] = photo;
    return Success(
      UploadedPhoto(
        path: '${photo.id}.jpg',
        width: photo.width,
        height: photo.height,
        byteSize: photo.large.length,
      ),
    );
  }

  @override
  Future<Result<MyReview>> submit(ReviewDraft draft) async {
    final found = await _appointments.get(draft.appointmentId);
    final Appointment appointment;
    switch (found) {
      case Success(:final value):
        appointment = value;
      case Failure(:final failure):
        return Failure(failure);
    }
    // The same request a second time answers the review it made (rule 13).
    final again = _memory.byRequest[draft.requestId];
    if (again != null) return Success(again);
    final context = _context(appointment);
    final refusal = switch (context.state) {
      ReviewContextState.canReview => null,
      ReviewContextState.reviewed => ConflictCodes.reviewAlreadyExists,
      ReviewContextState.windowClosed => ConflictCodes.reviewWindowClosed,
      ReviewContextState.notYet ||
      ReviewContextState.notAllowed => ConflictCodes.reviewNotAllowed,
    };
    if (refusal != null) return Failure(ConflictFailure(code: refusal));
    if (draft.blocker == ReviewDraftBlocker.photoStatementMissing) {
      return const Failure(
        ConflictFailure(code: ConflictCodes.photoAuthorizationRequired),
      );
    }
    if (draft.blocker != null ||
        draft.photos.length > ReviewDraft.maxPhotos ||
        draft.photos.any((photo) => !photo.isUploaded)) {
      return const Failure(
        ValidationFailure(
          field: 'review',
          reason: ValidationReason.invalidFormat,
        ),
      );
    }
    final review = MyReview(
      id: 'demo-review-${++_memory.created}',
      appointmentId: appointment.id,
      status: MyReviewStatus.published,
      rating: draft.rating,
      authorName: _authorName,
      publishedAt: ZonedDateTime.fromUtc(_now, appointment.start.zone),
      highlights: ReviewHighlight.ordered(draft.highlights),
      serviceNames: appointment.serviceNames,
      body: draft.trimmedBody,
      photos: [
        for (final photo in draft.photos)
          ReviewPhoto(
            id: photo.id,
            url: photo.uploaded!.path,
            smallUrl: photo.uploaded!.path,
            width: photo.width,
            height: photo.height,
          ),
      ],
      storePromptEligible: draft.rating >= 4,
    );
    _memory
      ..reviews[appointment.id] = review
      ..byRequest[draft.requestId] = review
      ..deleted.remove(appointment.id);
    _appointments.applyReview(appointment.id, review: _summary(review));
    return Success(review);
  }

  @override
  Future<Result<void>> delete(String reviewId) async {
    final waited = await _demo.respond(() {});
    if (waited case Failure(:final failure)) return Failure(failure);
    if (_demo.session.value != DemoSession.signedIn) {
      return const Failure(UnauthenticatedFailure());
    }
    for (final appointment in _appointments.booked) {
      final review = _reviewOf(appointment);
      if (review?.id != reviewId) continue;
      _memory
        ..reviews.remove(appointment.id)
        ..deleted.add(appointment.id)
        ..byRequest.removeWhere((_, kept) => kept.id == reviewId);
      _appointments.applyReview(appointment.id, review: null);
      return const Success(null);
    }
    return const Failure(NotFoundFailure());
  }

  @override
  Future<Result<PlaceReviewsPage>> placeReviews(
    String placeId, {
    ReviewFilter filter = ReviewFilter.all,
    String? cursor,
  }) => _demo
      .respond(() {
        final profile = DemoPlaceProfiles.byId(placeId);
        if (profile == null) return null;
        final empty = _demo.scenario.value == DemoScenario.empty;
        final name = profile.summary.name;
        // Hers first, as the latest, then the ones of the place.
        final mine = [
          for (final appointment in _appointments.booked)
            if (appointment.place.id == placeId)
              if (_memory.reviews[appointment.id] case final review?)
                (review: _public(review), niche: profile.nicheOf(appointment)),
        ];
        final all = empty
            ? <({PublicReview review, String niche})>[]
            : [
                ...mine,
                for (final review in profile.reviews)
                  (
                    review: review.publicReview(_now, name),
                    niche: review.category,
                  ),
              ];
        bool passes(({PublicReview review, String niche}) item) =>
            filter == ReviewFilter.all ||
            (filter == ReviewFilter.photos && item.review.photos.isNotEmpty) ||
            (filter.isNiche && nicheCode(item.niche) == filter.code);
        final shown = [
          for (final item in all)
            if (passes(item)) item.review,
        ];
        final start = int.tryParse(cursor ?? '') ?? 0;
        final end = (start + pageSize).clamp(0, shown.length);
        final total = empty ? 0 : profile.summary.reviewCount + mine.length;
        final niches = <String>[];
        for (final item in all) {
          if (!niches.contains(item.niche)) niches.add(item.niche);
        }
        return PlaceReviewsPage(
          summary: total < 3
              ? null
              : _ratingSummary(profile, [
                  for (final item in mine) item.review,
                ], total),
          filters: [
            ReviewFilterOption(filter: ReviewFilter.all, count: total),
            ReviewFilterOption(
              filter: ReviewFilter.photos,
              count: [
                for (final item in all)
                  if (item.review.photos.isNotEmpty) item,
              ].length,
            ),
            for (final niche in niches)
              ReviewFilterOption(
                filter: ReviewFilter(nicheCode(niche)),
                name: niche,
                count: [
                  for (final item in all)
                    if (item.niche == niche) item,
                ].length,
              ),
          ],
          reviews: start >= shown.length ? const [] : shown.sublist(start, end),
          totalLive: total,
          nextCursor: end < shown.length ? '$end' : null,
          accentColor: profile.identity.accentColor,
        );
      })
      .then(
        (result) => switch (result) {
          Success(value: final page?) => Success(page),
          Success() => const Failure(NotFoundFailure()),
          Failure(:final failure) => Failure(failure),
        },
      );

  /// How many highlights "As clientes destacam" shows, as the database.
  static const int topHighlightsCount = 3;

  /// The rating of a place with 3 or more reviews: the stars and the
  /// highlights of every review of the place, hers included.
  static RatingSummary _ratingSummary(
    DemoPlaceProfile profile,
    List<PublicReview> mine,
    int total,
  ) {
    final stars = [...profile.starCounts];
    final highlights = {...profile.highlightCounts};
    for (final review in mine) {
      stars[5 - review.rating] += 1;
      for (final highlight in review.highlights) {
        highlights[highlight] = (highlights[highlight] ?? 0) + 1;
      }
    }
    final ranked = highlights.entries.where((entry) => entry.value > 0).toList()
      // The most marked first; a tie keeps the order of the screen.
      ..sort(
        (a, b) => b.value != a.value
            ? b.value.compareTo(a.value)
            : a.key.index.compareTo(b.key.index),
      );
    return RatingSummary(
      average: profile.summary.rating,
      count: total,
      starCounts: stars,
      topHighlights: [
        for (final entry in ranked.take(topHighlightsCount))
          HighlightCount(highlight: entry.key, count: entry.value),
      ],
    );
  }

  static MyReviewSummary _summary(MyReview review) => MyReviewSummary(
    id: review.id,
    status: review.status,
    rating: review.rating,
    publishedAt: review.publishedAt,
  );

  PublicReview _public(MyReview review) => PublicReview(
    id: review.id,
    authorName: review.authorName,
    publishedAt: review.publishedAt,
    rating: review.rating,
    serviceNames: review.serviceNames,
    highlights: review.highlights,
    photos: review.photos,
    body: review.body,
  );

  /// The code of a niche of the demonstration, as the database writes the
  /// codes: "Estética" → "estetica".
  static String nicheCode(String name) {
    const plain = {
      'á': 'a',
      'â': 'a',
      'ã': 'a',
      'é': 'e',
      'ê': 'e',
      'í': 'i',
      'ó': 'o',
      'ô': 'o',
      'õ': 'o',
      'ú': 'u',
      'ç': 'c',
    };
    final lower = name.trim().toLowerCase();
    return [for (final char in lower.split('')) plain[char] ?? char]
        .join()
        .replaceAll(RegExp('[^a-z0-9]+'), '-');
  }
}

/// What the demonstration keeps of the reviews while the app is open.
class _DemoReviews {
  /// The reviews she wrote, by appointment.
  final Map<String, MyReview> reviews = {};

  /// The answer of each request, so a double tap makes one review.
  final Map<String, MyReview> byRequest = {};

  /// The appointments whose review she deleted, rated ones included.
  final Set<String> deleted = {};

  /// The photos she uploaded, by id.
  final Map<String, ReviewPhotoDraft> photos = {};

  int created = 0;
}

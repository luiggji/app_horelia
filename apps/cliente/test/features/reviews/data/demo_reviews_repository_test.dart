import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/demo_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/routed_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/flow_e_fixtures.dart';

/// A clock the test moves forward.
class _Clock implements Clock {
  _Clock(this.now);

  DateTime now;

  @override
  DateTime nowUtc() => now;
}

class _MockReviews extends Mock implements ReviewsRepository;

void main() {
  late _Clock clock;
  late DemoController demo;
  late DemoAppointmentsRepository appointments;
  late DemoReviewsRepository repository;

  setUp(() {
    clock = _Clock(wednesday.nowUtc());
    demo = DemoController(latency: Duration.zero, clock: clock)
      ..session.value = DemoSession.signedIn;
    appointments = DemoAppointmentsRepository(demo);
    repository = DemoReviewsRepository(demo, appointments);
  });

  tearDown(() async {
    await appointments.dispose();
    demo.dispose();
  });

  ReviewDraft draftFor(String id, {String requestId = 'q1'}) => ReviewDraft(
    appointmentId: id,
    requestId: requestId,
    rating: 5,
    highlights: {ReviewHighlight.result},
    body: 'Amei!',
  );

  group('context', () {
    test('a past visit not reviewed yet can be reviewed', () async {
      final context = (await repository.context(
        DemoAppointments.pastManicureId,
      )).valueOrNull!;
      expect(context.state, ReviewContextState.canReview);
      expect(context.place.name, 'Studio Bela Flor');
      expect(context.services, ['Manicure em gel']);
      expect(context.deadline!.zone, DemoPlaces.timeZone);
    });

    test('a visit already rated shows her review', () async {
      final context = (await repository.context(DemoAppointments.pastLashesId))
          .valueOrNull!;
      expect(context.state, ReviewContextState.reviewed);
      expect(context.review!.rating, 5);
      expect(context.review!.status, MyReviewStatus.published);
    });

    test('one still to come, one cancelled, one too old', () async {
      expect(
        (await repository.context(DemoAppointments.nextId)).valueOrNull!.state,
        ReviewContextState.notYet,
      );
      expect(
        (await repository.context(DemoAppointments.pastCleansingId))
            .valueOrNull!
            .state,
        ReviewContextState.notAllowed,
      );
      // Loaded at "now", then 40 days go by.
      await repository.context(DemoAppointments.pastManicureId);
      clock.now = clock.now.add(const Duration(days: 40));
      expect(
        (await repository.context(DemoAppointments.pastManicureId))
            .valueOrNull!
            .state,
        ReviewContextState.windowClosed,
      );
    });

    test('an id that does not exist, and a guest', () async {
      expect(
        (await repository.context('nope')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      demo.session.value = DemoSession.none;
      expect(
        (await repository.context(DemoAppointments.pastManicureId))
            .failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
    });

    test('fails as the scenario says', () async {
      demo.scenario.value = DemoScenario.offline;
      expect(
        (await repository.context(DemoAppointments.pastManicureId))
            .failureOrNull,
        isA<NetworkFailure>(),
      );
    });
  });

  group('submit and delete', () {
    test('publishes once, and the appointment shows the rating', () async {
      final review = (await repository.submit(
        draftFor(DemoAppointments.pastManicureId),
      )).valueOrNull!;
      expect(review.rating, 5);
      expect(review.body, 'Amei!');
      expect(review.storePromptEligible, isTrue);
      final appointment = (await appointments.get(
        DemoAppointments.pastManicureId,
      )).valueOrNull!;
      expect(appointment.rating, 5);

      // A double tap answers the same review.
      final again = await repository.submit(
        draftFor(DemoAppointments.pastManicureId),
      );
      expect(again.valueOrNull!.id, review.id);

      // Another request on the same visit is refused.
      expect(
        (await repository.submit(
          draftFor(DemoAppointments.pastManicureId, requestId: 'q2'),
        )).failureOrNull,
        const ConflictFailure(code: ConflictCodes.reviewAlreadyExists),
      );
    });

    test('refuses what cannot be reviewed', () async {
      expect(
        (await repository.submit(draftFor(DemoAppointments.nextId)))
            .failureOrNull,
        const ConflictFailure(code: ConflictCodes.reviewNotAllowed),
      );
      clock.now = clock.now.add(const Duration(days: 40));
      expect(
        (await repository.submit(draftFor(DemoAppointments.pastManicureId)))
            .failureOrNull,
        const ConflictFailure(code: ConflictCodes.reviewWindowClosed),
      );
    });

    test('photos need to be uploaded and authorized', () async {
      final photo = ReviewPhotoDraft(
        id: 'p1',
        large: Uint8List(4),
        small: Uint8List(2),
        width: 4,
        height: 3,
      );
      final draft = draftFor(DemoAppointments.pastManicureId)
          .copyWith(photos: [photo]);
      expect(
        (await repository.submit(draft)).failureOrNull,
        const ConflictFailure(code: ConflictCodes.photoAuthorizationRequired),
      );
      expect(
        (await repository.submit(draft.copyWith(photosAuthorized: true)))
            .failureOrNull,
        isA<ValidationFailure>(),
      );
      final uploaded = (await repository.uploadPhoto(
        photo,
        appointmentId: DemoAppointments.pastManicureId,
      )).valueOrNull!;
      expect(uploaded.path, 'p1.jpg');
      final review = (await repository.submit(
        draft.copyWith(
          photosAuthorized: true,
          photos: [photo.copyWith(uploaded: uploaded)],
        ),
      )).valueOrNull!;
      expect(review.photos.single.id, 'p1');
    });

    test('deleting gives the visit back to review', () async {
      final review = (await repository.submit(
        draftFor(DemoAppointments.pastManicureId),
      )).valueOrNull!;
      expect((await repository.delete(review.id)).isSuccess, isTrue);
      expect(
        (await repository.context(DemoAppointments.pastManicureId))
            .valueOrNull!
            .state,
        ReviewContextState.canReview,
      );
      expect(
        (await appointments.get(DemoAppointments.pastManicureId))
            .valueOrNull!
            .rating,
        isNull,
      );
      expect(
        (await repository.delete(review.id)).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('deletes a review the demonstration brought already', () async {
      final context = (await repository.context(DemoAppointments.pastLashesId))
          .valueOrNull!;
      expect((await repository.delete(context.review!.id)).isSuccess, isTrue);
      expect(
        (await repository.context(DemoAppointments.pastLashesId))
            .valueOrNull!
            .review,
        isNull,
      );
    });

    test('a guest can neither upload, submit nor delete', () async {
      demo.session.value = DemoSession.none;
      expect(
        (await repository.delete('demo-review-1')).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(
        (await repository.uploadPhoto(
          ReviewPhotoDraft(
            id: 'p1',
            large: Uint8List(1),
            small: Uint8List(1),
            width: 1,
            height: 1,
          ),
          appointmentId: DemoAppointments.pastManicureId,
        )).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(
        (await repository.submit(draftFor(DemoAppointments.pastManicureId)))
            .failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
    });
  });

  group('the reviews of a place', () {
    final id = DemoPlaces.studioBelaFlor.id;

    test('the rating, the filters and the reviews of spec 002', () async {
      final page = (await repository.placeReviews(id)).valueOrNull!;
      expect(page.summary!.average, DemoPlaces.studioBelaFlor.rating);
      expect(page.totalLive, DemoPlaces.studioBelaFlor.reviewCount);
      expect(page.reviews, isNotEmpty);
      expect(page.filters.first.filter, ReviewFilter.all);
      expect(page.filters[1].filter, ReviewFilter.photos);
      expect(page.filters.skip(2).every((f) => f.filter.isNiche), isTrue);
      expect(page.accentColor, isNotNull);
    });

    test('every fictitious place shows the stars and what clients '
        'highlight', () async {
      for (final profile in DemoPlaceProfiles.all) {
        final summary = (await repository.placeReviews(profile.summary.id))
            .valueOrNull!
            .summary!;
        expect(summary.starCounts, profile.starCounts);
        expect(summary.topHighlights, hasLength(3));
        final counts = [for (final item in summary.topHighlights) item.count];
        expect(counts, [...counts]..sort((a, b) => b.compareTo(a)));
      }
      final studio = (await repository.placeReviews(id)).valueOrNull!.summary!;
      expect(studio.topHighlights.map((item) => item.highlight), [
        ReviewHighlight.service,
        ReviewHighlight.result,
        ReviewHighlight.punctuality,
      ]);
    });

    test('her review counts in the stars and the highlights', () async {
      final before = (await repository.placeReviews(id)).valueOrNull!.summary!;
      await repository.submit(draftFor(DemoAppointments.pastManicureId));
      final after = (await repository.placeReviews(id)).valueOrNull!.summary!;

      expect(after.count, before.count + 1);
      expect(after.starCounts.first, before.starCounts.first + 1);
      int result(RatingSummary summary) => summary.topHighlights
          .singleWhere((item) => item.highlight == ReviewHighlight.result)
          .count;
      expect(result(after), result(before) + 1);
    });

    test('a niche filter keeps only its reviews', () async {
      final page = (await repository.placeReviews(id)).valueOrNull!;
      final niche = page.filters[2];
      final filtered = (await repository.placeReviews(
        id,
        filter: niche.filter,
      )).valueOrNull!;
      expect(filtered.reviews, hasLength(niche.count));
    });

    test('"Com fotos" keeps only reviews with photos', () async {
      final filtered = (await repository.placeReviews(
        id,
        filter: ReviewFilter.photos,
      )).valueOrNull!;
      expect(filtered.reviews.every((r) => r.photos.isNotEmpty), isTrue);
    });

    test('what she sends shows first on the place', () async {
      await repository.submit(draftFor(DemoAppointments.pastManicureId));
      final page = (await repository.placeReviews(id)).valueOrNull!;
      expect(page.reviews.first.body, 'Amei!');
    });

    test('the empty scenario has none, and no rating', () async {
      demo.scenario.value = DemoScenario.empty;
      final page = (await repository.placeReviews(id)).valueOrNull!;
      expect(page.isEmpty, isTrue);
      expect(page.summary, isNull);
    });

    test('a place that is not of the demonstration is not found', () async {
      expect(
        (await repository.placeReviews('nope')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('the codes of the niches are plain', () {
      expect(DemoReviewsRepository.nicheCode('Estética'), 'estetica');
      expect(DemoReviewsRepository.nicheCode('Cílios'), 'cilios');
    });
  });

  group('RoutedReviewsRepository', () {
    late _MockReviews real;
    late RoutedReviewsRepository routed;
    const uuid = '1fed3483-728a-4a29-aab7-ecf8f9618fd0';

    setUpAll(
      () => registerFallbackValue(
        const ReviewDraft(appointmentId: '', requestId: ''),
      ),
    );

    setUp(() {
      real = _MockReviews();
      routed = RoutedReviewsRepository(real: real, demo: repository);
    });

    test('the database gets only its own ids', () async {
      when(() => real.context(uuid))
          .thenAnswer((_) async => const Failure(NotFoundFailure()));
      when(() => real.delete(uuid))
          .thenAnswer((_) async => const Success(null));
      when(() => real.placeReviews(uuid)).thenAnswer(
        (_) async => const Success(
          PlaceReviewsPage(
            summary: null,
            filters: [],
            reviews: [],
            totalLive: 0,
          ),
        ),
      );
      expect(
        (await routed.context(uuid)).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect((await routed.delete(uuid)).isSuccess, isTrue);
      expect((await routed.placeReviews(uuid)).isSuccess, isTrue);
      expect(
        (await routed.context(DemoAppointments.pastManicureId)).isSuccess,
        isTrue,
      );
      expect(
        (await routed.placeReviews(DemoPlaces.studioBelaFlor.id)).isSuccess,
        isTrue,
      );
      expect(
        (await routed.submit(draftFor(DemoAppointments.pastManicureId)))
            .isSuccess,
        isTrue,
      );
      verify(() => real.context(uuid)).called(1);
      verify(() => real.delete(uuid)).called(1);
      verify(() => real.placeReviews(uuid)).called(1);
      verifyNoMoreInteractions(real);
    });

    test('every call goes by its id: a uuid to the database, any other to '
        'the demonstration', () async {
      final demo = _MockReviews();
      final both = RoutedReviewsRepository(real: real, demo: demo);
      const demoId = DemoAppointments.pastManicureId;
      final photo = ReviewPhotoDraft(
        id: 'p1',
        large: Uint8List(1),
        small: Uint8List(1),
        width: 1,
        height: 1,
      );
      const refused = Failure<Never>(NotFoundFailure());
      for (final (repository, id) in [(real, uuid), (demo, demoId)]) {
        when(() => repository.context(id)).thenAnswer((_) async => refused);
        when(() => repository.submit(any())).thenAnswer((_) async => refused);
        when(() => repository.delete(id)).thenAnswer((_) async => refused);
        when(() => repository.placeReviews(id))
            .thenAnswer((_) async => refused);
        when(() => repository.uploadPhoto(photo, appointmentId: id))
            .thenAnswer((_) async => refused);
      }

      for (final (repository, other, id) in [
        (real, demo, uuid),
        (demo, real, demoId),
      ]) {
        await both.context(id);
        await both.submit(draftFor(id));
        await both.delete(id);
        await both.placeReviews(id);
        await both.uploadPhoto(photo, appointmentId: id);

        verify(() => repository.context(id)).called(1);
        final sent =
            verify(() => repository.submit(captureAny())).captured.single
                as ReviewDraft;
        expect(sent.appointmentId, id);
        verify(() => repository.delete(id)).called(1);
        verify(() => repository.placeReviews(id)).called(1);
        verify(() => repository.uploadPhoto(photo, appointmentId: id))
            .called(1);
        verifyNoMoreInteractions(other);
      }
    });

    test('a photo goes where its appointment belongs', () async {
      final photo = ReviewPhotoDraft(
        id: 'p1',
        large: Uint8List(4),
        small: Uint8List(2),
        width: 4,
        height: 3,
      );
      const stored = UploadedPhoto(
        path: 'p1.jpg',
        width: 4,
        height: 3,
        byteSize: 4,
      );
      when(() => real.uploadPhoto(photo, appointmentId: uuid))
          .thenAnswer((_) async => const Success(stored));

      expect(
        (await routed.uploadPhoto(photo, appointmentId: uuid)).valueOrNull,
        stored,
      );
      // A demonstration visit keeps its photo in memory, never in the
      // real bucket.
      expect(
        (await routed.uploadPhoto(
          photo,
          appointmentId: DemoAppointments.pastManicureId,
        )).valueOrNull?.path,
        'p1.jpg',
      );
      verify(() => real.uploadPhoto(photo, appointmentId: uuid)).called(1);
      verifyNoMoreInteractions(real);
    });
  });
}

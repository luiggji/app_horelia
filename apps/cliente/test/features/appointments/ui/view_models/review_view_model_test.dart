import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/use_cases/submit_review.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_account.dart';
import '../../../../helpers/recording_analytics.dart';
import '../../../../helpers/review_fixtures.dart';

class _MockReviews extends Mock implements ReviewsRepository;

class _MockSubmit extends Mock implements SubmitReview;

void main() {
  late _MockReviews reviews;
  late _MockSubmit submit;
  late RecordingAnalytics analytics;
  late DemoController demo;
  late int requests;

  setUpAll(() => registerFallbackValue(emptyDraft));

  tearDown(() => demo.dispose());

  setUp(() {
    reviews = _MockReviews();
    submit = _MockSubmit();
    analytics = RecordingAnalytics();
    demo = DemoController(latency: Duration.zero);
    requests = 0;
    when(() => reviews.context(reviewAppointmentId))
        .thenAnswer((_) async => Success(canReview));
  });

  ReviewViewModel build({ReviewOrigin origin = ReviewOrigin.link}) =>
      ReviewViewModel(
        reviews,
        submit,
        reviewAppointmentId,
        newRequestId: () => 'request-${++requests}',
        auth: FakeAuthRepository(demo),
        analytics: analytics,
        origin: origin,
      );

  void answerSubmit(Result<MyReview> result, {ReviewDraft? draft}) =>
      when(() => submit(any(), onPhoto: any(named: 'onPhoto'))).thenAnswer(
        (call) async => (
          draft: draft ?? call.positionalArguments.single as ReviewDraft,
          result: result,
          failedPhotoId: null,
        ),
      );

  ReviewSuccess form({int rating = 0, AppFailure? failure}) => ReviewSuccess(
    context: canReview,
    draft: emptyDraft.copyWith(rating: rating),
    failure: failure,
  );

  group('opening', () {
    blocTest<ReviewViewModel, ReviewState>(
      'a visit she can review opens the form, once measured',
      build: () => build(origin: ReviewOrigin.past),
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.load();
      },
      expect: () => [
        const ReviewState.loading(),
        form(),
        const ReviewState.loading(),
        form(),
      ],
      verify: (_) =>
          expect(analytics.described, ['review_opened {from: past}']),
    );

    blocTest<ReviewViewModel, ReviewState>(
      'a visit she already reviewed shows her review',
      setUp: () =>
          when(() => reviews.context(reviewAppointmentId))
              .thenAnswer((_) async => Success(reviewed)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ReviewState.loading(),
        ReviewState.reviewed(context: reviewed, review: myReview),
      ],
    );

    for (final (state, reason) in [
      (ReviewContextState.notYet, ReviewUnavailableReason.notYet),
      (ReviewContextState.notAllowed, ReviewUnavailableReason.notAllowed),
      (ReviewContextState.windowClosed, ReviewUnavailableReason.windowClosed),
      // Reviewed, but the answer brought no review.
      (ReviewContextState.reviewed, ReviewUnavailableReason.notAllowed),
    ]) {
      blocTest<ReviewViewModel, ReviewState>(
        '${state.name} says why there is nothing to review',
        setUp: () =>
            when(() => reviews.context(reviewAppointmentId))
                .thenAnswer((_) async => Success(contextIn(state))),
        build: build,
        act: (viewModel) => viewModel.load(),
        expect: () => [
          const ReviewState.loading(),
          ReviewState.unavailable(reason: reason, context: contextIn(state)),
        ],
      );
    }

    blocTest<ReviewViewModel, ReviewState>(
      'a visit that is not hers is not found',
      setUp: () =>
          when(() => reviews.context(reviewAppointmentId))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ReviewState.loading(),
        const ReviewState.unavailable(reason: ReviewUnavailableReason.notFound),
      ],
      verify: (_) => expect(analytics.names, isEmpty),
    );

    blocTest<ReviewViewModel, ReviewState>(
      'a failure offers to try again',
      setUp: () =>
          when(() => reviews.context(reviewAppointmentId))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ReviewState.loading(),
        const ReviewState.failure(NetworkFailure()),
      ],
    );

    test('a guest is invited, and it loads when she comes back', () async {
      var signedIn = false;
      when(() => reviews.context(reviewAppointmentId)).thenAnswer(
        (_) async => signedIn
            ? Success(canReview)
            : const Failure(UnauthenticatedFailure()),
      );
      final viewModel = build();
      await viewModel.load();
      expect(viewModel.state, const ReviewState.guest());

      signedIn = true;
      demo.session.value = DemoSession.signedIn;
      await pumpEventQueue();
      expect(viewModel.state, form());
      await viewModel.close();
    });

    test('a session that changes while she writes keeps the form', () async {
      final viewModel = build();
      await viewModel.load();
      viewModel.setRating(4);
      demo.session.value = DemoSession.signedIn;
      await pumpEventQueue();
      expect(viewModel.state, form(rating: 4));
      await viewModel.close();
    });
  });

  group('writing', () {
    blocTest<ReviewViewModel, ReviewState>(
      'the rating, the highlights, the text and the statement',
      build: build,
      seed: form,
      act: (viewModel) => viewModel
        ..setRating(5)
        ..setRating(9)
        ..toggleHighlight(ReviewHighlight.result)
        ..toggleHighlight(ReviewHighlight.service)
        ..toggleHighlight(ReviewHighlight.result)
        ..setBody('Amei')
        ..setPhotosAuthorized(authorized: true),
      skip: 5,
      expect: () => [
        form().copyWith(
          draft: emptyDraft.copyWith(
            rating: 5,
            highlights: {ReviewHighlight.service},
            body: 'Amei',
            photosAuthorized: true,
          ),
        ),
      ],
    );

    blocTest<ReviewViewModel, ReviewState>(
      'nothing changes while it sends',
      build: build,
      seed: () => form(rating: 4).copyWith(submitting: true),
      act: (viewModel) => viewModel
        ..setRating(1)
        ..toggleHighlight(ReviewHighlight.ambience)
        ..setBody('x'),
      expect: () => <ReviewState>[],
    );
  });

  group('sending', () {
    blocTest<ReviewViewModel, ReviewState>(
      'without a rating, nothing goes',
      build: build,
      seed: form,
      act: (viewModel) => viewModel.submit(),
      expect: () => <ReviewState>[],
      verify: (_) =>
          verifyNever(() => submit(any(), onPhoto: any(named: 'onPhoto'))),
    );

    blocTest<ReviewViewModel, ReviewState>(
      'locks, sends with the request id of the screen, and is done',
      setUp: () => answerSubmit(Success(myReview)),
      build: build,
      seed: () => form(rating: 5).copyWith(
        draft: emptyDraft.copyWith(
          rating: 5,
          highlights: {ReviewHighlight.service, ReviewHighlight.result},
          body: '  Amei  ',
        ),
      ),
      act: (viewModel) => viewModel.submit(),
      expect: () => [
        isA<ReviewSuccess>().having((s) => s.submitting, 'submitting', true),
        ReviewState.done(review: myReview),
      ],
      verify: (_) {
        final sent =
            verify(() => submit(captureAny(), onPhoto: any(named: 'onPhoto')))
                    .captured
                    .single
                as ReviewDraft;
        expect(sent.requestId, 'request-1');
        expect(analytics.names, ['review_submitted']);
        expect(analytics.events.single.$2, {
          'rating': 5,
          'highlight_count': 2,
          'has_text': true,
          'photo_count': 0,
        });
      },
    );

    test('a double tap sends once', () async {
      final answer = Completer<SubmitReviewOutcome>();
      when(() => submit(any(), onPhoto: any(named: 'onPhoto')))
          .thenAnswer((_) => answer.future);
      final viewModel = build();
      await viewModel.load();
      viewModel.setRating(5);
      final first = viewModel.submit();
      final second = viewModel.submit();
      answer.complete((
        draft: emptyDraft.copyWith(rating: 5),
        result: Success(myReview),
        failedPhotoId: null,
      ));
      await Future.wait([first, second]);
      verify(() => submit(any(), onPhoto: any(named: 'onPhoto'))).called(1);
      expect(viewModel.state, ReviewState.done(review: myReview));
      await viewModel.close();
    });

    blocTest<ReviewViewModel, ReviewState>(
      'a failure keeps everything, with the notice, and is measured',
      setUp: () => answerSubmit(const Failure(NetworkFailure())),
      build: build,
      seed: () =>
          form(rating: 4)
              .copyWith(draft: emptyDraft.copyWith(rating: 4, body: 'Foi bom')),
      act: (viewModel) => viewModel.submit(),
      skip: 1,
      expect: () => [
        form(rating: 4).copyWith(
          draft: emptyDraft.copyWith(rating: 4, body: 'Foi bom'),
          failure: const NetworkFailure(),
        ),
      ],
      verify: (_) =>
          expect(analytics.described, ['review_failed {code: network}']),
    );

    blocTest<ReviewViewModel, ReviewState>(
      'trying again after a failure sends again',
      setUp: () => answerSubmit(Success(myReview)),
      build: build,
      seed: () => form(rating: 4, failure: const NetworkFailure()),
      act: (viewModel) => viewModel.submit(),
      expect: () => [
        form(rating: 4).copyWith(submitting: true),
        ReviewState.done(review: myReview),
      ],
    );

    blocTest<ReviewViewModel, ReviewState>(
      'refused as no longer allowed: says so',
      setUp: () => answerSubmit(
        const Failure(ConflictFailure(code: ConflictCodes.reviewNotAllowed)),
      ),
      build: build,
      seed: () => form(rating: 4),
      act: (viewModel) => viewModel.submit(),
      skip: 1,
      expect: () => [
        ReviewState.unavailable(
          reason: ReviewUnavailableReason.noLongerAllowed,
          context: canReview,
        ),
      ],
      verify: (_) => expect(analytics.described, [
        'review_failed {code: review_not_allowed}',
      ]),
    );

    blocTest<ReviewViewModel, ReviewState>(
      'refused as too late: the deadline is over',
      setUp: () => answerSubmit(
        const Failure(ConflictFailure(code: ConflictCodes.reviewWindowClosed)),
      ),
      build: build,
      seed: () => form(rating: 4),
      act: (viewModel) => viewModel.submit(),
      skip: 1,
      expect: () => [
        ReviewState.unavailable(
          reason: ReviewUnavailableReason.windowClosed,
          context: canReview,
        ),
      ],
    );

    test('a session over on the send invites her to sign in, and what '
        'she wrote comes back with her', () async {
      answerSubmit(const Failure(UnauthenticatedFailure()));
      final viewModel = build();
      await viewModel.load();
      viewModel.setRating(4);

      await viewModel.submit();
      expect(viewModel.state, const ReviewState.guest());

      demo.session.value = DemoSession.signedIn;
      await pumpEventQueue();
      expect(viewModel.state, form(rating: 4));
      await viewModel.close();
    });

    blocTest<ReviewViewModel, ReviewState>(
      'an account deleted elsewhere takes the same road',
      setUp: () => answerSubmit(
        const Failure(ConflictFailure(code: ConflictCodes.accountDeleted)),
      ),
      build: build,
      seed: () => form(rating: 4),
      act: (viewModel) => viewModel.submit(),
      skip: 1,
      expect: () => [const ReviewState.guest()],
    );

    blocTest<ReviewViewModel, ReviewState>(
      'refused as not found',
      setUp: () => answerSubmit(const Failure(NotFoundFailure())),
      build: build,
      seed: () => form(rating: 4),
      act: (viewModel) => viewModel.submit(),
      skip: 1,
      expect: () => [
        const ReviewState.unavailable(reason: ReviewUnavailableReason.notFound),
      ],
    );

    blocTest<ReviewViewModel, ReviewState>(
      'reviewed meanwhile elsewhere: shows that review',
      setUp: () {
        answerSubmit(
          const Failure(
            ConflictFailure(code: ConflictCodes.reviewAlreadyExists),
          ),
        );
        when(() => reviews.context(reviewAppointmentId))
            .thenAnswer((_) async => Success(reviewed));
      },
      build: build,
      seed: () => form(rating: 4),
      act: (viewModel) => viewModel.submit(),
      skip: 1,
      expect: () => [
        const ReviewState.loading(),
        ReviewState.reviewed(context: reviewed, review: myReview),
      ],
    );

    test('where each photo stands shows while it sends', () async {
      when(() => submit(any(), onPhoto: any(named: 'onPhoto')))
          .thenAnswer((call) async {
            final onPhoto =
                call.namedArguments[#onPhoto]!
                    as void Function(String, PhotoUploadStep);
            onPhoto('p1', PhotoUploadStep.uploading);
            onPhoto('p1', PhotoUploadStep.failed);
            return (
              draft: call.positionalArguments.single as ReviewDraft,
              result: const Failure<MyReview>(NetworkFailure()),
              failedPhotoId: 'p1',
            );
          });
      final viewModel = build();
      final states = <ReviewState>[];
      final subscription = viewModel.stream.listen(states.add);
      await viewModel.load();
      viewModel.setRating(5);
      await viewModel.submit();
      await pumpEventQueue();
      expect(
        states.whereType<ReviewSuccess>().map((s) => s.photos['p1']),
        containsAllInOrder([PhotoUploadStep.uploading, PhotoUploadStep.failed]),
      );
      await subscription.cancel();
      await viewModel.close();
    });
  });

  group('deleting', () {
    final seeded = ReviewState.reviewed(context: reviewed, review: myReview);

    blocTest<ReviewViewModel, ReviewState>(
      'deletes, is measured, and opens the visit again',
      setUp: () =>
          when(() => reviews.delete(myReview.id))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => seeded,
      act: (viewModel) => viewModel.deleteReview(),
      expect: () => [
        ReviewState.reviewed(
          context: reviewed,
          review: myReview,
          deleting: true,
        ),
        const ReviewState.loading(),
        form(),
      ],
      verify: (_) =>
          expect(analytics.names, ['review_deleted', 'review_opened']),
    );

    blocTest<ReviewViewModel, ReviewState>(
      'a failure keeps her review, with the notice',
      setUp: () =>
          when(() => reviews.delete(myReview.id))
              .thenAnswer((_) async => const Failure(ServerFailure())),
      build: build,
      seed: () => seeded,
      act: (viewModel) => viewModel.deleteReview(),
      skip: 1,
      expect: () => [
        ReviewState.reviewed(
          context: reviewed,
          review: myReview,
          failure: const ServerFailure(),
        ),
      ],
    );

    blocTest<ReviewViewModel, ReviewState>(
      'already gone: loads what the visit is now',
      setUp: () =>
          when(() => reviews.delete(myReview.id))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      seed: () => seeded,
      act: (viewModel) => viewModel.deleteReview(),
      skip: 1,
      expect: () => [const ReviewState.loading(), form()],
    );

    blocTest<ReviewViewModel, ReviewState>(
      'a second tap while it deletes does nothing',
      build: build,
      seed: () => ReviewState.reviewed(
        context: reviewed,
        review: myReview,
        deleting: true,
      ),
      act: (viewModel) => viewModel.deleteReview(),
      expect: () => <ReviewState>[],
    );
  });

  test('the origin of a link is read from its name', () {
    expect(ReviewOrigin.parse('notification'), ReviewOrigin.notification);
    expect(ReviewOrigin.parse('push'), ReviewOrigin.push);
    expect(ReviewOrigin.parse(null), ReviewOrigin.link);
    expect(ReviewOrigin.parse('other'), ReviewOrigin.link);
  });
}

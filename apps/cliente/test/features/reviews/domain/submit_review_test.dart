import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/use_cases/submit_review.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockReviews extends Mock implements ReviewsRepository;

ReviewPhotoDraft _photo(String id) => ReviewPhotoDraft(
  id: id,
  large: Uint8List(3),
  small: Uint8List(1),
  width: 4,
  height: 3,
);

UploadedPhoto _uploaded(String id) =>
    UploadedPhoto(path: '$id.jpg', width: 4, height: 3, byteSize: 3);

void main() {
  late _MockReviews reviews;
  late SubmitReview submit;
  late List<String> steps;

  final review = MyReview(
    id: 'r1',
    appointmentId: 'a1',
    status: MyReviewStatus.published,
    rating: 5,
    authorName: 'Lívia S.',
    publishedAt: ZonedDateTime.fromUtc(
      DateTime.utc(2026, 12, 2, 16),
      EstablishmentTimeZone.saoPaulo,
    ),
  );

  setUpAll(() {
    registerFallbackValue(_photo('fallback'));
    registerFallbackValue(const ReviewDraft(appointmentId: '', requestId: ''));
  });

  setUp(() {
    reviews = _MockReviews();
    submit = SubmitReview(reviews);
    steps = [];
    when(
      () => reviews.uploadPhoto(
        any(),
        appointmentId: any(named: 'appointmentId'),
      ),
    ).thenAnswer(
      (call) async => Success(
        _uploaded((call.positionalArguments.single as ReviewPhotoDraft).id),
      ),
    );
    when(() => reviews.submit(any())).thenAnswer((_) async => Success(review));
  });

  void record(String id, PhotoUploadStep step) => steps.add('$id:${step.name}');

  final draft = ReviewDraft(
    appointmentId: 'a1',
    requestId: 'q1',
    rating: 5,
    photos: [_photo('p1'), _photo('p2')],
    photosAuthorized: true,
  );

  test('a photo the database refuses as invalid is no longer marked as up, '
      'so trying again sends it anew', () async {
    when(() => reviews.submit(any())).thenAnswer(
      (_) async => const Failure(
        ConflictFailure(code: ConflictCodes.reviewPhotoInvalid),
      ),
    );

    final outcome = await submit(draft, onPhoto: record);

    expect(
      outcome.result.failureOrNull,
      const ConflictFailure(code: ConflictCodes.reviewPhotoInvalid),
    );
    expect(outcome.draft.photos.any((photo) => photo.isUploaded), isFalse);
    expect(steps.skip(4), ['p1:failed', 'p2:failed']);

    steps.clear();
    await submit(outcome.draft, onPhoto: record);
    expect(steps.where((step) => step.endsWith(':uploading')), [
      'p1:uploading',
      'p2:uploading',
    ]);
  });

  test(
    'uploads each photo in order, then publishes with all of them',
    () async {
      final outcome = await submit(draft, onPhoto: record);
      expect(steps, [
        'p1:uploading',
        'p1:uploaded',
        'p2:uploading',
        'p2:uploaded',
      ]);
      expect(outcome.result.valueOrNull, review);
      expect(outcome.failedPhotoId, isNull);
      final sent =
          verify(() => reviews.submit(captureAny())).captured.single
              as ReviewDraft;
      expect(sent.photos.every((photo) => photo.isUploaded), isTrue);
      expect(sent.requestId, 'q1');
    },
  );

  test('without photos, publishes at once', () async {
    final outcome = await submit(draft.copyWith(photos: const []));
    expect(outcome.result.isSuccess, isTrue);
    verifyNever(
      () => reviews.uploadPhoto(
        any(),
        appointmentId: any(named: 'appointmentId'),
      ),
    );
  });

  test('a photo that fails stops it, keeping the ones already up', () async {
    when(
      () => reviews.uploadPhoto(
        any(that: _withId('p2')),
        appointmentId: any(named: 'appointmentId'),
      ),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));
    final outcome = await submit(draft, onPhoto: record);
    expect(outcome.result.failureOrNull, isA<NetworkFailure>());
    expect(outcome.failedPhotoId, 'p2');
    expect(steps.last, 'p2:failed');
    expect(outcome.draft.photos.first.isUploaded, isTrue);
    expect(outcome.draft.photos.last.isUploaded, isFalse);
    verifyNever(() => reviews.submit(any()));
  });

  test('trying again does not upload again what already went', () async {
    when(
      () => reviews.uploadPhoto(
        any(that: _withId('p2')),
        appointmentId: any(named: 'appointmentId'),
      ),
    ).thenAnswer((_) async => const Failure(NetworkFailure()));
    final first = await submit(draft);
    when(
      () => reviews.uploadPhoto(
        any(that: _withId('p2')),
        appointmentId: any(named: 'appointmentId'),
      ),
    ).thenAnswer((_) async => Success(_uploaded('p2')));
    final second = await submit(first.draft, onPhoto: record);
    expect(second.result.isSuccess, isTrue);
    expect(steps, ['p2:uploading', 'p2:uploaded']);
    verify(
      () => reviews.uploadPhoto(
        any(that: _withId('p1')),
        appointmentId: any(named: 'appointmentId'),
      ),
    ).called(1);
  });

  test('a refusal of the database comes back with the draft', () async {
    when(() => reviews.submit(any())).thenAnswer(
      (_) async => const Failure(
        ConflictFailure(code: ConflictCodes.reviewWindowClosed),
      ),
    );
    final outcome = await submit(draft);
    expect(
      outcome.result.failureOrNull,
      const ConflictFailure(code: ConflictCodes.reviewWindowClosed),
    );
    expect(outcome.draft.photos.every((photo) => photo.isUploaded), isTrue);
  });

  test('a double tap joins the sending in progress', () async {
    final answer = Completer<Result<MyReview>>();
    when(() => reviews.submit(any())).thenAnswer((_) => answer.future);
    final plain = draft.copyWith(photos: const []);
    final first = submit(plain);
    final second = submit(plain);
    answer.complete(Success(review));
    expect((await first).result.valueOrNull, review);
    expect((await second).result.valueOrNull, review);
    verify(() => reviews.submit(any())).called(1);

    // Once it answered, a new call sends again (with the same request id).
    await submit(plain);
    verify(() => reviews.submit(any())).called(1);
  });

  test('lists the photos still to go up', () {
    final half = draft.copyWith(
      photos: [
        _photo('p1').copyWith(uploaded: _uploaded('p1')),
        _photo('p2'),
      ],
    );
    expect(half.pendingPhotos.map((photo) => photo.id), ['p2']);
  });
}

Matcher _withId(String id) =>
    isA<ReviewPhotoDraft>().having((photo) => photo.id, 'id', id);

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/data/repositories/supabase_salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/data/services/salon_reviews_service.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockService extends Mock implements SalonReviewsService;

Object? _fixture(String name) => jsonDecode(
  File('../../supabase/tests/fixtures/rpc/$name.json').readAsStringSync(),
);

PostgrestException _refusal(String message, [String code = 'P0001']) =>
    PostgrestException(message: message, code: code);

void main() {
  late _MockService service;
  late SupabaseSalonReviewsRepository repository;

  setUp(() {
    service = _MockService();
    repository = SupabaseSalonReviewsRepository(service);
  });

  group('list', () {
    test('asks with the filter and the cursor and reads the page', () async {
      when(
        () => service.listSalonReviews(
          establishmentId: 'e1',
          filter: 'unanswered',
          cursor: 'c1',
        ),
      ).thenAnswer((_) async => _fixture('list_salon_reviews'));
      final result = await repository.list(
        'e1',
        filter: ReviewFilter.unanswered,
        cursor: 'c1',
      );
      expect(result.valueOrNull?.reviews, hasLength(6));
    });

    test('forbidden reads as a permission failure', () async {
      when(
        () => service.listSalonReviews(
          establishmentId: any(named: 'establishmentId'),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      ).thenThrow(_refusal('forbidden', '42501'));
      final result = await repository.list('e1');
      expect(result.failureOrNull, isA<PermissionFailure>());
    });
  });

  group('saveReply', () {
    test('answers the review as the server has it', () async {
      when(() => service.saveReviewReply('r1', 'Obrigada!'))
          .thenAnswer((_) async => _fixture('save_review_reply'));
      final result = await repository.saveReply('r1', 'Obrigada!');
      expect(result.valueOrNull?.reply?.body, isNotEmpty);
    });

    for (final (message, code, expected) in [
      (
        'review_not_published',
        'P0001',
        const ConflictFailure(code: SalonReviewCodes.reviewNotPublished),
      ),
      (
        'invalid_request',
        'P0001',
        const ConflictFailure(code: SalonReviewCodes.invalidRequest),
      ),
    ]) {
      test('$message reads as its conflict', () async {
        when(() => service.saveReviewReply(any(), any()))
            .thenThrow(_refusal(message, code));
        final result = await repository.saveReply('r1', 'x');
        expect(result.failureOrNull, expected);
      });
    }

    test('not_found reads as not found (a review of another salon)', () async {
      when(() => service.saveReviewReply(any(), any()))
          .thenThrow(_refusal('not_found', 'P0002'));
      final result = await repository.saveReply('r1', 'x');
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('an answer the app cannot read is an unexpected failure', () async {
      when(() => service.saveReviewReply(any(), any()))
          .thenAnswer((_) async => {'id': 'r1'});
      final result = await repository.saveReply('r1', 'x');
      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });
  });

  test('deleteReply answers the review without the reply', () async {
    when(() => service.deleteReviewReply('r1'))
        .thenAnswer((_) async => _fixture('delete_review_reply'));
    final result = await repository.deleteReply('r1');
    expect(result.valueOrNull?.reply, isNull);
  });

  group('requestAnalysis', () {
    test('sends the reason code and the clean note', () async {
      when(() => service.requestReviewAnalysis('r1', 'other', 'Não é cliente'))
          .thenAnswer((_) async => _fixture('request_review_analysis'));
      final result = await repository.requestAnalysis(
        'r1',
        ReviewReportReason.other,
        note: '  Não é cliente ',
      );
      expect(result.valueOrNull?.status, ReviewReportStatus.open);
    });

    test('an empty note goes as null', () async {
      when(() => service.requestReviewAnalysis('r1', 'offensive', null))
          .thenAnswer((_) async => _fixture('request_review_analysis'));
      final result = await repository.requestAnalysis(
        'r1',
        ReviewReportReason.offensive,
        note: '  ',
      );
      expect(result.isSuccess, isTrue);
    });

    test('report_already_decided reads as its conflict', () async {
      when(() => service.requestReviewAnalysis(any(), any(), any()))
          .thenThrow(_refusal('report_already_decided'));
      final result = await repository.requestAnalysis(
        'r1',
        ReviewReportReason.offensive,
      );
      expect(
        result.failureOrNull,
        const ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided),
      );
    });

    test('an answer without a request is an unexpected failure', () async {
      when(() => service.requestReviewAnalysis(any(), any(), any()))
          .thenAnswer((_) async => {'report': null});
      final result = await repository.requestAnalysis(
        'r1',
        ReviewReportReason.offensive,
      );
      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });
  });

  test('publicStats reads the summary of the public read', () async {
    when(() => service.getPublicPlaceReviews('e1'))
        .thenAnswer((_) async => _fixture('get_public_place_reviews'));
    final result = await repository.publicStats('e1');
    expect(result.valueOrNull?.starCounts, [3, 2, 0, 0, 0]);
  });

  test('a salon without a public place reads as not found', () async {
    when(() => service.getPublicPlaceReviews(any()))
        .thenThrow(_refusal('not_found', 'P0002'));
    final result = await repository.publicStats('e1');
    expect(result.failureOrNull, isA<NotFoundFailure>());
  });

  test('photo comes from the service', () {
    final request = ReviewPhotoRequest(
      url: Uri.parse('https://x/a.jpg'),
      headers: const {},
    );
    when(() => service.photo('a.jpg')).thenReturn(request);
    expect(repository.photo('a.jpg'), request);
  });

  group('photoRequest', () {
    test('reads the private bucket with the key and the session', () {
      final request = photoRequest(
        storageUrl: 'https://p.supabase.co/storage/v1/',
        publishableKey: 'sb_publishable_x',
        accessToken: 'token',
        path: '5eed.jpg',
      );
      expect(
        request?.url.toString(),
        'https://p.supabase.co/storage/v1/object/authenticated/review-media/5eed.jpg',
      );
      expect(request?.headers, {
        'apikey': 'sb_publishable_x',
        'Authorization': 'Bearer token',
      });
    });

    test('nothing without a session, a key or a plain file name', () {
      ReviewPhotoRequest? ask({
        String? key = 'k',
        String? token = 't',
        String path = 'a.jpg',
      }) => photoRequest(
        storageUrl: 'https://p/storage/v1',
        publishableKey: key,
        accessToken: token,
        path: path,
      );
      expect(ask(), isNotNull);
      expect(ask(token: null), isNull);
      expect(ask(key: null), isNull);
      expect(ask(path: ''), isNull);
      expect(ask(path: '../a.jpg'), isNull);
      expect(ask(path: 'x/a.jpg'), isNull);
    });
  });
}

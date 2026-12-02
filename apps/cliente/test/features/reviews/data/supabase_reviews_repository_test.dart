import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/supabase_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/services/reviews_service.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) =>
    jsonDecode(File('$_fixtures/$name.json').readAsStringSync());

/// A refusal of the database as `postgrest` throws it, from its fixture.
PostgrestException _refusal(String name) {
  final json = _fixture(name)! as Map<String, dynamic>;
  return PostgrestException(
    message: json['message'] as String,
    code: json['code'] as String?,
  );
}

const String _appointment = '1fed3483-728a-4a29-aab7-ecf8f9618fd0';

/// A server that answers each function with what the test set.
class _Server {
  final List<({String function, Map<String, Object?> params})> calls = [];
  final Map<String, Object? Function()> answers = {};
  final List<String> uploads = [];
  final Map<String, Exception> uploadErrors = {};

  Future<Object?> rpc(String function, Map<String, Object?> params) async {
    calls.add((function: function, params: params));
    return answers[function]!();
  }

  Future<void> upload(String path, Uint8List bytes) async {
    uploads.add(path);
    final error = uploadErrors[path];
    if (error != null) throw error;
  }
}

void main() {
  late _Server server;
  late String? account;
  late SupabaseReviewsRepository repository;

  setUp(() {
    server = _Server();
    account = 'account-1';
    repository = SupabaseReviewsRepository(
      service: ReviewsService(
        server.rpc,
        upload: server.upload,
        accountId: () => account,
      ),
      mapper: ReviewMapper(
        catalogMediaUrl: (path) => 'catalog/$path',
        reviewMediaUrl: (path) => 'review/$path',
      ),
    );
  });

  final photo = ReviewPhotoDraft(
    id: 'f1d0c7aa-0000-4000-8000-000000000001',
    large: Uint8List(812),
    small: Uint8List(90),
    width: 1536,
    height: 2048,
  );

  group('context', () {
    test('reads the state of the visit', () async {
      server.answers['get_review_context'] = () =>
          _fixture('get_review_context');
      final result = await repository.context(_appointment);
      expect(result.valueOrNull!.state, ReviewContextState.canReview);
      expect(server.calls.single.params, {'p_appointment_id': _appointment});
    });

    test('a visit that is not hers is not found', () async {
      server.answers['get_review_context'] = () =>
          throw _refusal('get_review_context.refusal.not_found');
      expect(
        (await repository.context(_appointment)).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('a guest calls nothing', () async {
      account = null;
      expect(
        (await repository.context(_appointment)).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(server.calls, isEmpty);
    });

    test('without internet, a network failure', () async {
      server.answers['get_review_context'] = () =>
          throw const SocketException('offline');
      expect(
        (await repository.context(_appointment)).failureOrNull,
        isA<NetworkFailure>(),
      );
    });
  });

  group('submit', () {
    final draft = ReviewDraft(
      appointmentId: _appointment,
      requestId: '7a1f0000-0000-4000-8000-000000000009',
      rating: 5,
      highlights: {ReviewHighlight.result, ReviewHighlight.punctuality},
      body: '  Amei o resultado!  ',
      photos: [
        photo.copyWith(
          uploaded: const UploadedPhoto(
            path: 'f1d0c7aa-0000-4000-8000-000000000001.jpg',
            width: 1536,
            height: 2048,
            byteSize: 812,
          ),
        ),
      ],
      photosAuthorized: true,
    );

    test('sends everything in the order of the screen, trimmed', () async {
      server.answers['submit_review'] = () => _fixture('submit_review');
      final result = await repository.submit(draft);
      expect(result.valueOrNull!.storePromptEligible, isTrue);
      expect(server.calls.single.params, {
        'p_appointment_id': _appointment,
        'p_rating': 5,
        'p_highlights': ['punctuality', 'result'],
        'p_body': 'Amei o resultado!',
        'p_photos': [
          {
            'path': 'f1d0c7aa-0000-4000-8000-000000000001.jpg',
            'width': 1536,
            'height': 2048,
            'byte_size': 812,
          },
        ],
        'p_photos_authorized': true,
        'p_request_id': '7a1f0000-0000-4000-8000-000000000009',
      });
    });

    test('reads the dates in the zone of the context read before', () async {
      server.answers['get_review_context'] = () =>
          _fixture('get_review_context');
      server.answers['submit_review'] = () => _fixture('submit_review');
      await repository.context(_appointment);
      final review = (await repository.submit(draft)).valueOrNull!;
      expect(review.publishedAt.zone.name, 'America/Sao_Paulo');
      expect(review.publishedAt.day, 1);
    });

    test('without photos, sends no statement and no text when blank', () async {
      server.answers['submit_review'] = () => _fixture('submit_review');
      await repository.submit(
        draft.copyWith(photos: const [], body: '   ', highlights: const {}),
      );
      final params = server.calls.single.params;
      expect(params['p_photos'], isEmpty);
      expect(params['p_photos_authorized'], isFalse);
      expect(params['p_body'], isNull);
      expect(params['p_highlights'], isEmpty);
    });

    test('a photo not uploaded yet is never sent', () async {
      final result = await repository.submit(draft.copyWith(photos: [photo]));
      expect(
        result.failureOrNull,
        const ConflictFailure(code: ConflictCodes.reviewPhotoInvalid),
      );
      expect(server.calls, isEmpty);
    });

    for (final code in [
      ConflictCodes.reviewWindowClosed,
      ConflictCodes.reviewAlreadyExists,
      ConflictCodes.photoAuthorizationRequired,
      ConflictCodes.reviewNotAllowed,
    ]) {
      test('the refusal $code becomes its conflict', () async {
        server.answers['submit_review'] = () =>
            throw _refusal('submit_review.refusal.$code');
        expect(
          (await repository.submit(draft)).failureOrNull,
          ConflictFailure(code: code),
        );
      });
    }

    test('an account deleted meanwhile is refused', () async {
      server.answers['submit_review'] = () => throw const PostgrestException(
        message: 'account_deleted',
        code: 'P0001',
      );
      expect(
        (await repository.submit(draft)).failureOrNull,
        const ConflictFailure(code: ConflictCodes.accountDeleted),
      );
    });

    test('a guest calls nothing', () async {
      account = null;
      expect(
        (await repository.submit(draft)).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(server.calls, isEmpty);
    });
  });

  group('delete', () {
    test('deletes by the id of the review', () async {
      server.answers['delete_my_review'] = () => _fixture('delete_my_review');
      expect((await repository.delete('r1')).isSuccess, isTrue);
      expect(server.calls.single.params, {'p_review_id': 'r1'});
    });

    test('one that is not hers is not found', () async {
      server.answers['delete_my_review'] = () =>
          throw const PostgrestException(message: 'not_found', code: 'P0002');
      expect(
        (await repository.delete('r1')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('a guest calls nothing', () async {
      account = null;
      expect(
        (await repository.delete('r1')).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
    });
  });

  group('placeReviews', () {
    test('a guest reads them too, with the filter and the cursor', () async {
      account = null;
      server.answers['get_public_place_reviews'] = () =>
          _fixture('get_public_place_reviews');
      final result = await repository.placeReviews(
        'place-1',
        filter: const ReviewFilter('unhas'),
        cursor: 'c1',
      );
      expect(result.valueOrNull!.totalLive, 5);
      expect(server.calls.single.params, {
        'p_establishment_id': 'place-1',
        'p_filter': 'unhas',
        'p_cursor': 'c1',
        'p_limit': 20,
      });
    });

    test('a place that is not public is not found', () async {
      server.answers['get_public_place_reviews'] = () =>
          throw const PostgrestException(message: 'not_found', code: 'P0002');
      expect(
        (await repository.placeReviews('place-1')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('an answer out of the contract is an unexpected failure', () async {
      server.answers['get_public_place_reviews'] = () => {
        'reviews': <Object?>[],
      };
      expect(
        (await repository.placeReviews('place-1')).failureOrNull,
        isA<UnexpectedFailure>(),
      );
    });
  });

  group('uploadPhoto', () {
    test('sends both versions, named only by the random id', () async {
      final result = await repository.uploadPhoto(
        photo,
        appointmentId: _appointment,
      );
      expect(server.uploads, [
        'f1d0c7aa-0000-4000-8000-000000000001.jpg',
        'f1d0c7aa-0000-4000-8000-000000000001.sm.jpg',
      ]);
      expect(
        result.valueOrNull,
        const UploadedPhoto(
          path: 'f1d0c7aa-0000-4000-8000-000000000001.jpg',
          width: 1536,
          height: 2048,
          byteSize: 812,
        ),
      );
    });

    test('a version already there from an attempt before is kept', () async {
      server.uploadErrors['f1d0c7aa-0000-4000-8000-000000000001.jpg'] =
          const StorageException('Duplicate', statusCode: '409');
      expect(
        (await repository.uploadPhoto(
          photo,
          appointmentId: _appointment,
        )).isSuccess,
        isTrue,
      );
      expect(server.uploads, hasLength(2));
    });

    test('a failure stops before the small version', () async {
      server.uploadErrors['f1d0c7aa-0000-4000-8000-000000000001.jpg'] =
          const SocketException('offline');
      expect(
        (await repository.uploadPhoto(
          photo,
          appointmentId: _appointment,
        )).failureOrNull,
        isA<NetworkFailure>(),
      );
      expect(server.uploads, hasLength(1));
    });

    test('a guest uploads nothing', () async {
      account = null;
      expect(
        (await repository.uploadPhoto(
          photo,
          appointmentId: _appointment,
        )).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(server.uploads, isEmpty);
    });
  });
}

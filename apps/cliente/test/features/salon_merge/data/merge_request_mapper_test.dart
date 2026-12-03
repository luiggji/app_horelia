import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/salon_merge/data/mappers/merge_request_mapper.dart';
import 'package:horelia_cliente/features/salon_merge/data/models/merge_request_dto.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) =>
    jsonDecode(File('$_fixtures/$name.json').readAsStringSync());

Map<String, Object?> requestJson({
  String state = 'pending',
  Object? completed = 6,
  Object? upcoming = 1,
  String timezone = 'America/Sao_Paulo',
}) => {
  'id': 'r1',
  'state': state,
  'establishment': {'id': 'e1', 'name': 'Studio Bela Flor'},
  'completed_count': completed,
  'upcoming_count': upcoming,
  'expires_at': '2026-12-09T15:00:00+00:00',
  'timezone': timezone,
};

void main() {
  group('the request (get_merge_request)', () {
    test('reads the sample answer, with the deadline in the zone of the '
        'salon', () {
      final request = MergeRequestMapper.toRequest(
        MergeRequestDto.read(_fixture('get_merge_request')),
      );

      expect(request.id, 'e2d4f6a8-1b3c-4d5e-8f70-9a1b2c3d4e01');
      expect(request.status, MergeRequestStatus.pending);
      expect(request.establishmentId, '5eed0000-0000-4000-8000-0000000000e1');
      expect(request.establishmentName, 'Studio Bela Flor');
      expect(request.completedCount, 6);
      expect(request.upcomingCount, 1);
      expect(request.expiresAt.utc, DateTime.utc(2026, 12, 9, 15));
      expect(request.expiresAt.zone.name, 'America/Sao_Paulo');
      // 15:00 UTC is noon in Brasília.
      expect(request.expiresAt.hour, 12);
      expect(request.expiresAt.day, 9);
    });

    test('reads every state the database says', () {
      for (final (value, status) in [
        ('pending', MergeRequestStatus.pending),
        ('expired', MergeRequestStatus.expired),
        ('accepted', MergeRequestStatus.accepted),
        ('declined', MergeRequestStatus.declined),
        ('cancelled', MergeRequestStatus.cancelled),
      ]) {
        expect(
          MergeRequestMapper.toRequest(
            MergeRequestDto.read(requestJson(state: value)),
          ).status,
          status,
        );
      }
    });

    test('missing counts are zero, never negative', () {
      final missing = MergeRequestMapper.toRequest(
        MergeRequestDto.read(requestJson(completed: null, upcoming: null)),
      );
      expect((missing.completedCount, missing.upcomingCount), (0, 0));
      final negative = MergeRequestMapper.toRequest(
        MergeRequestDto.read(requestJson(completed: -1, upcoming: -2)),
      );
      expect((negative.completedCount, negative.upcomingCount), (0, 0));
    });

    test('a state or a zone the app does not know breaks the contract', () {
      expect(
        () => MergeRequestMapper.toRequest(
          MergeRequestDto.read(requestJson(state: 'merged')),
        ),
        throwsFormatException,
      );
      expect(
        () => MergeRequestMapper.toRequest(
          MergeRequestDto.read(requestJson(timezone: 'Mars/Olympus')),
        ),
        throwsFormatException,
      );
      expect(() => MergeRequestDto.read('nope'), throwsFormatException);
      expect(
        () => MergeRequestDto.read({...requestJson(), 'establishment': null}),
        throwsFormatException,
      );
    });
  });

  group('the answer (answer_merge_request)', () {
    test('reads the sample answer', () {
      final answer = MergeRequestMapper.toAnswer(
        MergeAnswerDto.read(_fixture('answer_merge_request')),
      );
      expect(answer.status, MergeRequestStatus.accepted);
      expect(answer.movedAppointments, 7);
    });

    test('a declined answer moves nothing', () {
      final answer = MergeRequestMapper.toAnswer(
        MergeAnswerDto.read({'state': 'declined'}),
      );
      expect(answer.status, MergeRequestStatus.declined);
      expect(answer.movedAppointments, 0);
    });
  });

  group('the refusals', () {
    ConflictFailure answered(Object? detail) => ConflictFailure(
      code: ConflictCodes.mergeRequestAnswered,
      cause: PostgrestException(
        message: ConflictCodes.mergeRequestAnswered,
        code: 'P0001',
        details: detail,
      ),
    );

    test('answered elsewhere carries the state it has (sample refusal)', () {
      final json =
          _fixture('answer_merge_request.refusal.merge_request_answered')!
              as Map<String, Object?>;
      final failure = MergeRequestMapper.failure(
        answered(json['detail']),
      ) as ConflictFailure;
      expect(failure.code, ConflictCodes.mergeRequestAnswered);
      expect(
        (failure.cause! as AnsweredMergeRequest).status,
        MergeRequestStatus.declined,
      );
      expect(
        (MergeRequestMapper.failure(answered('accepted')) as ConflictFailure)
            .cause
            .toString(),
        'AnsweredMergeRequest(accepted)',
      );
    });

    test('a detail it cannot read leaves the failure as it is', () {
      final unknown = answered('merged');
      expect(MergeRequestMapper.failure(unknown), same(unknown));
      final none = answered(null);
      expect(MergeRequestMapper.failure(none), same(none));
      const bare = ConflictFailure(code: ConflictCodes.mergeRequestAnswered);
      expect(MergeRequestMapper.failure(bare), same(bare));
    });

    test('the other failures stay as they are', () {
      const expired = ConflictFailure(code: ConflictCodes.mergeRequestExpired);
      expect(MergeRequestMapper.failure(expired), same(expired));
      const offline = NetworkFailure();
      expect(MergeRequestMapper.failure(offline), same(offline));
    });
  });
}

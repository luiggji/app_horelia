import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/salon_merge/data/repositories/supabase_merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/data/services/merge_request_service.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_agenda.dart';

const String _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) =>
    jsonDecode(File('$_fixtures/$name.json').readAsStringSync());

PostgrestException _refusal(String name) {
  final json = _fixture(name)! as Map<String, Object?>;
  return PostgrestException(
    message: json['message']! as String,
    code: json['code'] as String?,
    details: json['detail'],
  );
}

const String _id = 'e2d4f6a8-1b3c-4d5e-8f70-9a1b2c3d4e01';

void main() {
  late List<AgendaCall> calls;
  late Map<String, Object? Function(Map<String, Object?>)> answers;
  late String? account;
  late SupabaseMergeRequestRepository repository;

  void answer(String function, Object? value) =>
      answers[function] = (_) => value;

  setUp(() {
    calls = [];
    answers = {};
    account = agendaAccountId;
    repository = SupabaseMergeRequestRepository(
      MergeRequestService((function, params) async {
        calls.add((function: function, params: params));
        final value = answers[function]!(params);
        if (value is Exception) throw value;
        return value;
      }, accountId: () => account),
    );
  });

  test('reads the request by its id', () async {
    answer('get_merge_request', _fixture('get_merge_request'));

    final result = await repository.get(_id);

    expect(result.valueOrNull?.establishmentName, 'Studio Bela Flor');
    expect(calls.single.function, 'get_merge_request');
    expect(calls.single.params, {'p_request_id': _id});
  });

  test(
    'the logo of the salon goes through the address of the bucket',
    () async {
      final logo = {
        ..._fixture('get_merge_request')! as Map<String, Object?>,
        'establishment': {
          'id': 'e1',
          'name': 'Studio Bela Flor',
          'logo_path': 'e1/logo.webp',
        },
      };
      Future<Object?> rpc(
        String function,
        Map<String, Object?>? params,
      ) async => logo;
      final withBucket = SupabaseMergeRequestRepository(
        MergeRequestService(
          rpc,
          accountId: () => account,
          mediaUrl: (path) => 'https://media.test/$path',
        ),
      );
      final withoutBucket = SupabaseMergeRequestRepository(
        MergeRequestService(rpc, accountId: () => account),
      );

      expect(
        (await withBucket.get(_id)).valueOrNull?.logoRef,
        'https://media.test/e1/logo.webp',
      );
      expect(
        (await withoutBucket.get(_id)).valueOrNull?.logoRef,
        'e1/logo.webp',
      );
    },
  );

  test('sends her answer, yes or no', () async {
    answer('answer_merge_request', _fixture('answer_merge_request'));

    final accepted = await repository.answer(_id, accept: true);
    await repository.answer(_id, accept: false);

    expect(accepted.valueOrNull?.status, MergeRequestStatus.accepted);
    expect(accepted.valueOrNull?.movedAppointments, 7);
    expect(
      [for (final call in calls) call.params],
      [
        {'p_request_id': _id, 'p_accept': true},
        {'p_request_id': _id, 'p_accept': false},
      ],
    );
  });

  test('a guest calls nothing and is asked to sign in', () async {
    account = null;

    expect(
      (await repository.get(_id)).failureOrNull,
      isA<UnauthenticatedFailure>(),
    );
    expect(
      (await repository.answer(_id, accept: true)).failureOrNull,
      isA<UnauthenticatedFailure>(),
    );
    expect(calls, isEmpty);
  });

  test('not hers or missing is not found', () async {
    answer(
      'get_merge_request',
      const PostgrestException(message: 'not_found', code: 'P0002'),
    );

    expect((await repository.get(_id)).failureOrNull, isA<NotFoundFailure>());
  });

  test('the refusals of the answer, from the sample answers', () async {
    answer(
      'answer_merge_request',
      _refusal('answer_merge_request.refusal.merge_request_answered'),
    );
    final answered =
        (await repository.answer(_id, accept: true)).failureOrNull!
            as ConflictFailure;
    expect(answered.code, ConflictCodes.mergeRequestAnswered);
    expect(
      (answered.cause! as AnsweredMergeRequest).status,
      MergeRequestStatus.declined,
    );

    answer(
      'answer_merge_request',
      _refusal('answer_merge_request.refusal.merge_request_expired'),
    );
    expect(
      (await repository.answer(_id, accept: true)).failureOrNull,
      isA<ConflictFailure>().having(
        (failure) => failure.code,
        'code',
        ConflictCodes.mergeRequestExpired,
      ),
    );
  });

  test('an answer out of the contract is an unexpected failure', () async {
    answer('get_merge_request', {'id': 'r1'});

    expect((await repository.get(_id)).failureOrNull, isA<UnexpectedFailure>());
  });

  test('an id that is not a UUID is not found, without a call', () async {
    for (final id in ['abc', '1; drop table', '', 'e2d4f6a8-1b3c-4d5e-8f70']) {
      expect((await repository.get(id)).failureOrNull, isA<NotFoundFailure>());
      expect(
        (await repository.answer(id, accept: true)).failureOrNull,
        isA<NotFoundFailure>(),
      );
    }
    expect(calls, isEmpty);
  });

  test(
    'a server failure keeps its code, never the text of the server',
    () async {
      answers['get_merge_request'] = (_) => const PostgrestException(
        message: 'invalid input syntax for type uuid: "segredo"',
        code: '22P02',
      );

      final failure = (await repository.get(_id)).failureOrNull;

      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).code, '22P02');
      expect(failure.cause, isNull);
    },
  );
}

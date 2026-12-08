// `accept_invitation` answers the id of the membership it made, not the
// salon (found by E70, spec 010): the services read the salon of that
// membership, so the panel opens the salon she joined instead of
// "/e/<membership id>" ("Sem acesso a este salão").
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/invitations_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _membership = '11111111-1111-4111-8111-111111111111';
const _salon = '22222222-2222-4222-8222-222222222222';
const _json = {'content-type': 'application/json; charset=utf-8'};

/// A client whose database answers the membership from the function and
/// the salon from the table; [calls] keeps what was asked.
SupabaseClient _client(List<String> calls, {Object? answer = _membership}) =>
    SupabaseClient(
      'http://localhost:54321',
      'publishable',
      httpClient: MockClient((request) async {
        calls.add('${request.method} ${request.url.path}?${request.url.query}');
        if (request.url.path.endsWith('/rpc/accept_invitation')) {
          expect(jsonDecode(request.body), {'p_invitation_id': 'i1'});
          return http.Response(
            jsonEncode(answer),
            200,
            headers: _json,
            request: request,
          );
        }
        return http.Response(
          jsonEncode({'establishment_id': _salon}),
          200,
          headers: _json,
          request: request,
        );
      }),
    );

void main() {
  group('accepting an invitation answers the salon', () {
    test('the invitations service reads the salon of the membership', () async {
      final calls = <String>[];
      final service = SupabaseInvitationsService(_client(calls));
      expect(await service.acceptInvitation('i1'), _salon);
      expect(calls, hasLength(2));
      expect(calls.last, contains('/rest/v1/memberships'));
      expect(calls.last, contains('id=eq.$_membership'));
      expect(calls.last, contains('select=establishment_id'));
    });

    test('the salons service does the same', () async {
      final calls = <String>[];
      final service = SupabaseEstablishmentsService(_client(calls));
      expect(await service.acceptInvitation('i1'), _salon);
      expect(calls.last, contains('id=eq.$_membership'));
    });

    test('an answer that is not an id goes back for the mapper', () async {
      final calls = <String>[];
      final service = SupabaseInvitationsService(_client(calls, answer: 3));
      expect(await service.acceptInvitation('i1'), 3);
      expect(calls, hasLength(1));
    });
  });
}

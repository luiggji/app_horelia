import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/services/profile_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_supabase.dart';

void main() {
  late FakeSupabase server;
  late ProfileService service;

  setUp(() {
    server = FakeSupabase();
    service = ProfileService(server.client);
  });

  test('reads her own line of profiles', () async {
    server.respond = (_) async => json200([
      {'full_name': 'Ana Souza', 'phone_e164': '+5543999998888'},
    ]);

    final row = await service.readOwn(fakeAccountId);

    expect(row, {'full_name': 'Ana Souza', 'phone_e164': '+5543999998888'});
    expect(server.last.method, 'GET');
    expect(server.last.url.path, '/rest/v1/profiles');
    expect(server.last.url.queryParameters['id'], 'eq.$fakeAccountId');
    expect(
      server.last.url.queryParameters['select'],
      ProfileService.columns.replaceAll(' ', ''),
    );
  });

  test('reads nothing when RLS shows no line', () async {
    server.respond = (_) async => json200(<Object>[]);

    expect(await service.readOwn(fakeAccountId), isNull);
  });

  test('writes only the name and the mobile of her own line', () async {
    server.respond = (_) async =>
        json200({'full_name': 'Ana Souza', 'phone_e164': '+5543999998888'});

    final row = await service.updateOwn(
      fakeAccountId,
      fullName: 'Ana Souza',
      phoneE164: '+5543999998888',
    );

    expect(row['full_name'], 'Ana Souza');
    expect(server.last.method, 'PATCH');
    expect(server.last.url.queryParameters['id'], 'eq.$fakeAccountId');
    expect(server.lastBody, {
      'full_name': 'Ana Souza',
      'phone_e164': '+5543999998888',
    });
  });

  test('calls each account function by its name', () async {
    server.respond = (_) async => json200({'ok': true});

    for (final (call, name) in <(Future<Object?> Function(), String)>[
      (service.acceptLegalTerms, 'accept_legal_terms'),
      (service.accountDeletionSummary, 'get_account_deletion_summary'),
      (service.deleteMyAccount, 'delete_my_account'),
      (service.requestDataCopy, 'request_data_copy'),
      (service.signOutEverywhere, 'sign_out_everywhere'),
    ]) {
      expect(await call(), {'ok': true}, reason: name);
      expect(server.last.method, 'POST');
      expect(server.last.url.path, '/rest/v1/rpc/$name');
    }
  });

  test('a refused rule reaches the caller as the PostgREST error', () async {
    server.respond = (_) async => postgrestError('P0001', 'account_deleted');

    await expectLater(
      service.requestDataCopy(),
      throwsA(
        isA<PostgrestException>()
            .having((e) => e.code, 'code', 'P0001')
            .having((e) => e.message, 'message', 'account_deleted'),
      ),
    );
  });
}

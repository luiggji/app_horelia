// The contract between the database and this package for spec 010 (T063):
// each answer in supabase/tests/fixtures/rpc that the database generates for
// a function the package calls (generate.sh) goes through the real service
// and repository, as PostgREST would hand it over.
//
// Of the fixtures of spec 010, this package calls only sign_out_everywhere
// ("Sair de todos os lugares", FR-029). The others are read by Horélia
// Negócios (apps/negocios/test/contract/rpc_fixtures_010_test.dart), by the
// client app (apps/cliente/test/contract) and by the admin tool; the second
// step answers come from the Auth and the function second-step, covered by
// the MFA mapper tests.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/repositories/supabase_auth_repository.dart';
import 'package:horelia_auth/src/data/services/device_entry_store.dart';
import 'package:horelia_auth/src/data/services/profile_service.dart';
import 'package:horelia_auth/src/data/services/supabase_auth_service.dart';
import 'package:horelia_auth/src/domain/entities/auth_session.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/fake_supabase.dart';

class _MockAuthService extends Mock implements SupabaseAuthService;

const String _fixtures = '../../supabase/tests/fixtures/rpc';

/// The raw body of the fixture [name], as PostgREST sends it.
String _body(String name) {
  final file = File('$_fixtures/$name.json');
  expect(file.existsSync(), isTrue, reason: 'missing fixture $name.json');
  return file.readAsStringSync();
}

void main() {
  late FakeSupabase server;
  late _MockAuthService auth;
  late StreamController<AuthState> changes;
  late SupabaseAuthRepository repository;
  Session? current;

  setUp(() async {
    server = FakeSupabase();
    auth = _MockAuthService();
    changes = StreamController<AuthState>.broadcast();
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      <String, String>{},
    );
    SharedPreferences.setMockInitialValues({
      DeviceEntryStore.installedKey: true,
    });
    current = Session.fromJson(sessionJson());
    when(() => auth.authStateChanges).thenAnswer((_) => changes.stream);
    when(() => auth.currentSession).thenAnswer((_) => current);
    when(() => auth.currentUser).thenAnswer((_) => current?.user);
    when(auth.signOutEverywhere).thenAnswer((_) async => current = null);
    repository = SupabaseAuthRepository(
      auth: auth,
      profiles: ProfileService(server.client),
      device: DeviceEntryStore(
        preferences: await SharedPreferences.getInstance(),
        secure: SecureValueStore(const FlutterSecureStorage()),
      ),
    );
  });

  tearDown(() async {
    await repository.dispose();
    await changes.close();
  });

  test('sign_out_everywhere: its answer ends every session', () async {
    final body = _body('sign_out_everywhere');
    // The function returns nothing: PostgREST sends an empty value.
    expect(jsonDecode(body), anyOf(isNull, ''));
    server.respond = (_) async =>
        http.Response(body, 200, headers: {'content-type': 'application/json'});

    expect(
      await repository.signOut(everywhere: true),
      const Success<void>(null),
    );
    expect(server.last.url.path, '/rest/v1/rpc/sign_out_everywhere');
    verify(auth.signOutEverywhere).called(1);
    expect(await repository.currentSession(), const Success(AuthSession.none));
  });

  test('sign_out_everywhere refused for a deleted account ends the session '
      '(the refusal shape of the fixtures)', () async {
    // The shape of every refusal fixture: {code, message, detail}.
    final refusal = jsonDecode(
      _body('get_salon_agenda.refusal.session_ended'),
    ) as Map<String, dynamic>;
    expect(refusal.keys, containsAll(<String>['code', 'message']));
    server.respond = (_) async => postgrestError('P0001', 'account_deleted');
    when(auth.signOutHere).thenAnswer((_) async => current = null);

    expect(
      await repository.signOut(everywhere: true),
      const Success<void>(null),
    );
    verifyNever(auth.signOutEverywhere);
  });
}

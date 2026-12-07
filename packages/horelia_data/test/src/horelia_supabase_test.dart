import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('starts Supabase with the config and an empty session', () async {
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      {},
    );

    final client = await HoreliaSupabase.initialize(
      SupabaseConfig(
        url: 'http://127.0.0.1:54321',
        publishableKey: 'sb_publishable_test',
      ),
      build: 42,
      storage: const FlutterSecureStorage(),
    );

    expect(client, same(Supabase.instance.client));
    expect(client.headers[HoreliaSupabase.buildHeader], '42');
    expect(client.rest.headers[HoreliaSupabase.buildHeader], '42');
    expect(client.functions.headers[HoreliaSupabase.buildHeader], '42');
    expect(client.auth.currentSession, isNull);
    expect(Supabase.instance.client.rest.url, 'http://127.0.0.1:54321/rest/v1');
  });

  test('uses PKCE, secure storage and never a session from a link', () {
    final options = HoreliaSupabase.authOptions(
      storage: const FlutterSecureStorage(),
    );

    expect(options.detectSessionInUri, isFalse);
    expect(options.authFlowType, AuthFlowType.pkce);
    expect(options.localStorage, isA<SecureSessionStorage>());
    expect(options.pkceAsyncStorage, isA<SecurePkceStorage>());
  });

  test('another session storage replaces the secure one', () {
    final tab = BrowserSessionStorage(MemoryTabStore());

    final options = HoreliaSupabase.authOptions(
      sessionStorage: tab,
      storage: const FlutterSecureStorage(),
    );

    expect(options.localStorage, same(tab));
    expect(options.pkceAsyncStorage, isA<SecurePkceStorage>());
  });

  group('the build header', () {
    test('only when the app passes the number', () {
      expect(HoreliaSupabase.headers(), isNull);
      expect(HoreliaSupabase.headers(build: 7), {'x-horelia-build': '7'});
    });

    test('goes with every call of the database and the functions', () async {
      final requests = <http.Request>[];
      final client = SupabaseClient(
        'http://127.0.0.1:54321',
        'sb_publishable_test',
        headers: HoreliaSupabase.headers(build: 7),
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            '{}',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
        authOptions: const AuthClientOptions(
          autoRefreshToken: false,
          authFlowType: AuthFlowType.implicit,
        ),
      );

      await client.rpc<Object?>('get_my_access');
      await client.functions.invoke('second-step');
      await client.auth.signInWithOtp(email: 'ana@example.test');

      expect(requests, hasLength(3));
      for (final request in requests) {
        expect(
          request.headers[HoreliaSupabase.buildHeader],
          '7',
          reason: request.url.path,
        );
      }
    });
  });
}

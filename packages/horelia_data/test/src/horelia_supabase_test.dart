import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';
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
      storage: const FlutterSecureStorage(),
      detectSessionInUri: false,
    );

    expect(client, same(Supabase.instance.client));
    expect(client.auth.currentSession, isNull);
    expect(Supabase.instance.client.rest.url, 'http://127.0.0.1:54321/rest/v1');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/data/services/supabase_private_media_access.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/private_media_access.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The photos of the reviews open with the publishable key and the session,
/// never with a signed address (spec 007, contracts/app.md).
void main() {
  const storage = 'https://project.supabase.co/storage/v1';
  const photo = '$storage/object/authenticated/review-media/a.sm.jpg';
  String? token;

  SupabasePrivateMediaAccess access({String key = 'sb_publishable_x'}) =>
      SupabasePrivateMediaAccess(
        storageUrl: storage,
        publishableKey: key,
        accessToken: () => token,
      );

  setUp(() => token = null);

  test('a guest opens a photo with the key alone', () {
    expect(access().headersFor(photo), {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer sb_publishable_x',
    });
  });

  test('with an account, her session goes along', () {
    token = 'session-token';

    expect(access().headersFor(photo), {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer session-token',
    });
  });

  test('another address gets nothing', () {
    expect(
      access().headersFor('$storage/object/public/catalog-media/a.jpg'),
      isEmpty,
    );
    expect(access().headersFor('assets/demo/a.jpg'), isEmpty);
    expect(access().headersFor('https://elsewhere.test/a.jpg'), isEmpty);
  });

  test('without a key there is nothing to send', () {
    expect(access(key: '').headersFor(photo), isEmpty);
  });

  test('from the client of the app: its storage, and a guest has no '
      'session', () {
    final client = SupabaseClient(
      'https://project.supabase.co',
      'sb_publishable_x',
    );
    addTearDown(client.dispose);
    final fromClient = SupabasePrivateMediaAccess.client(
      client,
      publishableKey: 'sb_publishable_x',
    );

    expect(fromClient.headersFor(photo), {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer sb_publishable_x',
    });
  });

  test('none adds nothing', () {
    expect(PrivateMediaAccess.none.headersFor(photo), isEmpty);
  });
}

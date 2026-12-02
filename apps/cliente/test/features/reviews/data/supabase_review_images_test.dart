import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/reviews/data/services/supabase_review_images.dart';
import 'package:horelia_cliente/features/reviews/ui/review_images.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The photos of the reviews open with the publishable key and the session,
/// never with a signed address (spec 007, contracts/app.md).
void main() {
  const storage = 'https://project.supabase.co/storage/v1';
  const photo = '$storage/object/authenticated/review-media/a.sm.jpg';
  String? token;

  SupabaseReviewImages images({String key = 'sb_publishable_x'}) =>
      SupabaseReviewImages(
        storageUrl: storage,
        publishableKey: key,
        accessToken: () => token,
      );

  setUp(() => token = null);

  test('a guest opens a photo with the key alone', () {
    expect(images().headersFor(photo), {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer sb_publishable_x',
    });
  });

  test('with an account, her session goes along', () {
    token = 'session-token';

    expect(images().headersFor(photo), {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer session-token',
    });
  });

  test('another address gets nothing', () {
    expect(
      images().headersFor('$storage/object/public/catalog-media/a.jpg'),
      isEmpty,
    );
    expect(
      images().headersFor('$storage/object/authenticated/other/a.jpg'),
      isEmpty,
    );
    expect(images().headersFor('assets/demo/a.jpg'), isEmpty);
    expect(images().headersFor('https://elsewhere.test/a.jpg'), isEmpty);
  });

  test('without a key there is nothing to send', () {
    expect(images(key: '').headersFor(photo), isEmpty);
  });

  test('from the client of the app: its storage, and a guest has no '
      'session', () {
    final client = SupabaseClient(
      'https://project.supabase.co',
      'sb_publishable_x',
    );
    addTearDown(client.dispose);
    final fromClient = SupabaseReviewImages.supabase(
      client,
      publishableKey: 'sb_publishable_x',
    );

    expect(fromClient.headersFor(photo), {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer sb_publishable_x',
    });
  });

  test('a photo goes with the headers of the moment', () {
    token = 'one';
    final reviewImages = images();
    final first = reviewImages.of(photo) as NetworkImage;
    token = 'two';
    final second = reviewImages.of(photo) as NetworkImage;

    expect(first.headers, {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer one',
    });
    expect(second.headers?['Authorization'], 'Bearer two');
  });

  test('another address opens plain', () {
    final image = images().of('https://x.test/a.jpg') as NetworkImage;

    expect(image.headers, isNull);
  });

  test('a key with spaces around still opens the photos', () {
    expect(images(key: '  sb_publishable_x \n').headersFor(photo), {
      'apikey': 'sb_publishable_x',
      'Authorization': 'Bearer sb_publishable_x',
    });
  });

  test('the address of a file is a plain name at the root, encoded', () {
    expect(SupabaseReviewImages.objectUrl(storage, 'a.sm.jpg'), photo);
    expect(
      SupabaseReviewImages.objectUrl('$storage/', 'a b.jpg'),
      '$storage/object/authenticated/review-media/a%20b.jpg',
    );
    for (final path in [
      '',
      '.',
      '../a.jpg',
      '..',
      'https://evil.example/x.jpg',
      '..%2Fsecret.jpg',
      '/a.jpg',
      'folder/a.jpg',
      r'..\a.jpg',
    ]) {
      expect(SupabaseReviewImages.objectUrl(storage, path), isEmpty);
    }
  });

  test('an encoded or look-alike way out stays a literal name on the same '
      'host', () {
    const prefix = '$storage/object/authenticated/review-media/';
    for (final (path, encoded) in [
      ('%2e%2e', '%252e%252e'),
      ('a%2Fb.jpg', 'a%252Fb.jpg'),
      // DIVISION SLASH and ONE DOT LEADER, which look like "/" and ".".
      ('\u2215etc.jpg', '%E2%88%95etc.jpg'),
      ('\u2024\u2024', '%E2%80%A4%E2%80%A4'),
    ]) {
      final url = SupabaseReviewImages.objectUrl(storage, path);
      expect(url, '$prefix$encoded', reason: path);
      expect(Uri.parse(url).host, 'project.supabase.co', reason: path);
      expect(Uri.parse(url).pathSegments, [
        ...Uri.parse(prefix).pathSegments.where((s) => s.isNotEmpty),
        path,
      ], reason: path);
    }
  });

  test('plain adds nothing: a demonstration photo is an asset', () {
    expect(ReviewImages.plain.of('assets/demo/foto.jpg'), isA<AssetImage>());
    expect((ReviewImages.plain.of(photo) as NetworkImage).headers, isNull);
    expect(ReviewImages.plain.of(''), HNeutralImage.surface);
  });
}

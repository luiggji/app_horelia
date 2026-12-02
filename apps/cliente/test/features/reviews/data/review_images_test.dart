import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/reviews/data/services/review_images.dart';

void main() {
  test('a demonstration photo is an asset', () {
    expect(ReviewImages.plain.of('assets/demo/foto.jpg'), isA<AssetImage>());
  });

  test('an address of the storage goes with the headers of the moment', () {
    var token = 'one';
    final images = ReviewImages(
      () => {'apikey': 'key', 'Authorization': 'Bearer $token'},
    );
    final first = images.of('https://x.test/a.jpg') as NetworkImage;
    token = 'two';
    final second = images.of('https://x.test/a.jpg') as NetworkImage;
    expect(first.headers, {'apikey': 'key', 'Authorization': 'Bearer one'});
    expect(second.headers?['Authorization'], 'Bearer two');
  });

  test('without headers, a plain address', () {
    final image = ReviewImages.plain.of('https://x.test/a.jpg') as NetworkImage;
    expect(image.headers, isNull);
  });
}

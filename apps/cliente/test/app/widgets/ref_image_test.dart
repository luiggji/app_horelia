import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_ui/horelia_ui.dart';

void main() {
  test('a missing photo is the neutral surface of the design system', () {
    expect(imageFromRef(''), HNeutralImage.surface);
  });

  test('an address is read from the web, a path from the assets', () {
    expect(imageFromRef('https://media.test/a.jpg'), isA<NetworkImage>());
    expect(imageFromRef('assets/demo/nicho-cabelo.jpg'), isA<AssetImage>());
  });
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

void main() {
  test('the neutral is the color of the dividers', () {
    expect(HNeutralImage.defaultColor, HoreliaColors.light.line);
    expect(HNeutralImage.surface.color, HNeutralImage.defaultColor);
    expect(
      const HNeutralImage(color: Color(0xFFFAD8E2)),
      isNot(HNeutralImage.surface),
    );
  });

  testWidgets('paints a plain surface in its color, at any size', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Image(
            image: HNeutralImage.surface,
            width: 120,
            height: 80,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final info = await _resolve(HNeutralImage.surface);
      expect(info.image.width, 1);
      final bytes = await info.image.toByteData();
      expect(bytes!.getUint32(0), 0xEBDDDCFF);
    });
    expect(tester.getSize(find.byType(Image)), const Size(120, 80));
    expect(tester.takeException(), isNull);
  });
}

Future<ImageInfo> _resolve(ImageProvider provider) {
  final stream = provider.resolve(ImageConfiguration.empty);
  final completer = Completer<ImageInfo>();
  stream.addListener(
    ImageStreamListener((info, _) => completer.complete(info)),
  );
  return completer.future;
}

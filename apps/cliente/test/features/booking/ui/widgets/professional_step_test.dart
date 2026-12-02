import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/professional_step.dart';

void main() {
  // "Com quem?" draws this pixel for a professional with no photo yet. A PNG
  // the phone cannot decode reports "Could not decompress image" on every
  // visit (the end-to-end E20 to E25 failed on it).
  testWidgets('the empty photo of a professional decodes', (tester) async {
    final image = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(ProfessionalStep.noPhotoPng);
      final frame = await codec.getNextFrame();
      codec.dispose();
      return frame.image;
    });

    expect(image!.width, 1);
    expect(image.height, 1);
    image.dispose();
  });
}

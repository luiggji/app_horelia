import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  unawaited(
    goldenTest(
      'result badge',
      fileName: 'result_badge',
      builder: () => GoldenTestGroup(
        children: scenarios(1, [
          (
            'Horário marcado',
            stage(
              const Center(
                child: HResultBadge(icon: HoreliaIcons.selected, filled: true),
              ),
              width: 160,
            ),
          ),
          (
            'Horário reservado',
            stage(
              const Center(child: HResultBadge(icon: HoreliaIcons.noSlots)),
              width: 160,
            ),
          ),
        ]),
      ),
    ),
  );

  testWidgets('is left out of what screen readers say', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HoreliaTheme.light(),
        home: const Center(child: HResultBadge(icon: HoreliaIcons.selected)),
      ),
    );

    final handle = tester.ensureSemantics();
    expect(tester.getSemantics(find.byType(HResultBadge)).label, isEmpty);
    handle.dispose();
    expect(tester.getSize(find.byType(HResultBadge)), HResultBadge.size);
  });
}

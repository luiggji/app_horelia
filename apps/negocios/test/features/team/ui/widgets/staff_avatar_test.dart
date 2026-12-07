import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_avatar.dart';

import '../../../../helpers/test_app.dart';

void main() {
  testWidgets('her initials without a photo', (tester) async {
    await tester.pumpApp(const StaffAvatar(name: 'Ana Paula'));
    expect(find.text('AP'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('her photo; her initials when it does not load', (tester) async {
    await tester.pumpApp(
      const StaffAvatar(name: 'Ana Paula', url: 'https://media/a.sm.jpg'),
    );
    expect(find.byType(Image), findsOneWidget);
    // The tests answer every address with an error: the initials stay.
    await tester.pumpAndSettle();
    expect(find.text('AP'), findsOneWidget);
  });
}

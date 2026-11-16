import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Text scale of the "fonte ampliada" goldens.
const double largeText = 2;

/// The gray stage of the DS sheets (`.ds-st`): off-white, corner 16 and 16 of
/// padding, so components are seen on the screen background.
Widget stage(Widget child, {double width = 280}) => Builder(
  builder: (context) => Container(
    width: width,
    padding: const EdgeInsets.all(HoreliaSpacing.s16),
    decoration: BoxDecoration(
      color: HoreliaColors.of(context).offWhite,
      borderRadius: HoreliaRadii.cardRadius,
    ),
    child: child,
  ),
);

/// Builds the scenarios at a text scale: 1 for the normal goldens, [largeText]
/// for the "fonte ampliada" ones.
List<GoldenTestScenario> scenarios(
  double textScale,
  List<(String, Widget)> items,
) => [
  for (final (name, child) in items)
    if (textScale == 1)
      GoldenTestScenario(name: name, child: child)
    else
      GoldenTestScenario.withTextScaleFactor(
        name: name,
        textScaler: TextScaler.linear(textScale),
        child: child,
      ),
];

/// Loads the images on screen and pumps a single frame.
///
/// For goldens with endless animations (loaders, rings), where waiting for
/// the animations to settle would never end.
Future<void> precacheAndPumpOnce(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final image = (element.widget as Image).image;
      await precacheImage(image, element);
    }
  });
  await tester.pump();
}

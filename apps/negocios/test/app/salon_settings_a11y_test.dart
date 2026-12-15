import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/skip_to_content.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/test_app.dart';

/// Spec 009, T084 (FR-053): the screens of the group "Salão" (NGW-06 to
/// NGW-17) with the keyboard alone, the screen reader, the zoom of 200%,
/// the touch of 48 and the contrast AA, over the demonstration.

const _salon = '/e/${DemoIds.belaFlor}';

/// A 1280 × 800 window at a zoom of 200%.
const Size _zoom200 = Size(640, 900);

/// Each screen of the spec by its address.
const Map<String, String> _screens = {
  'NGW-06 the parts of the salon': '$_salon/salon',
  'NGW-07 services': '$_salon/services',
  'NGW-08 a service': '$_salon/services/${DemoIds.escova}',
  'NGW-08 a new service': '$_salon/services/new',
  'NGW-09 team': '$_salon/team',
  'NGW-10 a professional': '$_salon/team/${DemoIds.anaPaula}',
  'NGW-11 hours': '$_salon/hours',
  'NGW-12 time off': '$_salon/time-off',
  'NGW-13 rules': '$_salon/rules',
  'NGW-14 identity': '$_salon/identity',
  'NGW-15 photos': '$_salon/photos',
  'NGW-17 to decide': '$_salon/to-decide',
};

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  Size size = wideScreen,
  double textScale = 1,
}) async {
  await setUpApp(salonSettings: true);
  await getIt<SessionListenable>().start();
  useScreen(tester, size);
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

BuildContext? get _focused => FocusManager.instance.primaryFocus?.context;

bool _focusInside(Finder finder) {
  final focused = _focused;
  if (focused == null) return false;
  return find
      .ancestor(of: find.byWidget(focused.widget), matching: finder)
      .evaluate()
      .isNotEmpty;
}

void main() {
  // The contrast is checked on the tokens: the guideline that samples the
  // pixels of a test reads thin glyphs as background (1.1:1 for the muted
  // text that is 6:1).
  group('contrast AA of the pairs these screens use', () {
    const c = HoreliaColors.light;
    final pairs = <String, (Color, Color)>{
      for (final (name, text) in [
        ('ink', c.ink),
        ('plum', c.plum),
        ('muted', c.muted),
        ('raspberry', c.raspberry),
        ('error', c.error),
      ]) ...{
        '$name on off-white': (text, c.offWhite),
        '$name on surface': (text, c.surface),
      },
      'plum on baby pink (selected chip, brand tag)': (c.plum, c.babyPink),
      'ink on baby pink (alert)': (c.ink, c.babyPink),
      'warning tag (the marks of NGW-17)': (c.warning, c.warningBg),
      'success tag': (c.success, c.successBg),
      'error alert': (c.error, c.errorBg),
      'primary button (white on raspberry)': (c.white, c.raspberry),
      'danger button (white on error)': (c.white, c.error),
    };
    for (final MapEntry(key: name, value: (text, background))
        in pairs.entries) {
      test(name, () {
        expect(
          HoreliaColors.contrastRatio(text, background),
          greaterThanOrEqualTo(4.5),
        );
      });
    }
  });

  for (final MapEntry(key: name, value: location) in _screens.entries) {
    group(name, () {
      testWidgets('touch of 48 and every target named', (tester) async {
        await _open(tester, location);
        final semantics = tester.ensureSemantics();
        try {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        } finally {
          semantics.dispose();
        }
      });

      testWidgets('on a phone, touch of 48 and every target named', (
        tester,
      ) async {
        await _open(tester, location, size: phoneScreen);
        final semantics = tester.ensureSemantics();
        try {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        } finally {
          semantics.dispose();
        }
      });

      testWidgets('zoom of 200% (640 px) with the font at 2.0 fits', (
        tester,
      ) async {
        await _open(tester, location, size: _zoom200, textScale: 2);
        expect(tester.takeException(), isNull);
      });

      testWidgets('"Pular para o conteúdo" is the first stop', (tester) async {
        await _open(tester, location);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.settle();
        expect(_focusInside(find.byType(SkipToContent)), isTrue);
      });
    });
  }
}

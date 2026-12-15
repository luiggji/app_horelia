import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/skip_to_content.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge.dart';

import '../helpers/test_app.dart';

/// Spec 010, T114 (SC-011): the screens NGW-30 to NGW-39 with the keyboard
/// alone, the screen reader, the zoom of 200%, the touch of 48, over the
/// demonstration. The contrast of the pairs is in
/// salon_settings_a11y_test.dart (the same tokens).

/// A 1280 × 800 window at a zoom of 200%.
const Size _zoom200 = Size(640, 900);

const String _from = '/establishments';

/// The screens on their own, without the top bar and its menus: no
/// "Pular para o conteúdo", nothing repeats before the content.
const Set<String> _alone = {
  '/invite/${DemoIds.lirioInvitation}',
  '/join',
  '/second-step',
  '/second-step/enroll',
  '/e/${DemoIds.lirio}/terms',
  '/update',
};

/// Each screen by its address, and the path it must stay on.
const Map<String, (String, String)> _screens = {
  'NGW-30 the invitation by e-mail': (
    '/invite/${DemoIds.lirioInvitation}',
    '/invite/${DemoIds.lirioInvitation}',
  ),
  'NGW-30 the invitation by link': (
    '/join?token=${DemoIds.linkToken}',
    '/join',
  ),
  'NGW-31 the code of the second step': (
    '/second-step?from=$_from',
    '/second-step',
  ),
  'NGW-31 creating the second step': (
    '/second-step/enroll?from=$_from',
    '/second-step/enroll',
  ),
  'NGW-32 the terms': (
    '/e/${DemoIds.lirio}/terms',
    '/e/${DemoIds.lirio}/terms',
  ),
  'NGW-33 the first steps': (
    '/e/${DemoIds.lirio}/start',
    '/e/${DemoIds.lirio}/start',
  ),
  'NGW-34 the registration': (
    '/e/${DemoIds.belaFlor}/registration',
    '/e/${DemoIds.belaFlor}/registration',
  ),
  'NGW-35 the team access': (
    '/e/${DemoIds.belaFlor}/access',
    '/e/${DemoIds.belaFlor}/access',
  ),
  'NGW-36 the summary': (
    '/e/${DemoIds.belaFlor}/summary',
    '/e/${DemoIds.belaFlor}/summary',
  ),
  'NGW-37 the notices': (
    '/e/${DemoIds.belaFlor}/notifications',
    '/e/${DemoIds.belaFlor}/notifications',
  ),
  'NGW-38 the new version': ('/update?from=$_from', '/update'),
  'NGW-39 account and security': ('/account/security', '/account/security'),
};

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  Size size = wideScreen,
  double textScale = 1,
}) async {
  await setUpApp();
  await getIt.unregister<NegociosConfig>();
  getIt
    ..registerSingleton<NegociosConfig>(
      const NegociosConfig(webPushVapidPublicKey: 'BKeyForTests'),
    )
    ..registerSingleton<WebPushBridge>(FakeWebPushBridge());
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

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(minutes: 6));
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
  for (final MapEntry(key: name, value: (location, path)) in _screens.entries) {
    group(name, () {
      for (final (layout, size) in [
        ('wide', wideScreen),
        ('phone', phoneScreen),
      ]) {
        testWidgets('$layout: touch of 48 and every target named', (
          tester,
        ) async {
          final router = await _open(tester, location, size: size);
          expect(router.state.uri.path, path);
          final semantics = tester.ensureSemantics();
          try {
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          } finally {
            semantics.dispose();
          }
          await _end(tester);
        });
      }

      testWidgets('zoom of 200% (640 px) with the font at 2.0 fits', (
        tester,
      ) async {
        await _open(tester, location, size: _zoom200, textScale: 2);
        expect(tester.takeException(), isNull);
        await _end(tester);
      });

      if (_alone.contains(path)) {
        testWidgets('the first Tab reaches a control of the screen', (
          tester,
        ) async {
          await _open(tester, location);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.settle();
          expect(_focused, isNotNull);
          await _end(tester);
        });
      } else {
        testWidgets('"Pular para o conteúdo" is the first stop', (
          tester,
        ) async {
          await _open(tester, location);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.settle();
          expect(_focusInside(find.byType(SkipToContent)), isTrue);
          await _end(tester);
        });
      }
    });
  }
}

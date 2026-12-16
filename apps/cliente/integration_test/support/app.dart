import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/bootstrap.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The texts of the app, so the tests find what the client reads.
final AppLocalizations l10n = lookupAppLocalizations(const Locale('pt'));

/// Waits for the network of the local stack and the 2 s of the splash, but
/// does not wait forever for the endless animations (the loading flower).
const PatrolTesterConfig e2eConfig = PatrolTesterConfig(
  existsTimeout: Duration(seconds: 30),
  visibleTimeout: Duration(seconds: 30),
  settleTimeout: Duration(seconds: 5),
  printLogs: true,
);

/// Starts the app as the `dev` flavor starts it, with the defines of
/// `config/e2e.json` (the local stack).
Future<void> startApp(PatrolIntegrationTester $) async {
  await bootstrap(AppFlavor.dev);
  await $.pump();
}

/// Closes and opens the app again. A Patrol test runs inside the app, so
/// the process stays; what a reopening reads is the same: the widget tree,
/// the dependencies and the Supabase client start over, and only what the
/// app keeps on the phone (secure storage and the device marks) survives.
Future<void> restartApp(PatrolIntegrationTester $) async {
  await $.tester.pumpWidget(const SizedBox.shrink());
  await Supabase.instance.dispose();
  await getIt.reset();
  await startApp($);
}

/// Clears what the app keeps on the phone (the preferences and the secure
/// storage, the session in it) and opens it again: the first opening of a
/// phone where it was just installed, as after "Apagar dados" in the
/// settings of Android, or on another phone.
Future<void> wipeAppData(PatrolIntegrationTester $) async {
  await $.tester.pumpWidget(const SizedBox.shrink());
  await Supabase.instance.dispose();
  await getIt.reset();
  await (await SharedPreferences.getInstance()).clear();
  await horeliaSecureStorage().deleteAll();
  await startApp($);
}

/// Opens [location] as a link would, over the screen on top (so back goes
/// to it).
Future<void> openLink(PatrolIntegrationTester $, String location) async {
  final context = $.tester.element(find.byType(Navigator).first);
  // The future ends when the screen closes; the test goes on meanwhile.
  unawaited(GoRouter.of(context).push<void>(location));
  await $.pump(const Duration(milliseconds: 500));
}

/// Goes to [location] as typing it would, in place of the screens on top
/// (a tab of the bottom bar, with nothing to go back to).
Future<void> goToLink(PatrolIntegrationTester $, String location) async {
  final context = $.tester.element(find.byType(Navigator).first);
  GoRouter.of(context).go(location);
  await $.pump(const Duration(milliseconds: 500));
}

/// Taps the tab with [label] on the bottom bar.
Future<void> openTab(PatrolIntegrationTester $, String label) async {
  await $(
    find.descendant(of: find.byType(HBottomNavBar), matching: find.text(label)),
  ).tap();
}

/// A part of an alert ([HAlert]): its lead, message and closing are one
/// [Text.rich], so the lead alone is found inside the whole text.
Finder alertPart(String text) => find.textContaining(text);

/// Whether [finder] shows anything right now, without waiting.
bool isShown(Finder finder) => finder.evaluate().isNotEmpty;

/// Waits up to [timeout] for [finder], pumping frames, and returns how long
/// it took. Fails the test when it does not show up.
Future<Duration> waitFor(
  PatrolIntegrationTester $,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < timeout) {
    await $.pump(const Duration(milliseconds: 200));
    if (isShown(finder)) return watch.elapsed;
  }
  throw TestFailure(
    'Not shown within $timeout: $finder; on screen: ${screenTexts()}',
  );
}

/// Waits up to [timeout] until [finder] shows nothing, pumping frames.
Future<void> waitForGone(
  PatrolIntegrationTester $,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (isShown(finder)) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('Still shown after $timeout: $finder');
    }
    await $.pump(const Duration(milliseconds: 200));
  }
}

/// Every text on screen now, in order, for the failure messages.
List<String> screenTexts() => [
  for (final element in find.byType(Text).evaluate())
    switch (element.widget) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => '',
    },
];

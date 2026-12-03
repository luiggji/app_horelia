import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's texts, for tests that need them outside a widget.
final AppLocalizations l10n = lookupAppLocalizations(const Locale('pt'));

/// Friday, 27 November 2026, 14:20 in São Paulo: the "now" of the boards.
final DateTime boardNow = DateTime.utc(2026, 11, 27, 17, 20);

class MockAuthRepository extends Mock implements AuthRepository;

/// An account signed in, with nothing else stubbed.
MockAuthRepository signedInAuth() {
  final auth = MockAuthRepository();
  when(auth.watchSession).thenAnswer((_) => const Stream.empty());
  when(auth.sessionEnded).thenAnswer((_) => const Stream.empty());
  when(auth.currentSession)
      .thenAnswer((_) async => const Success(AuthSession.signedIn));
  when(auth.signOut).thenAnswer((_) async => const Success(null));
  return auth;
}

/// Registers the app as it runs, with the demonstration of the salons and
/// the agenda, a fixed clock and a fake account.
Future<MockAuthRepository> setUpApp({
  DateTime? now,
  MockAuthRepository? auth,
  Map<String, Object> preferences = const {},
  bool salonSettings = false,
}) async {
  await getIt.reset();
  SharedPreferences.setMockInitialValues(preferences);
  final prefs = await SharedPreferences.getInstance();
  final account = auth ?? signedInAuth();
  configureDependencies(
    flavor: AppFlavor.dev,
    registerAccount: (getIt) =>
        getIt.registerSingleton<AuthRepository>(account),
    preferences: prefs,
    clock: FixedClock(now ?? boardNow),
    config: NegociosConfig(salonSettings: salonSettings),
  );
  return account;
}

/// A screen of the given size, for the wide (1280 × 800) and the phone
/// (390 × 844) layouts.
void useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const Size wideScreen = Size(1280, 800);
const Size phoneScreen = Size(390, 844);

Widget _shell(Widget child) => BlocProvider<AccountViewModel>(
  create: (_) => getIt<AccountViewModel>(),
  child: child,
);

extension PumpApp on WidgetTester {
  /// Pumps [widget] with the theme and the texts, with reduced motion.
  Future<void> pumpApp(Widget widget, {double textScale = 1}) => pumpWidget(
    _shell(
      MaterialApp(
        theme: HoreliaTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: widget,
      ),
    ),
  );

  /// Pumps the app with [router].
  Future<void> pumpRouter(GoRouter router, {double textScale = 1}) =>
      pumpWidget(
        _shell(
          MaterialApp.router(
            theme: HoreliaTheme.light(),
            locale: const Locale('pt', 'BR'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            ),
          ),
        ),
      );

  /// Lets the demonstration answer and the screen settle, without waiting
  /// for endless animations.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }
}

/// Keeps [future] from being reported as discarded.
void ignore(Future<void> future) => unawaited(future);

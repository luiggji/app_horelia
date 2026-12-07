import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/app/widgets/panel_banners.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

class _MockSession extends Mock implements SessionRepository;

// Spec 010, T068 and T069: each banner alone, two together in their order,
// and no old screen without a connection (NGW-38, FR-041).
void main() {
  late MemoryBrowser browser;
  late _MockEstablishments establishments;
  late _MockSession session;

  setUp(() async {
    await setUpApp();
    browser = MemoryBrowser(published: 9);
    establishments = _MockEstablishments();
    session = _MockSession();
    when(() => session.sharedDevice).thenReturn(false);
    when(session.switchPerson).thenAnswer((_) async => const Success(null));
    getIt
      ..unregister<ConnectivityWatch>()
      ..registerSingleton<ConnectivityWatch>(ConnectivityWatch(browser))
      ..unregister<VersionWatch>()
      ..registerSingleton<VersionWatch>(
        VersionWatch(build: 3, browser: browser),
      )
      ..unregister<AccessGate>()
      ..registerSingleton<AccessGate>(AccessGate(establishments))
      ..unregister<SessionRepository>()
      ..registerSingleton<SessionRepository>(session);
  });

  Future<void> withAccess(SalonAccess access) async {
    when(() => establishments.getAccess('s1'))
        .thenAnswer((_) async => Success(access));
    await getIt<AccessGate>().refresh('s1');
  }

  Future<void> pump(WidgetTester tester, {TrialNotice? trial}) async {
    final router = GoRouter(
      initialLocation: '/e/s1/agenda',
      routes: [
        GoRoute(
          path: '/e/:id/agenda',
          builder: (_, _) => Scaffold(
            body: Column(
              children: [
                PanelBanners(establishmentId: 's1', trial: trial),
                const Expanded(
                  child: OfflineGate(child: Text('A agenda de hoje')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.pumpAndSettle();
  }

  bool shows(String text) =>
      find.textContaining(text, findRichText: true).evaluate().isNotEmpty;

  testWidgets('nothing to tell shows no banner', (tester) async {
    await pump(tester);
    expect(find.byType(PanelBanner), findsNothing);
    expect(find.text('A agenda de hoje'), findsOneWidget);
  });

  testWidgets('without internet: the banner, and the screen gives way', (
    tester,
  ) async {
    browser.setOnline(online: false);
    await pump(tester);
    expect(shows(l10n.bannerOfflineLead), isTrue);
    expect(find.text(l10n.offlineTitle), findsOneWidget);
    expect(find.text('A agenda de hoje'), findsNothing);
    // It comes back by itself.
    browser.setOnline(online: true);
    // The watch was made in setUp, outside the clock of the test.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('A agenda de hoje'), findsOneWidget);
    expect(find.byType(PanelBanner), findsNothing);
  });

  testWidgets('a new version asks, and "Atualizar" reloads on the same '
      'screen', (tester) async {
    await getIt<VersionWatch>().check();
    await pump(tester);
    expect(shows(l10n.bannerVersionLead), isTrue);
    await tester.tap(find.text(l10n.bannerVersionAction));
    await tester.pumpAndSettle();
    expect(browser.reloadedAt, '/e/s1/agenda');
    expect(shows(l10n.bannerUpdatingLead), isTrue);
  });

  testWidgets('suspended: the reason only for the owner', (tester) async {
    await withAccess(
      const SalonAccess(
        role: MembershipRole.owner,
        establishmentStatus: EstablishmentStatus.suspended,
        suspensionReason: 'documento em conferência',
      ),
    );
    await pump(tester);
    expect(shows(l10n.bannerSuspendedLead), isTrue);
    expect(shows('documento em conferência'), isTrue);
  });

  testWidgets('suspended for the team: no reason', (tester) async {
    await withAccess(
      const SalonAccess(
        role: MembershipRole.manager,
        establishmentStatus: EstablishmentStatus.suspended,
        suspensionReason: 'documento em conferência',
      ),
    );
    await pump(tester);
    expect(shows(l10n.bannerSuspendedLead), isTrue);
    expect(shows('documento em conferência'), isFalse);
  });

  testWidgets('closed: only to consult', (tester) async {
    await withAccess(
      const SalonAccess(
        role: MembershipRole.manager,
        establishmentStatus: EstablishmentStatus.closed,
      ),
    );
    await pump(tester);
    expect(shows(l10n.bannerClosedLead), isTrue);
  });

  testWidgets('the trial ending opens the summary; ended tells it', (
    tester,
  ) async {
    var opened = 0;
    await pump(
      tester,
      trial: TrialNotice(daysLeft: 5, endsOn: '31/12', onOpen: () => opened++),
    );
    expect(shows(l10n.bannerTrialEndingLead(5)), isTrue);
    await tester.tap(find.text(l10n.bannerTrialSummary));
    expect(opened, 1);
    await pump(tester, trial: const TrialNotice(daysLeft: 0, endsOn: '31/12'));
    expect(shows(l10n.bannerTrialEndedLead), isTrue);
  });

  testWidgets('the salon computer switches person', (tester) async {
    when(() => session.sharedDevice).thenReturn(true);
    await pump(tester);
    expect(shows(l10n.bannerSharedLead), isTrue);
    await tester.tap(find.text(l10n.bannerSwitchPerson));
    verify(session.switchPerson).called(1);
  });

  testWidgets('two at a time, in their order', (tester) async {
    browser.setOnline(online: false);
    when(() => session.sharedDevice).thenReturn(true);
    await withAccess(
      const SalonAccess(
        role: MembershipRole.owner,
        establishmentStatus: EstablishmentStatus.suspended,
      ),
    );
    await pump(tester, trial: const TrialNotice(daysLeft: 3, endsOn: '31/12'));
    expect(find.byType(PanelBanner), findsNWidgets(2));
    expect(shows(l10n.bannerOfflineLead), isTrue);
    expect(shows(l10n.bannerSuspendedLead), isTrue);
    expect(shows(l10n.bannerSharedLead), isFalse);
  });

  test('the order of the kinds', () {
    expect(
      PanelBanners.kindsFor(
        online: false,
        version: const VersionState(updating: true),
        status: EstablishmentStatus.suspended,
      ),
      [PanelBannerKind.offline, PanelBannerKind.updating],
    );
    expect(
      PanelBanners.kindsFor(
        online: true,
        version: const VersionState(),
        trial: const TrialNotice(daysLeft: 2, endsOn: '31/12'),
        sharedDevice: true,
      ),
      [PanelBannerKind.trialEnding, PanelBannerKind.sharedDevice],
    );
  });

  testWidgets('a large text keeps every banner readable', (tester) async {
    browser.setOnline(online: false);
    useScreen(tester, phoneScreen);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const Scaffold(body: PanelBanners(establishmentId: 's1')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router, textScale: 2);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

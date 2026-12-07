import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/ui/views/start_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockRepository extends Mock implements OnboardingRepository;

// Spec 010, T078: NGW-33 in draft, in review, returned, on the air, for
// the team, and opened by the gate as the first screen (FR-008 to FR-013).
void main() {
  setUpAll(() => registerFallbackValue(RecommendedItem.install));

  Future<GoRouter> open(
    WidgetTester tester,
    String location, {
    bool salonSettings = false,
    double textScale = 1,
    Size size = wideScreen,
  }) async {
    await getIt<SessionListenable>().start();
    useScreen(tester, size);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      gate: getIt<AccessGate>(),
      initialLocation: location,
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router, textScale: textScale);
    await tester.settle();
    return router;
  }

  Future<void> joinLirio() async {
    final salons = getIt<EstablishmentsService>() as DemoEstablishmentsService
      ..joinAsOwner()
      ..acceptTerms();
    expect(salons, isNotNull);
  }

  testWidgets('the gate opens the first steps; submitting needs it all', (
    tester,
  ) async {
    await setUpApp();
    await joinLirio();
    final router = await open(tester, '/e/${DemoIds.lirio}');
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/e/${DemoIds.lirio}/start',
    );
    expect(find.text(l10n.startProgress(3, 6)), findsOneWidget);
    expect(find.text(l10n.startSubmitBlocked(3)), findsOneWidget);
    // Without spec 009 on, the cover is filled by Horélia.
    expect(find.text(l10n.startHoreliaFills), findsOneWidget);
    expect(find.text(l10n.startItemAddressPoint), findsNothing);
    // A recommended item, skipped only for her.
    await tester.ensureVisible(find.text(l10n.startSkip).first);
    await tester.tap(find.text(l10n.startSkip).first);
    await tester.settle();
    expect(find.text(l10n.startSkipped), findsOneWidget);
    await tester.tap(find.text(l10n.startUnskip));
    await tester.settle();
    expect(find.text(l10n.startSkipped), findsNothing);
    // The registration item opens NGW-34.
    await tester.ensureVisible(find.text(l10n.startItemRegistration));
    await tester.tap(find.text(l10n.startItemAddress));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/e/${DemoIds.lirio}/registration',
    );
  });

  group('with the list answered by hand', () {
    late _MockRepository repository;

    setUp(() async {
      await setUpApp();
      repository = _MockRepository();
      getIt
        ..unregister<OnboardingRepository>()
        ..registerSingleton<OnboardingRepository>(repository);
    });

    OnboardingState draft({
      bool ready = false,
      String? reason,
      bool located = true,
    }) => OnboardingState(
      status: EstablishmentStatus.draft,
      returnReason: reason,
      required: [
        for (final key in [
          'name',
          'document',
          'whatsapp',
          'contact_email',
          'timezone',
          'address',
          'location',
          'service',
          'business_hours',
          'cover',
          'accent_color',
        ])
          Requirement(
            group: RequirementGroup.registration,
            key: key,
            done: key == 'location' ? located : ready || key != 'service',
          ),
      ],
      recommended: const [
        Recommendation(item: RecommendedItem.inviteTeam, done: true),
        Recommendation(item: RecommendedItem.agendaRules),
      ],
    );

    Future<void> show(WidgetTester tester, {double textScale = 1}) async {
      useScreen(tester, wideScreen);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const StartPage(establishmentId: 's1'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router, textScale: textScale);
      await tester.settle();
    }

    testWidgets('a refused submission says what the database still misses', (
      tester,
    ) async {
      when(() => repository.state('s1'))
          .thenAnswer((_) async => Success(draft(ready: true, reason: 'Capa')));
      when(() => repository.submit('s1')).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(
            code: 'establishment_incomplete',
            detail: 'business_hours',
          ),
        ),
      );
      await show(tester);
      expect(
        find.textContaining(
          l10n.startReturnedReason('Capa'),
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.startSubmitHint), findsOneWidget);
      await tester.ensureVisible(find.text(l10n.startSubmit));
      await tester.tap(find.text(l10n.startSubmit));
      await tester.settle();
      expect(
        find.text(l10n.startRefusedMissing(l10n.missingBusinessHours)),
        findsOneWidget,
      );
    });

    testWidgets('the point on the map is a notice, never holds "Enviar"', (
      tester,
    ) async {
      when(() => repository.state('s1'))
          .thenAnswer((_) async => Success(draft(ready: true, located: false)));
      when(() => repository.submit('s1'))
          .thenAnswer((_) async => const Success(null));
      await show(tester);
      expect(
        find.textContaining(l10n.startItemAddressPoint, findRichText: true),
        findsOneWidget,
      );
      expect(find.text(l10n.startProgress(6, 6)), findsOneWidget);
      expect(find.text(l10n.startSubmitHint), findsOneWidget);
      await tester.ensureVisible(find.text(l10n.startSubmit));
      await tester.tap(find.text(l10n.startSubmit));
      await tester.settle();
      verify(() => repository.submit('s1')).called(1);
    });

    testWidgets('a missing item without its screen: Horélia fills it', (
      tester,
    ) async {
      when(() => repository.state('s1'))
          .thenAnswer((_) async => Success(draft()));
      await show(tester);
      expect(find.text(l10n.startHoreliaFills), findsOneWidget);
      expect(find.text(l10n.startSubmitBlocked(1)), findsOneWidget);
    });

    testWidgets('in review: the 2 working days', (tester) async {
      when(() => repository.state('s1')).thenAnswer(
        (_) async => Success(
          OnboardingState(
            status: EstablishmentStatus.pendingReview,
            submittedAt: DateTime.utc(2026, 12, 3, 15),
          ),
        ),
      );
      await show(tester);
      expect(find.text(l10n.startReviewTitle), findsOneWidget);
      expect(
        find.textContaining(l10n.startReviewSince('3 de dezembro')),
        findsOneWidget,
      );
    });

    testWidgets('on the air: "Aparecer na busca" and the agenda', (
      tester,
    ) async {
      when(() => repository.state('s1')).thenAnswer(
        (_) async => const Success(
          OnboardingState(status: EstablishmentStatus.approved, listed: true),
        ),
      );
      await show(tester);
      expect(find.text(l10n.startLiveTitleNoName), findsOneWidget);
      expect(find.text(l10n.startListed), findsOneWidget);
    });

    testWidgets('the team sees that the owner is finishing', (tester) async {
      when(() => repository.state('s1')).thenAnswer(
        (_) async => const Success(
          OnboardingState(status: EstablishmentStatus.draft, full: false),
        ),
      );
      await show(tester);
      expect(find.text(l10n.startTeamTitle), findsOneWidget);
    });

    testWidgets('a failure, then the list, with a large text', (tester) async {
      var reads = 0;
      when(() => repository.state('s1')).thenAnswer(
        (_) async =>
            reads++ == 0 ? const Failure(ServerFailure()) : Success(draft()),
      );
      await show(tester, textScale: 2);
      expect(find.text(l10n.startLoadFailed), findsOneWidget);
      await tester.ensureVisible(find.text(l10n.bannerRetry));
      await tester.tap(find.text(l10n.bannerRetry));
      await tester.settle();
      expect(find.text(l10n.startSubmit), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  test('the word of each missing key', () {
    for (final key in [
      'name',
      'document',
      'address',
      'location',
      'whatsapp',
      'contact_email',
      'timezone',
      'service',
      'business_hours',
      'cover',
      'accent_color',
    ]) {
      expect(missingWord(l10n, key), isNot(key));
    }
    expect(missingWord(l10n, 'other'), 'other');
  });
}

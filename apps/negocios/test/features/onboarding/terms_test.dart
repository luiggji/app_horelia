import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/terms_repository.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/terms_state.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/terms_view_model.dart';
import 'package:horelia_negocios/features/onboarding/ui/views/terms_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

class _MockTerms extends Mock implements TermsRepository;

const SalonAccess _owner = SalonAccess(
  role: MembershipRole.owner,
  establishmentStatus: EstablishmentStatus.draft,
  terms: TermsNeed.accept,
  termsVersion: '2026-12-01',
  privacyVersion: '2026-11-20',
);

const SalonAccess _ownerNew = SalonAccess(
  role: MembershipRole.owner,
  establishmentStatus: EstablishmentStatus.approved,
  terms: TermsNeed.accept,
  termsVersion: '2026-12-15',
  privacyVersion: '2026-11-20',
  changeSummary: ['O teste grátis começa no dia em que a Horélia aprova.'],
);

const SalonAccess _team = SalonAccess(
  role: MembershipRole.professional,
  establishmentStatus: EstablishmentStatus.approved,
  terms: TermsNeed.accept,
);

const SalonAccess _done = SalonAccess(
  role: MembershipRole.owner,
  establishmentStatus: EstablishmentStatus.draft,
);

const MyEstablishments _salons = MyEstablishments(
  establishments: [
    MyEstablishment(
      id: 's1',
      name: 'Studio Bela Flor',
      status: EstablishmentStatus.draft,
      role: MembershipRole.owner,
    ),
  ],
);

// Spec 010, T073: NGW-32 for the owner and the team, a version that
// changes while she reads, and the gate that opens it.
void main() {
  late _MockEstablishments establishments;
  late _MockTerms terms;
  late AccessGate gate;
  late List<Result<SalonAccess>> answers;

  setUp(() {
    establishments = _MockEstablishments();
    terms = _MockTerms();
    answers = [];
    when(() => establishments.getAccess('s1'))
        .thenAnswer((_) async => answers.removeAt(0));
    when(establishments.list).thenAnswer((_) async => const Success(_salons));
    gate = AccessGate(establishments);
  });

  TermsViewModel build() =>
      TermsViewModel(gate, establishments, terms, establishmentId: 's1');

  group('TermsViewModel', () {
    blocTest<TermsViewModel, TermsState>(
      'the owner accepts the versions she read and goes on',
      setUp: () {
        answers = [const Success(_owner), const Success(_done)];
        when(
          () => terms.acceptEstablishmentTerms(
            establishmentId: 's1',
            termsVersion: '2026-12-01',
            privacyVersion: '2026-11-20',
          ),
        ).thenAnswer((_) async => const Success(null));
      },
      build: build,
      act: (vm) async {
        await vm.load();
        unawaited(vm.accept());
        await vm.accept();
      },
      expect: () => const [
        TermsState.loading(),
        TermsState.ready(access: _owner, salonName: 'Studio Bela Flor'),
        TermsState.accepting(access: _owner, salonName: 'Studio Bela Flor'),
        TermsState.done(),
      ],
    );

    blocTest<TermsViewModel, TermsState>(
      'a version changed meanwhile shows the new one',
      setUp: () {
        answers = [const Success(_owner), const Success(_ownerNew)];
        when(
          () => terms.acceptEstablishmentTerms(
            establishmentId: any(named: 'establishmentId'),
            termsVersion: any(named: 'termsVersion'),
            privacyVersion: any(named: 'privacyVersion'),
          ),
        ).thenAnswer(
          (_) async => const Failure(
            ConflictFailure(code: ConflictCodes.termsVersionOutdated),
          ),
        );
      },
      build: build,
      act: (vm) async {
        await vm.load();
        await vm.accept();
      },
      skip: 3,
      expect: () => const [
        TermsState.ready(
          access: _ownerNew,
          salonName: 'Studio Bela Flor',
          outdated: true,
        ),
      ],
    );

    blocTest<TermsViewModel, TermsState>(
      'the team accepts the terms of the account; a failure keeps the screen',
      setUp: () {
        answers = [const Success(_team)];
        when(terms.acceptAccountTerms)
            .thenAnswer((_) async => const Failure(ServerFailure()));
      },
      build: build,
      act: (vm) async {
        await vm.load();
        await vm.accept();
      },
      skip: 3,
      expect: () => const [
        TermsState.ready(
          access: _team,
          salonName: 'Studio Bela Flor',
          failure: ServerFailure(),
        ),
      ],
    );

    blocTest<TermsViewModel, TermsState>(
      'nothing to accept goes on; a read that fails says so',
      setUp: () =>
          answers = [const Success(_done), const Failure(NetworkFailure())],
      build: build,
      act: (vm) async {
        await vm.load();
        await vm.load();
        await vm.accept();
      },
      expect: () => const [
        TermsState.loading(),
        TermsState.done(),
        TermsState.loading(),
        TermsState.failure(NetworkFailure()),
      ],
    );
  });

  group('NGW-32', () {
    setUp(() async {
      await setUpApp();
      getIt
        ..unregister<NegociosConfig>()
        ..registerSingleton<NegociosConfig>(
          NegociosConfig(
            establishmentTermsUrl: Uri.parse('https://horelia.com.br/termos'),
            termsUrl: Uri.parse('https://horelia.com.br/conta'),
            privacyUrl: Uri.parse('https://horelia.com.br/privacidade'),
          ),
        )
        ..unregister<EstablishmentsRepository>()
        ..registerSingleton<EstablishmentsRepository>(establishments)
        ..unregister<TermsRepository>()
        ..registerSingleton<TermsRepository>(terms)
        ..unregister<AccessGate>()
        ..registerSingleton<AccessGate>(gate);
    });

    Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
      await tester.pumpApp(
        const TermsPage(establishmentId: 's1'),
        textScale: textScale,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the owner the first time: the two documents and the box', (
      tester,
    ) async {
      answers = [const Success(_owner)];
      await pump(tester);
      expect(find.text(l10n.termsTitleFirst), findsOneWidget);
      expect(find.text(l10n.termsEstablishmentDoc), findsOneWidget);
      expect(find.text(l10n.termsVersion('2026-12-01')), findsOneWidget);
      expect(find.text(l10n.termsPrivacyDoc), findsOneWidget);
      expect(find.text(l10n.termsRecord), findsOneWidget);
      // The button waits for the box.
      await tester.tap(find.text(l10n.termsAccept));
      await tester.pump();
      verifyNever(
        () => terms.acceptEstablishmentTerms(
          establishmentId: any(named: 'establishmentId'),
          termsVersion: any(named: 'termsVersion'),
          privacyVersion: any(named: 'privacyVersion'),
        ),
      );
    });

    testWidgets('accepting locks the screen', (tester) async {
      answers = [const Success(_owner)];
      final done = Completer<Result<void>>();
      when(
        () => terms.acceptEstablishmentTerms(
          establishmentId: any(named: 'establishmentId'),
          termsVersion: any(named: 'termsVersion'),
          privacyVersion: any(named: 'privacyVersion'),
        ),
      ).thenAnswer((_) => done.future);
      await pump(tester);
      await tester.tap(find.text(l10n.termsOwnerCheck('Studio Bela Flor')));
      await tester.pump();
      await tester.tap(find.text(l10n.termsAccept));
      await tester.pump();
      expect(find.text(l10n.termsAccepting), findsOneWidget);
      done.complete(const Failure(ServerFailure()));
      await tester.pumpAndSettle();
      expect(find.text(l10n.termsFailed), findsOneWidget);
    });

    testWidgets('a new version shows what changed', (tester) async {
      answers = [const Success(_ownerNew)];
      await pump(tester);
      expect(find.text(l10n.termsTitleNew), findsOneWidget);
      expect(find.text(l10n.termsChangedTitle), findsOneWidget);
      expect(
        find.text('• O teste grátis começa no dia em que a Horélia aprova.'),
        findsOneWidget,
      );
    });

    testWidgets('the team: the terms of the account', (tester) async {
      answers = [const Success(_team)];
      await pump(tester);
      expect(find.text(l10n.termsTeamTitle), findsOneWidget);
      expect(find.text(l10n.termsTeamTerms), findsOneWidget);
      expect(find.text(l10n.termsEstablishmentDoc), findsNothing);
      expect(find.text(l10n.termsContinue), findsOneWidget);
    });

    testWidgets('a failure to read, and a large text', (tester) async {
      answers = [const Failure(NetworkFailure()), const Success(_owner)];
      await pump(tester, textScale: 2);
      expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
      await tester.tap(find.text(l10n.bannerRetry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.termsTitleFirst), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the gate opens the terms and comes back after them', (
    tester,
  ) async {
    await setUpApp();
    (getIt<EstablishmentsService>() as DemoEstablishmentsService).joinAsOwner();
    await getIt<SessionListenable>().start();
    useScreen(tester, wideScreen);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      gate: getIt<AccessGate>(),
      initialLocation: '/e/${DemoIds.lirio}/agenda',
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/e/${DemoIds.lirio}/terms',
    );
    await tester.tap(find.text(l10n.termsOwnerCheck('Clínica Lírio')));
    await tester.pump();
    await tester.tap(find.text(l10n.termsAccept));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/e/${DemoIds.lirio}/agenda',
    );
  });
}

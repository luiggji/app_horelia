import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

// Spec 010, T071: the choice of the salon with the draft, the review, the
// suspension, the second step and the owner invitation (NGW-02).
void main() {
  late _MockEstablishments establishments;

  setUp(() async {
    await setUpApp();
    establishments = _MockEstablishments();
    getIt
      ..unregister<EstablishmentsRepository>()
      ..registerSingleton<EstablishmentsRepository>(establishments);
  });

  Future<GoRouter> pump(WidgetTester tester, MyEstablishments data) async {
    when(establishments.list).thenAnswer((_) async => Success(data));
    useScreen(tester, wideScreen);
    final router = GoRouter(
      initialLocation: '/establishments',
      routes: [
        GoRoute(
          path: '/establishments',
          builder: (_, _) => const EstablishmentsView(autoOpen: false),
        ),
        GoRoute(
          path: '/invite/:id',
          builder: (_, state) => Text('convite ${state.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/e/:id',
          builder: (_, state) => Text('salão ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('the situation of each salon and the second step', (
    tester,
  ) async {
    await pump(
      tester,
      const MyEstablishments(
        establishments: [
          MyEstablishment(
            id: 'a',
            name: 'Studio Bela Flor',
            status: EstablishmentStatus.draft,
            role: MembershipRole.owner,
            secondStepNeeded: true,
          ),
          MyEstablishment(
            id: 'b',
            name: 'Espaço Dália',
            status: EstablishmentStatus.pendingReview,
            role: MembershipRole.professional,
          ),
          MyEstablishment(
            id: 'c',
            name: 'Ateliê Íris',
            status: EstablishmentStatus.suspended,
            role: MembershipRole.manager,
          ),
        ],
      ),
    );
    expect(find.text(l10n.establishmentsTagDraft), findsOneWidget);
    expect(find.text(l10n.establishmentsTagSecondStep), findsOneWidget);
    expect(find.text(l10n.establishmentsTagReview), findsOneWidget);
    expect(find.text(l10n.establishmentsTagSuspended), findsOneWidget);
    await tester.tap(find.text('Studio Bela Flor'));
    await tester.pumpAndSettle();
    expect(find.text('salão a'), findsOneWidget);
  });

  testWidgets('the owner invitation of Horélia opens NGW-30', (tester) async {
    await pump(
      tester,
      MyEstablishments(
        establishments: const [
          MyEstablishment(
            id: 'a',
            name: 'Studio Bela Flor',
            status: EstablishmentStatus.approved,
            role: MembershipRole.owner,
          ),
        ],
        invitations: [
          PendingInvitation(
            id: 'i1',
            establishmentName: 'Clínica Lírio',
            role: MembershipRole.owner,
            expiresAt: DateTime.utc(2026, 12, 10, 12),
          ),
        ],
      ),
    );
    expect(
      find.text(l10n.establishmentsOwnerInvitation('10 de dezembro')),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.establishmentsOpenInvitation));
    await tester.pumpAndSettle();
    expect(find.text('convite i1'), findsOneWidget);
  });

  testWidgets('no salon: the beta, the contact and another e-mail', (
    tester,
  ) async {
    await pump(tester, const MyEstablishments());
    expect(find.text(l10n.establishmentsBetaMessage), findsOneWidget);
    await tester.tap(find.text(l10n.establishmentsOtherEmail));
    verify((getIt<AuthRepository>() as MockAuthRepository).signOut).called(1);
  });
}

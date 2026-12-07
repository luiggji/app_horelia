import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/registration/domain/repositories/registration_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockRepository extends Mock implements RegistrationRepository;

// Spec 010, T080: NGW-34 for the three roles, the refusals beside their
// field and "Aparecer na busca" (FR-055 to FR-058).
void main() {
  setUp(setUpApp);

  Future<GoRouter> open(
    WidgetTester tester,
    String salon, {
    Size size = wideScreen,
    double textScale = 1,
  }) async {
    await getIt<SessionListenable>().start();
    useScreen(tester, size);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      initialLocation: '/e/$salon/registration',
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router, textScale: textScale);
    await tester.settle();
    return router;
  }

  Finder fieldOf(String label) => find
      .ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate((widget) => widget is Column),
      )
      .first;

  Future<void> type(WidgetTester tester, String label, String text) async {
    final editable = find.descendant(
      of: fieldOf(label),
      matching: find.byType(EditableText),
    );
    await tester.enterText(editable.first, text);
    await tester.pump();
  }

  testWidgets('the owner: a refusal beside its field, then saved', (
    tester,
  ) async {
    await open(tester, DemoIds.belaFlor);
    expect(find.text('Studio Bela Flor'), findsWidgets);
    expect(find.text(l10n.registrationPointDone), findsOneWidget);
    expect(find.text(l10n.registrationListedLabel), findsOneWidget);
    // "Seu salão" in the menu, with "Dados do salão" marked.
    expect(find.text(l10n.salonYoursTitle.toUpperCase()), findsOneWidget);
    expect(find.text(l10n.salonAreaTeamAccess), findsOneWidget);
    await type(tester, l10n.registrationDocument, '1');
    await tester.ensureVisible(find.text(l10n.registrationSave));
    await tester.tap(find.text(l10n.registrationSave));
    await tester.settle();
    expect(find.text(l10n.refusalInvalidDocument), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    await type(tester, l10n.registrationDocument, '12345678909');
    await tester.ensureVisible(find.text(l10n.registrationSave));
    await tester.tap(find.text(l10n.registrationSave));
    await tester.pump();
    expect(find.text(l10n.registrationSavedLive), findsOneWidget);
    await tester.settle();
  });

  testWidgets('a reserved word for the link', (tester) async {
    await open(tester, DemoIds.belaFlor);
    await type(tester, l10n.registrationSlug, 'horelia');
    await tester.ensureVisible(find.text(l10n.registrationSave));
    await tester.tap(find.text(l10n.registrationSave));
    await tester.settle();
    expect(find.text(l10n.refusalSlugReserved), findsOneWidget);
  });

  testWidgets('"Aparecer na busca" changes for the approved salon', (
    tester,
  ) async {
    await open(tester, DemoIds.belaFlor);
    await tester.ensureVisible(find.text(l10n.registrationListedLabel));
    await tester.tap(find.text(l10n.registrationListedLabel));
    await tester.settle();
    final listed = await getIt<RegistrationRepository>().get(DemoIds.belaFlor);
    expect(listed.valueOrNull?.listed, isFalse);
  });

  testWidgets('the management only reads name, address and WhatsApp', (
    tester,
  ) async {
    await open(tester, DemoIds.primavera);
    expect(
      find.text(
        'Avenida Oliveira Motta, 455 · Centro, '
        'Santo Antônio da Platina (PR)',
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.registrationSave), findsNothing);
    expect(find.text(l10n.registrationDocument), findsNothing);
  });

  testWidgets("the professional sees that it is the owner's", (tester) async {
    await open(tester, DemoIds.dalia);
    expect(find.text(l10n.registrationOwnerOnlyTitle), findsOneWidget);
  });

  testWidgets('a failure to read, then the form, with a large text', (
    tester,
  ) async {
    final repository = _MockRepository();
    var reads = 0;
    final demo = getIt<RegistrationRepository>();
    when(() => repository.get(any())).thenAnswer(
      (invocation) async => reads++ == 0
          ? const Failure(NetworkFailure())
          : await demo.get(invocation.positionalArguments.single as String),
    );
    getIt
      ..unregister<RegistrationRepository>()
      ..registerSingleton<RegistrationRepository>(repository);
    await open(tester, DemoIds.belaFlor, size: phoneScreen, textScale: 2);
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.bannerRetry));
    await tester.tap(find.text(l10n.bannerRetry));
    await tester.settle();
    expect(find.text(l10n.registrationSave), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the parts of "Seu salão" by role', () {
    expect(visibleAreas(MembershipRole.owner, EstablishmentStatus.draft), [
      SalonArea.start,
      SalonArea.summary,
      SalonArea.registration,
      SalonArea.teamAccess,
    ]);
    expect(visibleAreas(MembershipRole.owner, EstablishmentStatus.approved), [
      SalonArea.summary,
      SalonArea.registration,
      SalonArea.teamAccess,
    ]);
    expect(visibleAreas(MembershipRole.manager, EstablishmentStatus.draft), [
      SalonArea.registration,
    ]);
    expect(visibleAreas(MembershipRole.professional, null), isEmpty);
    expect(salonAreaPath('s', SalonArea.teamAccess), '/e/s/access');
    expect(salonAreaPath('s', SalonArea.summary), '/e/s/summary');
  });
}

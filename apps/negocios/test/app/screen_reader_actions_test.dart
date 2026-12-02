import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_negocios/features/reviews/ui/views/salon_reviews_view.dart';

import '../helpers/test_app.dart';

/// Controls that give a screen reader their own label (and hide the label
/// of their child) keep the tap, so TalkBack, VoiceOver and NVDA can press
/// them, not only hear them (review of the second wave, 5.1).
void expectTappable(WidgetTester tester, Finder finder) {
  expect(finder, findsWidgets);
  for (final element in finder.evaluate()) {
    final node = tester.getSemantics(find.byWidget(element.widget).first);
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.tap),
      isTrue,
      reason: '"${node.label}" is announced but cannot be pressed',
    );
  }
}

void main() {
  testWidgets('the agenda on a phone: the days, the unclosed banner and the '
      'salon switcher', (tester) async {
    final semantics = tester.ensureSemantics();
    await setUpApp();
    useScreen(tester, phoneScreen);
    await tester.pumpApp(const AgendaPage(establishmentId: DemoIds.belaFlor));
    await tester.settle();
    expectTappable(tester, find.bySemanticsLabel('Sábado, 28 de novembro'));
    expectTappable(
      tester,
      find.bySemanticsLabel(
        '${l10n.unclosedBanner(2)} ${l10n.unclosedBannerAction}',
      ),
    );
    expectTappable(
      tester,
      find.bySemanticsLabel('Studio Bela Flor. ${l10n.switchSalon}'),
    );
    semantics.dispose();
  });

  testWidgets('the agenda on a wide screen: the menu, the pickers of the '
      'block and the WhatsApp link of the detail', (tester) async {
    final semantics = tester.ensureSemantics();
    await setUpApp();
    useScreen(tester, wideScreen);
    await tester.pumpApp(const AgendaPage(establishmentId: DemoIds.belaFlor));
    await tester.settle();
    expectTappable(tester, find.bySemanticsLabel(l10n.navReviews));
    await tester.tap(find.text('Paula Ramos').first);
    await tester.settle();
    expectTappable(tester, find.bySemanticsLabel(RegExp('^Conversar no')));
    await tester.tap(find.bySemanticsLabel(l10n.detailClose));
    await tester.settle();
    await tester.tap(find.text(l10n.blockTimeButton).first);
    await tester.settle();
    expectTappable(
      tester,
      find.bySemanticsLabel(RegExp('^${l10n.blockProfessional}: ')),
    );
    semantics.dispose();
  });

  testWidgets('the invitation can be accepted by a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await setUpApp();
    useScreen(tester, wideScreen);
    await tester.pumpApp(const EstablishmentsView(autoOpen: false));
    await tester.settle();
    expectTappable(
      tester,
      find.bySemanticsLabel(l10n.invitationAcceptSemantic('Ateliê Íris')),
    );
    semantics.dispose();
  });

  testWidgets('the menu of the reviews takes a screen reader to the agenda', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await setUpApp();
    await getIt<SessionListenable>().start();
    useScreen(tester, wideScreen);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      initialLocation: const ReviewsRoute(establishmentId: DemoIds.belaFlor)
          .location,
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    expect(find.byType(SalonReviewsView), findsOneWidget);
    expectTappable(tester, find.bySemanticsLabel(l10n.navAgenda));
    tester.semantics.tap(find.semantics.byLabel(l10n.navAgenda));
    await tester.settle();
    expect(find.byType(AgendaPage), findsOneWidget);
    semantics.dispose();
  });
}

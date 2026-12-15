// Spec 007, E44 (US-075, US-076; FR-029 to FR-033), the web side, in Chrome
// with `flutter drive`. Runs paired with the Patrol test
// apps/cliente/integration_test/reviews/e44_reply_cross_test.dart: the app
// writes a review of a new account at Studio Bela Flor; here the owner signs
// in, opens "Avaliações" (NGW-05) and replies to it; the app then checks the
// reply under the review and the notice of it.
//
// With E2E_CROSS=solo it runs alone: the review is of the client of the
// seed, on a visit the bridge writes, sent by the function the app calls.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bridge.dart';
import 'support/salon.dart' show acceptTermsIfAsked, screenTexts;

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

// The seed (supabase/seed.sql): the salon, its owner and the client of
// spec 005.
const String _salonId = '5eed0000-0000-4000-8000-0000000000e1';
const String _ownerEmail = 'dona.belaflor@example.com';
const String _seededClientEmail = 'cliente.local@horelia.test';
const String _seededClientId = '5eed0005-0000-4000-8000-000000000001';

/// The app builds, signs a new account up and writes the review first.
const Duration _appTimeout = Duration(minutes: 20);

final AppLocalizations l10n = lookupAppLocalizations(const Locale('pt'));

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is HTextField && widget.label == label,
);

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is HButton && widget.label == label,
);

/// Pumps frames until [finder] shows, for up to [timeout]. The endless
/// animations (the loading flower) never settle, so no pumpAndSettle.
Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < timeout) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure(
    'Not shown within $timeout: $finder\nOn the screen: ${screenTexts()}',
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<Object?> _callAs(String profileId, String call) {
  final claims =
      '{"sub": "$profileId", "role": "authenticated", "aud": "authenticated"}';
  return Bridge.value('''
    with claims as materialized (
      select set_config('request.jwt.claims', '$claims', true) as c,
        set_config('request.jwt.claim.sub', '$profileId', true) as s,
        set_config('request.jwt.claim.role', 'authenticated', true) as r
    )
    select ($call)::text as result from claims
  ''');
}

/// The review to reply to: the app's, or one of the seed's client (solo).
Future<String> _review() async {
  if (!_solo) {
    final ready =
        (await Bridge.waitSignal('e44_review_ready', timeout: _appTimeout))!
            as Map<String, Object?>;
    return '${ready['review_id']}';
  }
  final visit = await Bridge.visit(_seededClientEmail, daysAgo: 2);
  await _callAs(_seededClientId, '''
    public.submit_review(
      '$visit'::uuid, 4, array['service'], 'Gostei muito, e2e web',
      '[]'::jsonb, false, gen_random_uuid()
    )
  ''');
  return '${await Bridge.value('''
    select r.id from public.reviews r where r.appointment_id = '$visit'
  ''')}';
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E44: the owner replies to a review on the web',
    timeout: const Timeout(Duration(minutes: 25)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      // The review first: then the code to the owner is surely more than a
      // minute after the one of E24 and E25, the limit of Auth for the same
      // address.
      final reviewId = await _review();
      final reply =
          'Obrigada pela visita! Volte sempre. '
          '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

      await bootstrap(AppFlavor.dev);
      await _waitFor(tester, find.text(l10n.signInMessage));
      await tester.enterText(_field(l10n.signInEmailLabel), _ownerEmail);
      final before = await Bridge.mailCount(_ownerEmail);
      await _tap(tester, _button(l10n.signInSubmit));
      final code = await Bridge.code(_ownerEmail, count: before + 1);
      await _waitFor(tester, find.byType(HCodeField));
      await tester.enterText(find.byType(HCodeField), code);
      await _waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.data == l10n.establishmentsTitle ||
                  widget.data == l10n.liveLabel),
        ),
      );

      // The agenda of Bela Flor, then "Avaliações" in its menu.
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .go('/e/$_salonId/agenda');
      // The salon asks for the terms of a version newer than hers first
      // (spec 010, the gate of the salon), then opens where she was going.
      await _waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.data == l10n.liveLabel ||
                  widget.data == l10n.termsAccept ||
                  widget.data == l10n.termsContinue),
        ),
      );
      await acceptTermsIfAsked(tester);
      await _waitFor(tester, find.text(l10n.liveLabel));
      await _tap(tester, find.text(l10n.navReviews));

      // NGW-05: "Responder" on her review, the text, "Publicar resposta".
      final card = find.byKey(ValueKey(reviewId));
      await _waitFor(tester, card);
      await _tap(
        tester,
        find.descendant(of: card, matching: _button(l10n.reviewsReply)),
      );
      await _waitFor(tester, _field(l10n.reviewsReplyField));
      await tester.enterText(_field(l10n.reviewsReplyField), reply);
      await tester.pump(const Duration(milliseconds: 300));
      await _tap(tester, _button(l10n.reviewsPublishReply));

      // Published: the reply on her card, and in the database.
      await _waitFor(
        tester,
        find.descendant(of: card, matching: find.text(reply)),
      );
      expect(
        await Bridge.value('''
          select x.body from public.review_replies x
          where x.review_id = '$reviewId'
        '''),
        reply,
      );
      if (!_solo) await Bridge.signal('e44_replied', {'reply': reply});
    },
  );
}

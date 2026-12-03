// Spec 007, E44 (US-075; FR-030, FR-032; quickstart.md, section 5), the
// Android side. Runs paired with
// apps/negocios/integration_test/e44_review_reply_test.dart in Chrome:
//
// - here: a visit of a new account at Studio Bela Flor, closed as
//   "concluído" by the bridge, and her review of it (sent to the database
//   as the app sends it; the screen itself is E42);
// - the web: the owner signs in to Horélia Negócios, opens "Avaliações" and
//   replies to it;
// - here again: the reply under her review in the tab Avaliações, and the
//   notice "Studio Bela Flor respondeu à sua avaliação" in the list of
//   notifications, which opens that tab.
//
// The two sides meet through the signals of the bridge, as E24 and E25.
// With E2E_CROSS=solo each side runs alone: here the owner replies by the
// function the web calls.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/bridge.dart';
import '../support/entry.dart';
import '../support/reviews.dart';

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

void main() {
  patrolTest(
    'E44: the reply of the salon, from the web to the app',
    config: e2eConfig,
    ($) async {
      final person = TestPerson(email: newEmail(), name: 'Helena Resposta');
      final body = uniqueText('Amei o corte da Marina');

      await startApp($);
      await createAccount($, person);
      final visit = await Bridge.visit(person.email, daysAgo: 2);
      final review = await submitReviewAs(
        person.email,
        visit,
        rating: 5,
        body: body,
      );

      final String reply;
      if (_solo) {
        reply = uniqueText('Obrigada, Helena! Volte sempre');
        await callAs(
          salonOwnerId,
          'public.save_review_reply('
          "'$review'::uuid, ${sqlText(reply)})",
        );
      } else {
        await Bridge.signal('e44_review_ready', {'review_id': review});
        final replied =
            (await Bridge.waitSignal('e44_replied', timeout: _webTimeout))!
                as Map<String, Object?>;
        reply = '${replied['reply']}';
      }

      // The tab Avaliações: the reply of the salon under her review.
      await openPlaceReviews($, salonSlug);
      await waitFor($, placeReview(body));
      expect(
        find.descendant(of: placeReview(body), matching: find.text(reply)),
        findsOneWidget,
        reason: 'the reply is under her review',
      );
      expect(
        find.descendant(
          of: placeReview(body),
          matching: find.text(l10n.reviewsReplyFrom(salonName)),
        ),
        findsOneWidget,
      );
      await tapBack($);

      // The list of notifications: the notice opens the tab.
      await openLink($, '/notifications');
      final notice = find.textContaining('respondeu à sua avaliação');
      await $(notice).waitUntilVisible();
      await $(notice).tap();
      await waitFor($, placeReview(body));
      expect(
        find.descendant(of: placeReview(body), matching: find.text(reply)),
        findsOneWidget,
      );
    },
  );
}

/// The web builds Negócios and signs the owner in before it replies.
const Duration _webTimeout = Duration(minutes: 20);

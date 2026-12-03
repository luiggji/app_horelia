// Spec 007, E42 (US-072, US-073, US-074; FR-010 to FR-012, FR-015, FR-020;
// quickstart.md, section 5): a visit the salon closed as "concluído" two
// days ago (written by the bridge); Anteriores, "Avaliar", 5 stars, two
// highlights and a text, "Enviar avaliação"; the card says "Você avaliou"
// with 5, the review is the first of the tab Avaliações of the salon, and
// Ateliê Íris, with fewer than 3 reviews, still hides its rating.
//
// The photo and its statement are not here yet: the app cannot pick photos
// until T078 to T080 (the photos of the review, waiting for the proof on
// the phone, T006 and T007). The review goes without one; the photo steps
// come back with those tasks.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/bridge.dart';
import '../support/entry.dart';
import '../support/reviews.dart';

void main() {
  patrolTest('E42: reviewing a visit', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail(), name: 'Carla Avaliadora');
    final body = uniqueText('Corte caprichado e no horário');

    await startApp($);
    await createAccount($, person);
    final visit = await Bridge.visit(person.email, daysAgo: 2);

    // Anteriores: the visit with "Avaliar".
    await openPastAppointments($);
    await $(l10n.appointmentReview).waitUntilVisible();
    await $(l10n.appointmentReview).tap();

    // CLI-44: the stars, two highlights and the text.
    await $(l10n.reviewTitle).waitUntilVisible();
    await $(find.bySemanticsLabel(l10n.reviewStarSemantics(5))).tap();
    await $(l10n.reviewRatingWord5).waitUntilVisible();
    await $(l10n.reviewPraise('service')).tap();
    await $(l10n.reviewPraise('result')).tap();
    await $(textField(l10n.reviewCommentLabel)).enterText(body);
    await $(l10n.reviewSend).tap();

    // Sent: back on Anteriores, which now says "Você avaliou" with 5.
    await $(find.bySemanticsLabel(l10n.appointmentReviewedLabel(5)))
        .waitUntilVisible();
    expect($(l10n.appointmentReview), findsNothing);
    final saved = await Bridge.rows('''
      select r.rating, r.status::text as status,
        array_to_string(r.highlights, ',') as highlights, r.body
      from public.reviews r where r.appointment_id = '$visit'
    ''');
    expect(saved, hasLength(1), reason: 'one review of the visit');
    expect(saved.single['rating'], 5);
    expect(saved.single['status'], 'published');
    expect(saved.single['highlights'], 'service,result');
    expect(saved.single['body'], body);

    // The tab Avaliações of the salon: hers first, the newest.
    await openPlaceReviews($, salonSlug);
    await waitFor($, placeReview(body));
    expect(
      find.descendant(of: firstPlaceReview, matching: find.text(body)),
      findsOneWidget,
      reason: 'her review is the first of the tab',
    );

    // Ateliê Íris, with two reviews: no rating, only the rule of 3.
    await openPlaceReviews($, irisSlug);
    await $(l10n.reviewsFewNote).waitUntilVisible();
  });
}

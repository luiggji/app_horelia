import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_review_card.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'agenda.dart';
import 'app.dart';
import 'bridge.dart';
import 'entry.dart';

// The places of the seed the favorites and the reviews use
// (supabase/seed.sql). Bela Flor (see agenda.dart) has five reviews, so its
// rating shows; Ateliê Íris has two, below the rule of 3.
const String irisSlug = 'teste-atelie-iris';

/// The heart of [place] when it is not a favorite yet ("Favoritar …").
Finder heartToAdd(String place) =>
    find.bySemanticsLabel(l10n.favoriteAdd(place));

/// The heart of [place] when it is a favorite ("Tirar … dos favoritos").
Finder heartToRemove(String place) =>
    find.bySemanticsLabel(l10n.favoriteRemove(place));

/// The review of [body] in the tab Avaliações of a place.
Finder placeReview(String body) =>
    find.ancestor(of: find.text(body), matching: find.byType(PlaceReviewCard));

/// The first review of the tab Avaliações on screen (the newest).
Finder get firstPlaceReview => find.byType(PlaceReviewCard).first;

/// A text nobody else writes, so a review is found by it.
String uniqueText(String start) =>
    '$start ${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';

/// The profile of the place with [slug] on the tab Avaliações, by its link.
Future<void> openPlaceReviews(PatrolIntegrationTester $, String slug) =>
    openLink($, '/places/$slug?tab=reviews');

/// The review of [appointmentId] sent by the account of [email] straight to
/// the database, as the app sends it (the screen itself is E42). Returns
/// the id of the review.
Future<String> submitReviewAs(
  String email,
  String appointmentId, {
  required int rating,
  required String body,
}) async {
  final answer = await callAs(
    await profileIdOf(email),
    "public.submit_review('$appointmentId'::uuid, $rating, "
    "array['service', 'result'], ${sqlText(body)}, '[]'::jsonb, false, "
    'gen_random_uuid())',
  );
  final review = jsonDecode('$answer') as Map<String, Object?>;
  return review['id']! as String;
}

/// Waits up to [timeout] for [select] (one value) to answer [expected]:
/// what the app sends after it already shows the change.
Future<void> waitForValue(
  String select,
  Object expected, {
  required String reason,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final deadline = DateTime.now().add(timeout);
  Object? value;
  while (DateTime.now().isBefore(deadline)) {
    value = await Bridge.value(select);
    if (value == expected) return;
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
  throw TestFailure('$reason: expected $expected, found $value');
}

/// Waits up to [timeout] until [finder] shows nothing, pumping frames.
Future<void> waitForGone(
  PatrolIntegrationTester $,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (isShown(finder)) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('Still shown after $timeout: $finder');
    }
    await $.pump(const Duration(milliseconds: 200));
  }
}

/// Agendamentos → Anteriores, from any tab.
Future<void> openPastAppointments(PatrolIntegrationTester $) async {
  await openTab($, l10n.tabAppointments);
  await $(l10n.appointmentsPast).tap();
}

/// After the code of an account that already has its sign-up, on a phone
/// where the app starts from nothing: the offer of notifications when it
/// shows (spec 006), up to Início.
Future<void> finishSignIn(PatrolIntegrationTester $, TestPerson person) async {
  final offer = find.text(l10n.notificationsTitle);
  final home = find.byType(HBottomNavBar);
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (!isShown(offer) && !isShown(home)) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure(
        'Neither the offer of notifications nor Início; on screen: '
        '${screenTexts()}',
      );
    }
    await $.pump(const Duration(milliseconds: 200));
  }
  if (isShown(offer)) await $(l10n.notNow).tap();
  await expectAccountHome($, person);
}

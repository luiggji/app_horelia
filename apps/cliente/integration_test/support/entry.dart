import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:patrol/patrol.dart';

import 'app.dart';
import 'bridge.dart';

final Random _random = Random.secure();

/// A new address on the test domain (`e2e-<random>@example.test`), so each
/// test gets an account nobody used. Mailpit gets every e-mail of the stack.
String newEmail() {
  final suffix = List.generate(
    10,
    (_) => _random.nextInt(36),
  ).map((n) => n.toRadixString(36)).join();
  return 'e2e-$suffix@example.test';
}

/// The account of the seed with a complete sign-up (spec 005,
/// supabase/seed.sql).
const String seededClientEmail = 'cliente.local@horelia.test';

/// Someone signing up in a test: letters only in the name (the sign-up
/// refuses digits), a mobile number of the 43 area code.
class TestPerson {
  const TestPerson({
    required this.email,
    this.name = 'Ana Paula Teste',
    this.phone = '43991234567',
  });

  final String email;
  final String name;
  final String phone;

  String get firstName => name.split(' ').first;
}

/// The text field with [label] (DS-03 keeps the label above the field).
Finder textField(String label) => find.byWidgetPredicate(
  (widget) => widget is HTextField && widget.label == label,
);

/// The text inside the six-digit code field.
String codeFieldText(PatrolIntegrationTester $) =>
    _editableText($, find.byType(HCodeField));

/// The text inside the field with [label].
String fieldText(PatrolIntegrationTester $, String label) =>
    _editableText($, textField(label));

String _editableText(PatrolIntegrationTester $, Finder field) => $.tester
    .widget<EditableText>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    )
    .controller
    .text;

/// Taps the back button of the top bar (an icon with its label for screen
/// readers).
Future<void> tapBack(PatrolIntegrationTester $) =>
    $(find.bySemanticsLabel(l10n.back)).tap();

/// The entry screen, after the splash or a sign-out.
Future<void> expectEntryScreen(PatrolIntegrationTester $) async {
  await $(l10n.entryHeading).waitUntilVisible();
}

/// Início of a guest.
Future<void> expectGuestHome(PatrolIntegrationTester $) async {
  await $(l10n.homeGreetingGuest).waitUntilVisible();
}

/// Início of an account, greeting her by the first name.
Future<void> expectAccountHome(PatrolIntegrationTester $, TestPerson person) =>
    $(l10n.homeGreeting(person.firstName)).waitUntilVisible();

/// From the entry screen: "Continuar como convidada".
Future<void> continueAsGuest(PatrolIntegrationTester $) async {
  await expectEntryScreen($);
  await $(l10n.continueAsGuest).tap();
  await expectGuestHome($);
}

/// Runs [send], which sends an e-mail to [email], and returns the code of
/// that e-mail, read in Mailpit.
Future<String> codeSentBy(String email, Future<void> Function() send) async {
  final before = await Bridge.mailCount(email);
  await send();
  return await Bridge.code(email, count: before + 1);
}

/// From the entry screen: "Continuar com e-mail", the address and "Receber
/// código", up to the code screen. [typed] is what goes into the field (to
/// try capitals and spaces); the code goes to [email].
Future<String> requestCode(
  PatrolIntegrationTester $,
  String email, {
  String? typed,
}) async {
  await $(l10n.signInEmail).tap();
  await $(textField(l10n.emailLabel)).enterText(typed ?? email);
  return await codeSentBy(email, () async {
    await $(l10n.signInSendCode).tap();
    await $(l10n.codeTitle).waitUntilVisible();
  });
}

/// Types [code]; the screen checks it at the sixth digit.
Future<void> enterCode(PatrolIntegrationTester $, String code) async {
  await $(HCodeField).enterText(code);
}

/// A code that is surely wrong: the right one with the last digit changed.
String wrongCode(String code) {
  final last = (int.parse(code[5]) + 1) % 10;
  return '${code.substring(0, 5)}$last';
}

/// "Vamos nos conhecer": name, mobile and "Concluir".
Future<void> fillSignUp(PatrolIntegrationTester $, TestPerson person) async {
  await $(l10n.signUpTitle).waitUntilVisible();
  await $(textField(l10n.nameLabel)).enterText(person.name);
  await $(textField(l10n.phoneLabel)).enterText(person.phone);
  await $(l10n.signUpSubmit).tap();
}

/// The two permission screens of a new account, both with "Agora não"
/// (location would ask the phone; the agenda tests do not need it).
Future<void> skipPermissions(PatrolIntegrationTester $) async {
  await $(l10n.locationTitle).waitUntilVisible();
  await $(l10n.notNow).tap();
  await $(l10n.notificationsTitle).waitUntilVisible();
  await $(l10n.notNow).tap();
}

/// From the entry screen of the first opening to Início with a new account.
/// Returns when the code was asked, for the 60 s between two e-mails to the
/// same address.
Future<DateTime> createAccount(
  PatrolIntegrationTester $,
  TestPerson person,
) async {
  await expectEntryScreen($);
  final code = await requestCode($, person.email);
  final sentAt = DateTime.now();
  await enterCode($, code);
  await fillSignUp($, person);
  await skipPermissions($);
  await expectAccountHome($, person);
  return sentAt;
}

/// From the entry screen, with an account that already has its sign-up.
Future<void> signInExisting(PatrolIntegrationTester $, String email) async {
  await expectEntryScreen($);
  final code = await requestCode($, email);
  await enterCode($, code);
}

/// Auth sends one e-mail a minute to the same address
/// (`[auth.email] max_frequency`): waits until a minute passed since
/// [sentAt].
Future<void> waitForNextCode(DateTime sentAt) async {
  final ready = sentAt.add(const Duration(seconds: 62));
  final left = ready.difference(DateTime.now());
  if (left > Duration.zero) await Future<void>.delayed(left);
}

/// No internet: Wi-Fi and mobile data off (the end-to-end bridge is out of
/// reach meanwhile too).
Future<void> goOffline(PatrolIntegrationTester $) async {
  await $.platform.mobile.disableWifi();
  await $.platform.mobile.disableCellular();
}

/// The internet back, waiting until the computer answers again.
Future<void> goOnline(PatrolIntegrationTester $) async {
  await $.platform.mobile.enableWifi();
  await $.platform.mobile.enableCellular();
  final deadline = DateTime.now().add(const Duration(seconds: 60));
  while (true) {
    try {
      await Bridge.mailCount('nobody@example.test');
      return;
    } on Object {
      if (DateTime.now().isAfter(deadline)) rethrow;
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  }
}

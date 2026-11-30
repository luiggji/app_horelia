import 'package:patrol/patrol.dart';

import 'app.dart';
import 'entry.dart';

/// From any tab: Perfil → Privacidade.
Future<void> openPrivacy(PatrolIntegrationTester $) async {
  await openTab($, l10n.tabProfile);
  await $(l10n.profilePrivacy).scrollTo();
  await $(l10n.profilePrivacy).tap();
  await $(l10n.privacyExportTitle).waitUntilVisible();
}

/// From Privacidade: "Excluir minha conta", the box "Entendo…" and the
/// button, up to the final sheet, which sends the code to [email]. Returns
/// that code.
Future<String> openFinalDeleteSheet(
  PatrolIntegrationTester $,
  String email,
) async {
  await $(l10n.deleteAccountAction).scrollTo();
  await $(l10n.deleteAccountAction).tap();
  await $(l10n.deleteAccountTitle).waitUntilVisible();
  await $(l10n.deleteAccountUnderstand).scrollTo();
  await $(l10n.deleteAccountUnderstand).tap();
  return await codeSentBy(email, () async {
    await $(l10n.deleteAccountAction).tap();
    await $(l10n.deleteConfirmTitle).waitUntilVisible();
  });
}

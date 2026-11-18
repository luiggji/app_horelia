import 'package:flutter/material.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "... os Termos de Uso e a Política de Privacidade.", with the two names
/// in raspberry. The pages come with the profile flow (F); until then the
/// names are highlighted text, not links.
TextSpan legalSpan(BuildContext context, {required String lead}) {
  final l10n = AppLocalizations.of(context);
  final link = TextStyle(
    color: HoreliaColors.of(context).raspberry,
    fontWeight: FontWeight.w600,
  );
  return TextSpan(
    children: [
      TextSpan(text: '$lead '),
      TextSpan(text: l10n.legalTerms, style: link),
      TextSpan(text: ' ${l10n.legalAnd} '),
      TextSpan(text: l10n.legalPrivacy, style: link),
      const TextSpan(text: '.'),
    ],
  );
}

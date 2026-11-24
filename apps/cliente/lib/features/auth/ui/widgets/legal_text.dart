import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/widgets/legal_pages.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "... os Termos de Uso e a Política de Privacidade.", with the two names
/// in raspberry, each a link to its page in the browser inside the app; with
/// no address in the build config, the "Em breve" screen (spec 003, FR-007,
/// research R20).
///
/// With [breakAfterLead], the names start a line of their own, as on the
/// entry screen (CLI-03).
class LegalText extends StatefulWidget {
  const LegalText({
    required this.lead,
    this.breakAfterLead = false,
    this.style,
    this.opener,
    super.key,
  });

  /// The words before the names, such as "Ao continuar, você aceita os".
  final String lead;

  final bool breakAfterLead;

  final TextStyle? style;

  /// Opens a page in the browser; the browser inside the app by default.
  final LegalPageOpener? opener;

  @override
  State<LegalText> createState() => _LegalTextState();
}

class _LegalTextState extends State<LegalText> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => _open(LegalPage.terms);
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => _open(LegalPage.privacy);

  Future<void> _open(LegalPage page) async {
    final opener = widget.opener;
    final opened = opener == null
        ? await openLegalPage(context, page)
        : await openLegalPage(context, page, open: opener);
    if (!opened && mounted) {
      HToast.show(
        context,
        message: AppLocalizations.of(context).legalOpenFailed,
      );
    }
  }

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final link = TextStyle(
      color: HoreliaColors.of(context).raspberry,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: widget.breakAfterLead
                ? '${widget.lead}\n'
                : '${widget.lead} ',
          ),
          TextSpan(
            text: l10n.legalTerms,
            style: link,
            recognizer: _terms,
            semanticsLabel: l10n.legalTerms,
          ),
          TextSpan(text: ' ${l10n.legalAnd} '),
          TextSpan(
            text: l10n.legalPrivacy,
            style: link,
            recognizer: _privacy,
            semanticsLabel: l10n.legalPrivacy,
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
      style: widget.style,
    );
  }
}

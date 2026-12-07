import 'dart:async';

import 'package:flutter/material.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Falar com a Horélia": the WhatsApp and the e-mail of Horélia from the
/// config (owner answers of 07/12/2026). Hidden while both are empty.
class ContactHorelia extends StatelessWidget {
  const ContactHorelia({this.config, this.open, super.key});

  /// The config; by default the app's.
  final NegociosConfig? config;

  /// Opens an address; replaced in tests.
  final Future<void> Function(Uri uri)? open;

  NegociosConfig get _config =>
      config ??
      (getIt.isRegistered<NegociosConfig>()
          ? getIt<NegociosConfig>()
          : const NegociosConfig());

  Future<void> _open(Uri uri) async {
    final opener = open;
    if (opener != null) return await opener(uri);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final config = _config;
    if (!config.hasContact) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final whatsapp = config.contactWhatsappUri;
    final email = config.contactEmailUri;
    return Wrap(
      spacing: HoreliaSpacing.s8,
      runSpacing: HoreliaSpacing.s4,
      children: [
        if (whatsapp != null)
          HButton.outline(
            label: l10n.contactHoreliaWhatsapp,
            size: HButtonSize.compact,
            leadingIcon: HoreliaIcons.chat,
            onPressed: () => unawaited(_open(whatsapp)),
          ),
        if (email != null)
          HButton.text(
            label: l10n.contactHoreliaEmail,
            size: HButtonSize.compact,
            leadingIcon: HoreliaIcons.email,
            onPressed: () => unawaited(_open(email)),
          ),
      ],
    );
  }
}

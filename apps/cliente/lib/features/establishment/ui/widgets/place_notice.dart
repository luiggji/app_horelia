import 'package:flutter/material.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What the links that leave the app answer in the demonstration (WhatsApp,
/// Instagram, the map of the phone and sharing): they stay off until the
/// real profile arrives, and say so in a quick notice (DS-06).
void showExternalLinkNotice(BuildContext context) => HToast.show(
  context,
  message: AppLocalizations.of(context).placeExternalNotice,
);

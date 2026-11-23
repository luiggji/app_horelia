import 'package:flutter/material.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What the shortcuts that leave the app answer in the demonstration
/// (WhatsApp, Instagram, the map and the calendar of the phone, sharing):
/// they stay off until the real actions arrive with their ADR, and say so in
/// a quick notice (DS-06).
void showExternalLinkNotice(BuildContext context) =>
    HToast.show(context, message: AppLocalizations.of(context).demoOutsideApp);

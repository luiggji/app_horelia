import 'package:flutter/material.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What the shortcuts that leave the app answer in the demonstration: the
/// links of a demonstration place (WhatsApp, Instagram, the way there; the
/// real places open them, `openPlaceLink`) and sharing, which stays off
/// until it arrives with its ADR. A quick notice says so (DS-06).
void showExternalLinkNotice(BuildContext context) =>
    HToast.show(context, message: AppLocalizations.of(context).demoOutsideApp);

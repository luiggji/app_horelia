import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What an error screen says for a failure: icon, title and message, from the
/// ARB. Features with their own wording handle their codes first and fall
/// back to this.
typedef FailureMessage = ({IconData icon, String title, String message});

/// The general wording for [failure], as in CLI-15c (no connection) and
/// CLI-15d (anything else).
FailureMessage failureMessage(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      NetworkFailure() => (
        icon: HoreliaIcons.offline,
        title: l10n.errorOfflineTitle,
        message: l10n.errorOfflineMessage,
      ),
      _ => (
        icon: HoreliaIcons.error,
        title: l10n.errorGenericTitle,
        message: l10n.errorGenericMessage,
      ),
    };

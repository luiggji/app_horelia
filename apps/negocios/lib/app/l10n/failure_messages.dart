import 'package:flutter/widgets.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What an error screen says for a failure: icon, title and message.
typedef FailureMessage = ({IconData icon, String title, String message});

/// The general wording for [failure] (DS-06): no connection, or anything
/// else.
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

/// One line for a failure under a field or in a notice.
String failureLine(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      NetworkFailure() => l10n.errorOfflineMessage,
      ConflictFailure(code: ConflictCodes.rateLimited) => l10n.errorRateLimited,
      PermissionFailure() => l10n.forbiddenAction,
      ConflictFailure(code: ConflictCodes.establishmentUnavailable) =>
        l10n.readOnlyAction,
      _ => l10n.errorGenericMessage,
    };

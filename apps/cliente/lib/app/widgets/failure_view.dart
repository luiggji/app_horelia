import 'dart:async';

import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Opens the entry screens over the current one, for a part of the app that
/// needs an account.
void openSignIn(BuildContext context) =>
    unawaited(const SignInRoute().push<void>(context));

/// The invitation to sign in on a screen that is only for an account, when a
/// link or a session that ended brought a guest to it. A tab that a guest
/// can open says, with [icon], [title] and [message], what the account would
/// show there.
class AccountOnlyView extends StatelessWidget {
  const AccountOnlyView({this.icon, this.title, this.message, super.key});

  /// The icon of the tab; the profile one by default.
  final IconData? icon;

  /// "Entre para ver seus favoritos"; the general wording by default.
  final String? title;

  /// What the account would show there; the general wording by default.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HStateView(
      icon: icon ?? HoreliaIcons.profile,
      title: title ?? l10n.accountOnlyTitle,
      message: message ?? l10n.accountOnlyMessage,
      actionLabel: l10n.signInOrCreate,
      onAction: () => openSignIn(context),
    );
  }
}

/// What a whole screen shows when its data could not load: the general
/// wording with "Tentar de novo", or the invitation to sign in when the
/// failure is the lack of an account, which no retry would solve.
class FailureView extends StatelessWidget {
  const FailureView({required this.failure, required this.onRetry, super.key});

  final AppFailure failure;

  /// Asks for the data again.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Widget view;
    if (failure is UnauthenticatedFailure) {
      view = const AccountOnlyView();
    } else {
      final message = failureMessage(l10n, failure);
      view = HStateView(
        icon: message.icon,
        title: message.title,
        message: message.message,
        actionLabel: l10n.tryAgain,
        onAction: onRetry,
      );
    }
    return Center(child: SingleChildScrollView(child: view));
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Opens the entry screens over the current one, for a part of the app that
/// needs an account. [onReturn] runs once she is back on it (the entry flow
/// ends on the screen that opened it), so that screen loads again by itself
/// and shows what the account has.
void openSignIn(BuildContext context, {VoidCallback? onReturn}) =>
    unawaited(_signIn(context, onReturn));

Future<void> _signIn(BuildContext context, VoidCallback? onReturn) async {
  await const SignInRoute().push<void>(context);
  onReturn?.call();
}

/// The invitation to sign in on a screen that is only for an account, when a
/// link or a session that ended brought a guest to it. A tab that a guest
/// can open says, with [icon], [title] and [message], what the account would
/// show there.
class AccountOnlyView extends StatelessWidget {
  const AccountOnlyView({
    this.icon,
    this.title,
    this.message,
    this.onReturn,
    super.key,
  });

  /// The icon of the tab; the profile one by default.
  final IconData? icon;

  /// "Entre para ver seus favoritos"; the general wording by default.
  final String? title;

  /// What the account would show there; the general wording by default.
  final String? message;

  /// Loads the screen again once she is back from the entry flow.
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HStateView(
      icon: icon ?? HoreliaIcons.profile,
      title: title ?? l10n.accountOnlyTitle,
      message: message ?? l10n.accountOnlyMessage,
      actionLabel: l10n.signInOrCreate,
      onAction: () => openSignIn(context, onReturn: onReturn),
    );
  }
}

/// What a screen says when what it was opened for is not there anymore (a
/// link to a place, a service or a professional that is gone): its own
/// wording and, when there is one, the way on.
class NotFoundContent {
  const NotFoundContent({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;

  /// The way on, such as "Ver lugares"; none when there is only back.
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// What a whole screen shows when its data could not load: the general
/// wording with "Tentar de novo", the invitation to sign in when the
/// failure is the lack of an account, which no retry would solve, and the
/// screen's own [notFound] when what it was opened for is gone.
class FailureView extends StatelessWidget {
  const FailureView({
    required this.failure,
    required this.onRetry,
    this.notFound,
    this.secondaryLabel,
    this.onSecondary,
    this.centered = true,
    super.key,
  });

  final AppFailure failure;

  /// Asks for the data again; also when she comes back signed in.
  final VoidCallback onRetry;

  /// What the screen says for a `NotFoundFailure`; the general wording when
  /// null.
  final NotFoundContent? notFound;

  /// A second way out under "Tentar de novo", such as "Voltar para o
  /// Início".
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// Centers the message on the screen, scrolling when it does not fit.
  /// Off for a screen that already does it around it.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final missing = notFound;
    final Widget view;
    if (failure is UnauthenticatedFailure) {
      // Back signed in, the screen asks for its data again by itself.
      view = AccountOnlyView(onReturn: onRetry);
    } else if (failure is NotFoundFailure && missing != null) {
      view = HStateView(
        icon: missing.icon,
        title: missing.title,
        message: missing.message,
        actionLabel: missing.actionLabel,
        onAction: missing.onAction,
      );
    } else {
      final message = failureMessage(l10n, failure);
      view = HStateView(
        icon: message.icon,
        title: message.title,
        message: message.message,
        actionLabel: l10n.tryAgain,
        onAction: onRetry,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
      );
    }
    return centered ? Center(child: SingleChildScrollView(child: view)) : view;
  }
}

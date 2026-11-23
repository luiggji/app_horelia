import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The page of an address that leads nowhere: a link that is wrong, old or
/// cut. It says so in the words of the app and leads to Início.
class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: HStateView(
              icon: HoreliaIcons.search,
              title: l10n.notFoundTitle,
              message: l10n.notFoundMessage,
              actionLabel: l10n.notFoundAction,
              onAction: () => const HomeRoute().go(context),
            ),
          ),
        ),
      ),
    );
  }
}

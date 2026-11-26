import 'package:flutter/material.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// An address that does not exist, or a record out of her reach.
class NotFoundView extends StatelessWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: HoreliaColors.of(context).offWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: HStateView(
            icon: HoreliaIcons.search,
            title: l10n.notFoundTitle,
            message: l10n.notFoundMessage,
            actionLabel: l10n.notFoundAction,
            onAction: () => const EstablishmentsRoute(list: true).go(context),
          ),
        ),
      ),
    );
  }
}

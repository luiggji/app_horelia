import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A whole screen that is not built yet, with the bar to go back: to the
/// screen below, or to Início when a link opened it and nothing is below.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: HTopBar.inner(
        title: title,
        onBack: () =>
            context.canPop() ? context.pop() : const HomeRoute().go(context),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: HStateView(
            icon: HoreliaIcons.time,
            title: l10n.comingSoonTitle,
            message: l10n.comingSoonScreen,
          ),
        ),
      ),
    );
  }
}

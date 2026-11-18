import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A tab that has no content yet: its title and a "coming soon" state that
/// says what it will hold. Each tab gets its real page with its spec.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({required this.tab, super.key});

  final AppTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: HTopBar.tab(title: tab.label(l10n)),
      body: Center(
        child: SingleChildScrollView(
          child: HStateView(
            icon: tab.icon,
            title: l10n.comingSoonTitle,
            message: tab.comingSoon(l10n),
          ),
        ),
      ),
    );
  }
}

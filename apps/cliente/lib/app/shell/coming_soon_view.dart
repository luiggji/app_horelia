import 'package:flutter/material.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A whole screen that is not built yet (the profile of a place, the
/// notifications), with the bar to go back.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: HTopBar.inner(
        title: title,
        onBack: () => Navigator.of(context).maybePop(),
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

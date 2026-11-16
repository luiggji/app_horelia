import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The frame of the five tabs: the current tab above and the fixed bottom
/// bar. Each tab keeps its own history; tapping the current tab again goes
/// back to its first screen.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: HBottomNavBar(
        items: [
          for (final tab in AppTab.values)
            HNavItem(icon: tab.icon, label: tab.label(l10n)),
        ],
        currentIndex: navigationShell.currentIndex,
        onSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

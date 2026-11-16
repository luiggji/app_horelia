import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The five tabs of the app, in the order of the bottom bar (CLAUDE.md,
/// section 8).
enum AppTab {
  home(HoreliaIcons.home),
  appointments(HoreliaIcons.calendar),
  discover(HoreliaIcons.discover),
  favorites(HoreliaIcons.favorite),
  profile(HoreliaIcons.profile);

  AppTab(this.icon);

  /// The icon in the bottom bar and on the coming soon state.
  final IconData icon;

  /// The name in the bottom bar and in the tab title.
  String label(AppLocalizations l10n) => switch (this) {
    home => l10n.tabHome,
    appointments => l10n.tabAppointments,
    discover => l10n.tabDiscover,
    favorites => l10n.tabFavorites,
    profile => l10n.tabProfile,
  };

  /// What the tab will hold, while it is empty.
  String comingSoon(AppLocalizations l10n) => switch (this) {
    home => l10n.comingSoonHome,
    appointments => l10n.comingSoonAppointments,
    discover => l10n.comingSoonDiscover,
    favorites => l10n.comingSoonFavorites,
    profile => l10n.comingSoonProfile,
  };
}

import 'package:horelia_cliente/l10n/gen/app_localizations.dart';

/// The sections of the profile of a place, in the order of the tabs
/// (CLI-20, CLI-22, CLI-24, CLI-25). Also the `tab` of `/places/<slug>`.
enum PlaceTab {
  services,
  team,
  reviews,
  about;

  /// The name on the tab.
  String label(AppLocalizations l10n) => switch (this) {
    PlaceTab.services => l10n.placeTabServices,
    PlaceTab.team => l10n.placeTabTeam,
    PlaceTab.reviews => l10n.placeTabReviews,
    PlaceTab.about => l10n.placeTabAbout,
  };
}

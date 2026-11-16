import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The font families bundled with `horelia_ui`: two for text and two for the
/// Phosphor icons.
///
/// The files live in `assets/fonts/` and are never downloaded at runtime
/// (CLAUDE.md, section 8). Text styles pass [package], so apps get the fonts
/// as `packages/horelia_ui/<family>` without declaring them again.
abstract final class HoreliaFonts {
  /// The package that owns the font assets.
  static const String package = 'horelia_ui';

  /// Montserrat (400, 500 and 600): every text that is not a highlight title.
  static const String montserrat = 'Montserrat';

  /// Playfair Display (600): the brand and the highlight titles.
  static const String playfair = 'Playfair Display';

  /// Phosphor icons, regular weight (1.5 stroke at 24).
  static const String phosphorRegular = 'PhosphorRegular';

  /// Phosphor icons, filled (only the rating star).
  static const String phosphorFill = 'PhosphorFill';

  /// The license files of the bundled fonts, by the name shown on the app's
  /// license page.
  static const Map<String, String> licenseAssets = {
    montserrat: 'packages/horelia_ui/assets/fonts/OFL-Montserrat.txt',
    playfair: 'packages/horelia_ui/assets/fonts/OFL-PlayfairDisplay.txt',
    'Phosphor Icons': 'packages/horelia_ui/assets/icons/LICENSE-Phosphor.txt',
  };

  /// Adds the licenses of the bundled fonts (SIL Open Font License for the
  /// text, MIT for the icons) to the app's license page.
  ///
  /// Both licenses ask for the notice to travel with the fonts. Apps call this
  /// once during bootstrap.
  static void registerLicenses({AssetBundle? bundle}) {
    final source = bundle ?? rootBundle;
    LicenseRegistry.addLicense(() async* {
      for (final entry in licenseAssets.entries) {
        final text = await source.loadString(entry.value);
        yield LicenseEntryWithLineBreaks([entry.key], text);
      }
    });
  }
}

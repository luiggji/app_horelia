import 'package:flutter/foundation.dart';
import 'package:horelia_negocios/app/flavor.dart';

/// Build switches of Horélia Negócios, read from
/// `--dart-define-from-file=config/<flavor>.json`. Only public values: the
/// Supabase URL and publishable key are read by `SupabaseConfig` (ADR-0019).
@immutable
class NegociosConfig {
  const NegociosConfig({
    this.realData = false,
    this.salonSettings = false,
    this.termsUrl,
    this.privacyUrl,
  });

  /// Reads `HORELIA_REAL_DATA`, `SALON_SETTINGS_ENABLED`, `TERMS_URL` and
  /// `PRIVACY_URL`.
  factory NegociosConfig.fromEnvironment() => NegociosConfig(
    // The analyzer sees the define as its default; the build may not.
    // ignore: avoid_redundant_argument_values
    realData: const bool.fromEnvironment(realDataKey, defaultValue: false),
    // The same: false for the analyzer, read from the file by the build.
    // ignore: avoid_redundant_argument_values
    salonSettings: const bool.fromEnvironment(salonSettingsKey),
    termsUrl: _https(const String.fromEnvironment(termsUrlKey)),
    privacyUrl: _https(const String.fromEnvironment(privacyUrlKey)),
  );

  static const String realDataKey = 'HORELIA_REAL_DATA';
  static const String salonSettingsKey = 'SALON_SETTINGS_ENABLED';
  static const String termsUrlKey = 'TERMS_URL';
  static const String privacyUrlKey = 'PRIVACY_URL';

  /// The salons and the agenda come from the database functions of spec 005
  /// when true; from the demonstration, shaped by the same contracts, while
  /// those functions are not in the cloud project yet. The account is always
  /// the real one (spec 003).
  final bool realData;

  /// The group "Salão" of the menu (NGW-06) and its routes, from services
  /// to identity (spec 009). Off until the owner tries it with the salons
  /// of the beta (T102, constitution principle VIII): with it off, the
  /// menu has only Agenda and Avaliações and the new addresses show "não
  /// encontrada".
  final bool salonSettings;

  /// Stops the start of a published build ([AppFlavor.requiresRealData])
  /// that would show the demonstration to a salon: `stg` and `prod` need
  /// `HORELIA_REAL_DATA=true` in their config file (spec 005, T147). The
  /// publishing job also checks the file before building
  /// (`tools/quality/check_negocios_real_data.sh`).
  void ensureFitFor(AppFlavor flavor) {
    if (flavor.requiresRealData && !realData) {
      throw StateError(
        'Horélia Negócios ${flavor.name} was built without '
        '$realDataKey=true and would show the demonstration. Set it in '
        'config/${flavor.name}.json and build again.',
      );
    }
  }

  /// The page of the Terms of Use, when published.
  final Uri? termsUrl;

  /// The page of the Privacy Policy, when published.
  final Uri? privacyUrl;

  static Uri? _https(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null && uri.scheme == 'https' && uri.hasAuthority
        ? uri
        : null;
  }
}

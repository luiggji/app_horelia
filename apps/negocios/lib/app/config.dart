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
    // Spec 010: every piece is off while its key is empty.
    this.turnstileSiteKey,
    this.webPushVapidPublicKey,
    this.establishmentTermsUrl,
    this.contactWhatsapp,
    this.contactEmail,
    this.build = 0,
  });

  /// Reads `HORELIA_REAL_DATA`, `SALON_SETTINGS_ENABLED`, `TERMS_URL`,
  /// `PRIVACY_URL` and the keys of spec 010.
  factory NegociosConfig.fromEnvironment() => NegociosConfig(
    // The analyzer sees the define as its default; the build may not.
    // ignore: avoid_redundant_argument_values
    realData: const bool.fromEnvironment(realDataKey, defaultValue: false),
    // The same: false for the analyzer, read from the file by the build.
    // ignore: avoid_redundant_argument_values
    salonSettings: const bool.fromEnvironment(salonSettingsKey),
    termsUrl: _https(const String.fromEnvironment(termsUrlKey)),
    privacyUrl: _https(const String.fromEnvironment(privacyUrlKey)),
    turnstileSiteKey: textOf(const String.fromEnvironment(turnstileSiteKeyKey)),
    webPushVapidPublicKey: textOf(
      const String.fromEnvironment(webPushVapidPublicKeyKey),
    ),
    establishmentTermsUrl: _https(
      const String.fromEnvironment(establishmentTermsUrlKey),
    ),
    contactWhatsapp: whatsappOf(
      const String.fromEnvironment(contactWhatsappKey),
    ),
    contactEmail: emailOf(const String.fromEnvironment(contactEmailKey)),
    build: buildOf(const String.fromEnvironment(buildKey)),
  );

  static const String realDataKey = 'HORELIA_REAL_DATA';
  static const String salonSettingsKey = 'SALON_SETTINGS_ENABLED';
  static const String termsUrlKey = 'TERMS_URL';
  static const String privacyUrlKey = 'PRIVACY_URL';

  // Spec 010 (contracts/web-e-avisos.md; owner answers of 07/12/2026).
  static const String turnstileSiteKeyKey = 'TURNSTILE_SITE_KEY';
  static const String webPushVapidPublicKeyKey = 'WEB_PUSH_VAPID_PUBLIC_KEY';
  static const String establishmentTermsUrlKey = 'ESTABLISHMENT_TERMS_URL';
  static const String contactWhatsappKey = 'HORELIA_CONTACT_WHATSAPP';
  static const String contactEmailKey = 'HORELIA_CONTACT_EMAIL';

  /// The build number, given by `--dart-define=NEGOCIOS_BUILD` in the
  /// publishing job (the run number); 0 in development.
  static const String buildKey = 'NEGOCIOS_BUILD';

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

  /// The public site key of the entry check (Turnstile, ADR-0039); null
  /// keeps the check off and the code is asked for as before.
  final String? turnstileSiteKey;

  /// The public VAPID key of the browser notices (ADR-0040); null hides
  /// "Avisos" and the invitation to turn them on.
  final String? webPushVapidPublicKey;

  /// The page of the establishment terms, when published; null hides the
  /// link (the acceptance itself is asked by the database).
  final Uri? establishmentTermsUrl;

  /// The WhatsApp of Horélia ("Falar com a Horélia"), digits with the
  /// country code; null with [contactEmail] null hides the button.
  final String? contactWhatsapp;

  /// The e-mail of Horélia ("Falar com a Horélia").
  final String? contactEmail;

  /// The number of this build, sent in `x-horelia-build` and compared with
  /// `version.json` (ADR-0040).
  final int build;

  /// Whether "Falar com a Horélia" has somewhere to go.
  bool get hasContact => contactWhatsapp != null || contactEmail != null;

  /// The address of the WhatsApp of Horélia, when there is one.
  Uri? get contactWhatsappUri {
    final number = contactWhatsapp;
    return number == null ? null : Uri.https('wa.me', '/$number');
  }

  /// The address of the e-mail of Horélia, when there is one.
  Uri? get contactEmailUri {
    final email = contactEmail;
    return email == null ? null : Uri(scheme: 'mailto', path: email);
  }

  /// [value] as a build number; anything else is 0.
  static int buildOf(String value) {
    final number = int.tryParse(value.trim());
    return number == null || number < 0 ? 0 : number;
  }

  @visibleForTesting
  static String? textOf(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @visibleForTesting
  static String? whatsappOf(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length < 10 || digits.length > 15 ? null : digits;
  }

  @visibleForTesting
  static String? emailOf(String value) {
    final trimmed = value.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)
        ? trimmed
        : null;
  }

  static Uri? _https(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null && uri.scheme == 'https' && uri.hasAuthority
        ? uri
        : null;
  }
}

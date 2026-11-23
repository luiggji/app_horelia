import 'package:horelia_core/horelia_core.dart';

/// The account data of the client (ADR-0011): only name and mobile number
/// with WhatsApp, which the establishment uses for confirmations and
/// reminders. No CPF, since there is no payment in the app. The consent to
/// news and offers lives in the notification preferences, apart from the
/// account (`CLAUDE.md` section 13).
class ClientProfile {
  const ClientProfile({required this.name, required this.phone});

  /// Full name, validated (first and last name).
  final PersonName name;

  /// Brazilian mobile number with area code.
  final BrazilianMobilePhone phone;
}

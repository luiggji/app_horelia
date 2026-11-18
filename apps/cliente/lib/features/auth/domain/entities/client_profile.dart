import 'package:horelia_core/horelia_core.dart';

/// The account data of the client (ADR-0011): only name and mobile number
/// with WhatsApp, which the establishment uses for confirmations and
/// reminders. No CPF, since there is no payment in the app.
class ClientProfile {
  const ClientProfile({
    required this.name,
    required this.phone,
    required this.acceptsMarketing,
  });

  /// Full name, validated (first and last name).
  final PersonName name;

  /// Brazilian mobile number with area code.
  final BrazilianMobilePhone phone;

  /// Agreed to receive news and offers (separate from the account,
  /// `CLAUDE.md` section 13).
  final bool acceptsMarketing;
}

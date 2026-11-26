import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

/// The account data of the client (ADR-0011): only name and mobile number
/// with WhatsApp, which the establishment uses for confirmations and
/// reminders. No CPF, since there is no payment in the app. The consent to
/// news and offers lives in the notification preferences, apart from the
/// account (`CLAUDE.md` section 13).
class ClientProfile {
  /// Creates a complete profile.
  const ClientProfile({required this.name, required this.phone});

  /// Full name, validated (first and last name).
  final PersonName name;

  /// Brazilian mobile number with area code.
  final BrazilianMobilePhone phone;
}

/// What the sign-up form starts with (spec 003, contracts/app.md): the name
/// and mobile already saved, or the name Google or Apple sent. Plain text,
/// either may be empty, and the name may not pass the rule (a single word),
/// so the form shows the error in the field.
@immutable
class ClientProfileDraft {
  /// Creates a draft; both fields start empty.
  const ClientProfileDraft({this.name = '', this.phone = ''});

  /// Nothing to start with.
  static const ClientProfileDraft empty = ClientProfileDraft();

  /// The name, as it came.
  final String name;

  /// The mobile, formatted for the field, or empty.
  final String phone;

  @override
  bool operator ==(Object other) =>
      other is ClientProfileDraft && other.name == name && other.phone == phone;

  @override
  int get hashCode => Object.hash(name, phone);

  /// Never prints the name nor the mobile.
  @override
  String toString() => 'ClientProfileDraft(***)';
}

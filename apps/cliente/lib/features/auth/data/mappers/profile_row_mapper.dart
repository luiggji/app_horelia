import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_core/horelia_core.dart';

/// Reads a line of `profiles` (`full_name`, `phone_e164`; spec 001 and
/// contracts/app.md, "mappers").
abstract final class ProfileRowMapper {
  /// What the sign-up form starts with. The name comes as it is, even when
  /// it does not pass the rule, so the form shows the error in the field;
  /// the mobile comes formatted, or empty when it does not parse.
  static ClientProfileDraft toDraft(Map<String, dynamic>? row) {
    final name = _text(row, 'full_name');
    final phone = BrazilianMobilePhone.parse(_text(row, 'phone_e164'));
    return ClientProfileDraft(
      name: name,
      phone: phone is Success<BrazilianMobilePhone>
          ? phone.value.formatted
          : '',
    );
  }

  /// The profile when the sign-up is complete: a valid full name and a
  /// valid mobile. Null otherwise.
  static ClientProfile? toProfile(Map<String, dynamic>? row) {
    final name = PersonName.parse(_text(row, 'full_name'));
    final phone = BrazilianMobilePhone.parse(_text(row, 'phone_e164'));
    if (name case Success(value: final validName)) {
      if (phone case Success(value: final validPhone)) {
        return ClientProfile(name: validName, phone: validPhone);
      }
    }
    return null;
  }

  /// Whether the sign-up of this line is complete (FR-019).
  static bool isComplete(Map<String, dynamic>? row) => toProfile(row) != null;

  static String _text(Map<String, dynamic>? row, String column) {
    final value = row?[column];
    return value is String ? value : '';
  }
}

import 'package:flutter/services.dart';

/// Shows a Brazilian mobile number as it is typed: `(43) 99999-0000`. Keeps
/// only digits, up to 11 (area code and number).
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  static const int maxDigits = 11;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    final text = format(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// [digits] in the mask, as far as they go.
  static String format(String digits) {
    if (digits.isEmpty) return '';
    if (digits.length <= 2) return '($digits';
    final area = digits.substring(0, 2);
    final rest = digits.substring(2);
    if (rest.length <= 5) return '($area) $rest';
    return '($area) ${rest.substring(0, 5)}-${rest.substring(5)}';
  }
}

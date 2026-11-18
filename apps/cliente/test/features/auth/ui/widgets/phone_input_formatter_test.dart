import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/phone_input_formatter.dart';

void main() {
  String typed(String text) => const PhoneInputFormatter()
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text))
      .text;

  test('builds the mask as the digits come', () {
    expect(typed(''), '');
    expect(typed('4'), '(4');
    expect(typed('43'), '(43');
    expect(typed('439'), '(43) 9');
    expect(typed('4399876'), '(43) 99876');
    expect(typed('43998765'), '(43) 99876-5');
    expect(typed('43998765432'), '(43) 99876-5432');
  });

  test('keeps only digits, up to eleven, with the cursor at the end', () {
    final value = const PhoneInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '+55 (43) 99876-54321'),
    );
    expect(value.text, '(55) 43998-7654');
    expect(value.selection, TextSelection.collapsed(offset: value.text.length));
  });
}

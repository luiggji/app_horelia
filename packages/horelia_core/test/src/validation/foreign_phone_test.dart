import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  Result<ForeignPhone> rejected(ValidationReason reason) =>
      Failure(ValidationFailure(field: ForeignPhone.field, reason: reason));

  group('ForeignPhone', () {
    test('accepts a number in the E.164 format', () {
      for (final input in ['+351912345678', '+12025550123', '+4930123456']) {
        expect(ForeignPhone.parse(input).valueOrNull?.e164, input);
      }
    });

    test('ignores spaces, dots, hyphens and parentheses', () {
      for (final input in [
        '+351 912 345 678',
        '+1 (202) 555-0123',
        ' +44.20.7946.0958 ',
      ]) {
        expect(
          ForeignPhone.parse(input).valueOrNull?.e164,
          input.replaceAll(RegExp(r'[\s.()\-]'), ''),
          reason: input,
        );
      }
    });

    test('accepts from 8 to 15 digits after the plus sign', () {
      expect(ForeignPhone.parse('+12345678').isSuccess, isTrue);
      expect(ForeignPhone.parse('+123456789012345').isSuccess, isTrue);
    });

    test('requires a number', () {
      expect(ForeignPhone.parse(' '), rejected(ValidationReason.required));
      expect(ForeignPhone.parse('( ) -'), rejected(ValidationReason.required));
    });

    test('rejects what is not in the E.164 format', () {
      for (final input in [
        '351912345678',
        '+0351912345678',
        '+1234567',
        '+1234567890123456',
        '+351 91234567a',
        '++351912345678',
        '00351912345678',
      ]) {
        expect(
          ForeignPhone.parse(input),
          rejected(ValidationReason.invalidFormat),
          reason: input,
        );
      }
    });

    test('rejects a Brazilian number, which has its own entry', () {
      for (final input in ['+5543999998888', '+55 43 99999-8888']) {
        expect(
          ForeignPhone.parse(input),
          rejected(ValidationReason.invalidFormat),
          reason: input,
        );
      }
    });

    test('compares by number and hides it from logs', () {
      final phone = ForeignPhone.parse('+351 912 345 678').valueOrNull!;

      expect(phone, ForeignPhone.parse('+351912345678').valueOrNull);
      expect(
        phone.hashCode,
        ForeignPhone.parse('+351912345678').valueOrNull!.hashCode,
      );
      expect(phone, isNot(ForeignPhone.parse('+351912345679').valueOrNull));
      expect(phone.toString(), isNot(contains('351')));
    });
  });
}

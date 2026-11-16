import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  Result<BrazilianMobilePhone> rejected(ValidationReason reason) => Failure(
    ValidationFailure(field: BrazilianMobilePhone.field, reason: reason),
  );

  group('BrazilianMobilePhone', () {
    test('accepts a mobile number with any formatting', () {
      for (final input in [
        '(43) 99999-8888',
        '43999998888',
        '+55 43 99999 8888',
        '5543999998888',
        '043 99999-8888',
      ]) {
        final phone = BrazilianMobilePhone.parse(input).valueOrNull;

        expect(phone?.areaCode, '43', reason: input);
        expect(phone?.number, '999998888', reason: input);
      }
    });

    test('gives the international and the display formats', () {
      final phone = BrazilianMobilePhone.parse('43999998888').valueOrNull!;

      expect(phone.e164, '+5543999998888');
      expect(phone.formatted, '(43) 99999-8888');
    });

    test('keeps area code 55 when there is no country code', () {
      expect(
        BrazilianMobilePhone.parse('55 99999-8888').valueOrNull?.areaCode,
        '55',
      );
      expect(
        BrazilianMobilePhone.parse('+55 55 99999-8888').valueOrNull?.areaCode,
        '55',
      );
    });

    test('requires a number', () {
      expect(
        BrazilianMobilePhone.parse(' () - '),
        rejected(ValidationReason.required),
      );
    });

    test('rejects the wrong number of digits', () {
      for (final input in ['43 9999-888', '43 99999-88889', '99999-8888']) {
        expect(
          BrazilianMobilePhone.parse(input),
          rejected(ValidationReason.invalidLength),
          reason: input,
        );
      }
    });

    test('rejects an area code that does not exist', () {
      for (final input in ['(20) 99999-8888', '(20) 3534-1234']) {
        expect(
          BrazilianMobilePhone.parse(input),
          rejected(ValidationReason.unknownAreaCode),
          reason: input,
        );
      }
    });

    test('rejects landlines', () {
      for (final input in ['(43) 3534-1234', '(43) 83534-1234']) {
        expect(
          BrazilianMobilePhone.parse(input),
          rejected(ValidationReason.notMobile),
          reason: input,
        );
      }
    });

    test('knows the 67 area codes in use', () {
      expect(BrazilianMobilePhone.areaCodes, hasLength(67));
      expect(BrazilianMobilePhone.areaCodes, contains('43'));
    });

    test('equality, hash code and a toString without the number', () {
      final phone = BrazilianMobilePhone.parse('43999998888').valueOrNull!;
      final same = BrazilianMobilePhone.parse('(43) 99999-8888').valueOrNull;

      expect(phone, same);
      expect(phone.hashCode, same.hashCode);
      expect(
        phone,
        isNot(BrazilianMobilePhone.parse('43999997777').valueOrNull),
      );
      expect(phone.toString(), 'BrazilianMobilePhone(***)');
    });
  });
}

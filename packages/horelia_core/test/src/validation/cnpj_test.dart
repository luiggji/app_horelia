import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  Result<Cnpj> rejected(ValidationReason reason) =>
      Failure(ValidationFailure(field: Cnpj.field, reason: reason));

  group('Cnpj', () {
    test('accepts a numeric CNPJ with or without formatting', () {
      for (final input in ['11.222.333/0001-81', '11222333000181']) {
        final cnpj = Cnpj.parse(input).valueOrNull;

        expect(cnpj?.value, '11222333000181', reason: input);
        expect(cnpj?.formatted, '11.222.333/0001-81', reason: input);
        expect(cnpj?.isAlphanumeric, isFalse, reason: input);
      }
    });

    test('accepts the alphanumeric CNPJ, in any letter case', () {
      // Example published by the Receita Federal for the new format.
      for (final input in ['12.ABC.345/01DE-35', '12.abc.345/01de-35']) {
        final cnpj = Cnpj.parse(input).valueOrNull;

        expect(cnpj?.value, '12ABC34501DE35', reason: input);
        expect(cnpj?.formatted, '12.ABC.345/01DE-35', reason: input);
        expect(cnpj?.isAlphanumeric, isTrue, reason: input);
      }
    });

    test('accepts check digits that come out as zero', () {
      expect(Cnpj.parse('10.000.008/0001-01').isSuccess, isTrue);
    });

    test('requires a number', () {
      expect(Cnpj.parse(' ../- '), rejected(ValidationReason.required));
    });

    test('rejects other symbols', () {
      expect(
        Cnpj.parse('11.222.333/0001-8@'),
        rejected(ValidationReason.invalidCharacters),
      );
    });

    test('rejects the wrong length', () {
      expect(
        Cnpj.parse('11.222.333/0001-8'),
        rejected(ValidationReason.invalidLength),
      );
    });

    test('rejects letters in the check digits', () {
      expect(
        Cnpj.parse('12.ABC.345/01DE-3A'),
        rejected(ValidationReason.invalidFormat),
      );
    });

    test('rejects wrong check digits and repeated characters', () {
      for (final input in [
        '11.222.333/0001-82',
        '11.222.333/0001-91',
        '00.000.000/0000-00',
        '12.ABC.345/01DE-36',
      ]) {
        expect(
          Cnpj.parse(input),
          rejected(ValidationReason.invalidCheckDigits),
          reason: input,
        );
      }
    });

    test('equality, hash code and a toString without the number', () {
      final cnpj = Cnpj.parse('11222333000181').valueOrNull!;

      expect(cnpj, Cnpj.parse('11.222.333/0001-81').valueOrNull);
      expect(
        cnpj.hashCode,
        Cnpj.parse('11.222.333/0001-81').valueOrNull.hashCode,
      );
      expect(cnpj, isNot(Cnpj.parse('12ABC34501DE35').valueOrNull));
      expect(cnpj.toString(), 'Cnpj(***)');
    });
  });
}

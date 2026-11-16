import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  Result<Cpf> rejected(ValidationReason reason) =>
      Failure(ValidationFailure(field: Cpf.field, reason: reason));

  group('Cpf', () {
    test('accepts a valid CPF with or without formatting', () {
      for (final input in [
        '529.982.247-25',
        '52998224725',
        ' 529 982 247 25',
      ]) {
        final cpf = Cpf.parse(input).valueOrNull;

        expect(cpf?.value, '52998224725', reason: input);
        expect(cpf?.formatted, '529.982.247-25', reason: input);
      }
    });

    test('accepts check digits that come out as zero', () {
      // Both digits use the rule "remainder 10 becomes 0".
      expect(Cpf.parse('100.000.001-08').isSuccess, isTrue);
      expect(Cpf.parse('100.000.028-10').isSuccess, isTrue);
    });

    test('requires a number', () {
      expect(Cpf.parse(' .. - '), rejected(ValidationReason.required));
    });

    test('rejects letters and symbols', () {
      expect(
        Cpf.parse('529.982.247-2a'),
        rejected(ValidationReason.invalidCharacters),
      );
    });

    test('rejects the wrong number of digits', () {
      expect(
        Cpf.parse('529.982.247-2'),
        rejected(ValidationReason.invalidLength),
      );
    });

    test('rejects wrong check digits and repeated digits', () {
      for (final input in [
        '529.982.247-15',
        '529.982.247-26',
        '111.111.111-11',
        '000.000.000-00',
      ]) {
        expect(
          Cpf.parse(input),
          rejected(ValidationReason.invalidCheckDigits),
          reason: input,
        );
      }
    });

    test('equality, hash code and a toString without the number', () {
      final cpf = Cpf.parse('52998224725').valueOrNull!;

      expect(cpf, Cpf.parse('529.982.247-25').valueOrNull);
      expect(cpf.hashCode, Cpf.parse('529.982.247-25').valueOrNull.hashCode);
      expect(cpf, isNot(Cpf.parse('100.000.001-08').valueOrNull));
      expect(cpf.toString(), 'Cpf(***)');
    });
  });
}

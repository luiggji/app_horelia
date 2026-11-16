import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  Result<PersonName> rejected(ValidationReason reason) =>
      Failure(ValidationFailure(field: PersonName.field, reason: reason));

  group('PersonName', () {
    test('accepts a full name and removes extra spaces', () {
      final name = PersonName.parse('  Ana   Souza ').valueOrNull!;

      expect(name.value, 'Ana Souza');
      expect(name.firstName, 'Ana');
    });

    test('accepts accents, apostrophes, hyphens and dots', () {
      for (final input in [
        "Maria José D'Ávila",
        'Ana-Clara Lima',
        'Joana d’Arc Santos',
        'Lúcia M. Prado',
        'Thaís Conceição',
      ]) {
        expect(PersonName.parse(input).isSuccess, isTrue, reason: input);
      }
    });

    test('requires a name', () {
      expect(PersonName.parse('   '), rejected(ValidationReason.required));
    });

    test('requires the full name', () {
      expect(
        PersonName.parse('Ana'),
        rejected(ValidationReason.fullNameRequired),
      );
    });

    test('rejects digits, symbols and words without letters', () {
      for (final input in ['Ana 2', 'Ana @Souza', 'Ana -', 'Ana_Souza Lima']) {
        expect(
          PersonName.parse(input),
          rejected(ValidationReason.invalidCharacters),
          reason: input,
        );
      }
    });

    test('rejects names longer than the limit', () {
      final long = 'Ana ${'a' * PersonName.maxLength}';

      expect(PersonName.parse(long), rejected(ValidationReason.tooLong));
    });

    test('equality, hash code and a toString without the name', () {
      final name = PersonName.parse('Ana Souza').valueOrNull!;

      expect(name, PersonName.parse('Ana  Souza').valueOrNull);
      expect(name.hashCode, PersonName.parse('Ana Souza').valueOrNull.hashCode);
      expect(name, isNot(PersonName.parse('Ana Lima').valueOrNull));
      expect(name.toString(), 'PersonName(***)');
    });
  });
}

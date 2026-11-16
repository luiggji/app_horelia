import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  Result<EmailAddress> rejected(ValidationReason reason) =>
      Failure(ValidationFailure(field: EmailAddress.field, reason: reason));

  group('EmailAddress', () {
    test('trims and lowercases a valid address', () {
      final email = EmailAddress.parse(' Ana.Souza+salao@Gmail.com ')
          .valueOrNull!;

      expect(email.value, 'ana.souza+salao@gmail.com');
      expect(email.domain, 'gmail.com');
    });

    test('accepts subdomains and long top-level names', () {
      for (final input in ['ana@mail.salao.com.br', 'ana@studio.beauty']) {
        expect(EmailAddress.parse(input).isSuccess, isTrue, reason: input);
      }
    });

    test('requires an address', () {
      expect(EmailAddress.parse('  '), rejected(ValidationReason.required));
    });

    test('rejects addresses with the wrong shape', () {
      for (final input in [
        'ana',
        'ana@',
        '@gmail.com',
        'ana@gmail',
        'ana@@gmail.com',
        'ana..souza@gmail.com',
        '.ana@gmail.com',
        'ana@-gmail.com',
        'ana souza@gmail.com',
        'ana@gmail.c',
      ]) {
        expect(
          EmailAddress.parse(input),
          rejected(ValidationReason.invalidFormat),
          reason: input,
        );
      }
    });

    test('rejects addresses longer than the limits', () {
      final longLocal = '${'a' * (EmailAddress.maxLocalLength + 1)}@gmail.com';
      final longTotal =
          'ana@${'b' * 60}.${'c' * 60}.${'d' * 60}.${'e' * 70}.com';

      expect(EmailAddress.parse(longLocal), rejected(ValidationReason.tooLong));
      expect(EmailAddress.parse(longTotal), rejected(ValidationReason.tooLong));
    });

    test('equality, hash code and a toString without the address', () {
      final email = EmailAddress.parse('ana@gmail.com').valueOrNull!;

      expect(email, EmailAddress.parse('ANA@gmail.com').valueOrNull);
      expect(
        email.hashCode,
        EmailAddress.parse('ana@gmail.com').valueOrNull.hashCode,
      );
      expect(email, isNot(EmailAddress.parse('bia@gmail.com').valueOrNull));
      expect(email.toString(), 'EmailAddress(***)');
    });
  });
}

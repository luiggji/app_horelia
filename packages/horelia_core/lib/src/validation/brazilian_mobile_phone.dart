import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:meta/meta.dart';

/// A Brazilian mobile number, as asked in the sign-up screen ("Celular com
/// WhatsApp").
///
/// Accepts any formatting, with or without the country code (`+55`) or the
/// long-distance `0`. The number must have an existing area code (DDD) and the
/// nine digits of a mobile line, starting with 9.
@immutable
final class BrazilianMobilePhone {
  const BrazilianMobilePhone._(this.areaCode, this.number);

  /// The field name used in [ValidationFailure].
  static const String field = 'phone';

  /// Every area code (DDD) in use in Brazil.
  static const Set<String> areaCodes = {
    '11', '12', '13', '14', '15', '16', '17', '18', '19', // SP
    '21', '22', '24', // RJ
    '27', '28', // ES
    '31', '32', '33', '34', '35', '37', '38', // MG
    '41', '42', '43', '44', '45', '46', // PR
    '47', '48', '49', // SC
    '51', '53', '54', '55', // RS
    '61', // DF
    '62', '64', // GO
    '63', // TO
    '65', '66', // MT
    '67', // MS
    '68', // AC
    '69', // RO
    '71', '73', '74', '75', '77', // BA
    '79', // SE
    '81', '87', // PE
    '82', // AL
    '83', // PB
    '84', // RN
    '85', '88', // CE
    '86', '89', // PI
    '91', '93', '94', // PA
    '92', '97', // AM
    '95', // RR
    '96', // AP
    '98', '99', // MA
  };

  static final RegExp _nonDigits = RegExp(r'\D');

  /// Validates [input] and returns the number without formatting.
  static Result<BrazilianMobilePhone> parse(String input) {
    var digits = input.replaceAll(_nonDigits, '');
    if (digits.isEmpty) return _reject(ValidationReason.required);

    if (digits.length >= 12 && digits.startsWith('55')) {
      digits = digits.substring(2);
    } else if (digits.length >= 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    if (digits.length != 10 && digits.length != 11) {
      return _reject(ValidationReason.invalidLength);
    }

    final areaCode = digits.substring(0, 2);
    if (!areaCodes.contains(areaCode)) {
      return _reject(ValidationReason.unknownAreaCode);
    }

    final number = digits.substring(2);
    if (number.length != 9 || !number.startsWith('9')) {
      return _reject(ValidationReason.notMobile);
    }

    return Success(BrazilianMobilePhone._(areaCode, number));
  }

  static Result<BrazilianMobilePhone> _reject(ValidationReason reason) =>
      Failure(ValidationFailure(field: field, reason: reason));

  /// The area code (DDD), such as `43`.
  final String areaCode;

  /// The nine digits after the area code.
  final String number;

  /// International format, as stored and sent to WhatsApp: `+5543999998888`.
  String get e164 => '+55$areaCode$number';

  /// Display format: `(43) 99999-8888`.
  String get formatted =>
      '($areaCode) ${number.substring(0, 5)}-${number.substring(5)}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrazilianMobilePhone &&
          other.areaCode == areaCode &&
          other.number == number;

  @override
  int get hashCode => Object.hash(areaCode, number);

  /// Hides the number, so it never reaches a log.
  @override
  String toString() => 'BrazilianMobilePhone(***)';
}

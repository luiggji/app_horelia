import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/mappers/mfa_mapper.dart';

void main() {
  group('refreshTokenOf', () {
    test('reads the refresh token of the session of second-step', () {
      expect(
        MfaMapper.refreshTokenOf({
          'session': {'access_token': 'a', 'refresh_token': 'r'},
        }),
        'r',
      );
    });

    test('anything else has no token', () {
      for (final data in <Object?>[
        null,
        'text',
        <String, Object?>{},
        {'session': null},
        {'session': 'r'},
        {
          'session': {'refresh_token': ''},
        },
        {
          'session': {'refresh_token': 42},
        },
      ]) {
        expect(MfaMapper.refreshTokenOf(data), isNull, reason: '$data');
      }
    });
  });
}

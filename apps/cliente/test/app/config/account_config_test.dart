import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/config/account_config.dart';

void main() {
  test('a build without the defines has everything null', () {
    final config = AccountConfig.fromEnvironment();

    expect(config.googleWebClientId, isNull);
    expect(config.googleIosClientId, isNull);
    expect(config.termsUrl, isNull);
    expect(config.privacyUrl, isNull);
    expect(config.googleEnabled, isFalse);
  });

  test('an empty or blank value becomes null', () {
    final config = AccountConfig.fromValues(
      googleWebClientId: '  ',
      termsUrl: ' ',
    );

    expect(config.googleWebClientId, isNull);
    expect(config.googleIosClientId, isNull);
    expect(config.termsUrl, isNull);
    expect(config.privacyUrl, isNull);
  });

  test('keeps the values, trimmed', () {
    final config = AccountConfig.fromValues(
      googleWebClientId: ' web.apps.googleusercontent.com ',
      googleIosClientId: 'ios.apps.googleusercontent.com',
      termsUrl: 'https://horelia.example/termos',
      privacyUrl: 'https://horelia.example/privacidade',
    );

    expect(config.googleWebClientId, 'web.apps.googleusercontent.com');
    expect(config.googleIosClientId, 'ios.apps.googleusercontent.com');
    expect(config.termsUrl, Uri.parse('https://horelia.example/termos'));
    expect(config.privacyUrl, Uri.parse('https://horelia.example/privacidade'));
    expect(config.googleEnabled, isTrue);
  });

  test('a legal address that is not https is dropped', () {
    final config = AccountConfig.fromValues(
      termsUrl: 'http://horelia.example/termos',
      privacyUrl: 'nada',
    );

    expect(config.termsUrl, isNull);
    expect(config.privacyUrl, isNull);
  });

  test('names the defines of the config file and never prints the ids', () {
    expect(AccountConfig.googleWebClientIdKey, 'GOOGLE_WEB_CLIENT_ID');
    expect(AccountConfig.googleIosClientIdKey, 'GOOGLE_IOS_CLIENT_ID');
    expect(AccountConfig.termsUrlKey, 'TERMS_URL');
    expect(AccountConfig.privacyUrlKey, 'PRIVACY_URL');
    final config = AccountConfig.fromValues(googleWebClientId: 'client-x');
    expect(config.toString(), isNot(contains('client-x')));
  });
}

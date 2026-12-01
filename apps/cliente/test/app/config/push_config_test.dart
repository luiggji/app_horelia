import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/config/push_config.dart';

void main() {
  PushConfig full({
    String apiKey = 'api-key',
    String appId = '1:2:android:3',
    String projectId = 'horelia-staging',
    String messagingSenderId = '1234',
  }) => PushConfig.fromValues(
    apiKey: apiKey,
    appId: appId,
    projectId: projectId,
    messagingSenderId: messagingSenderId,
  );

  test('the four keys turn push on', () {
    expect(full().enabled, isTrue);
  });

  test('any key empty or blank turns push off (FR-011)', () {
    expect(full(apiKey: '').enabled, isFalse);
    expect(full(appId: '  ').enabled, isFalse);
    expect(full(projectId: '').enabled, isFalse);
    expect(full(messagingSenderId: '').enabled, isFalse);
    expect(const PushConfig().enabled, isFalse);
  });

  test('a build without the defines has no push', () {
    expect(PushConfig.fromEnvironment().enabled, isFalse);
  });

  test('trims the values and never prints them', () {
    final config = full(apiKey: ' api-key ');
    expect(config.apiKey, 'api-key');
    expect(config.toString(), 'PushConfig(enabled: true)');
    expect(config.toString(), isNot(contains('api-key')));
  });
}

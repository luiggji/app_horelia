import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/push/data/services/system_settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(SystemSettingsService.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('asks MainActivity to open the notification settings', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });

    await const SystemSettingsService().openNotifications();

    expect(calls, ['openNotificationSettings']);
  });

  test('throws when the phone cannot open them', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'unavailable'),
    );

    await expectLater(
      const SystemSettingsService().openNotifications(),
      throwsA(isA<PlatformException>()),
    );
  });
}

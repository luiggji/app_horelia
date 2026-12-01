import 'package:flutter/services.dart';

/// Opens the notification settings of Horélia on Android, through the
/// channel `br.com.horelia/settings` of `MainActivity.kt` (research R11).
class SystemSettingsService {
  const SystemSettingsService({
    this._channel = const MethodChannel(channelName),
  });

  static const String channelName = 'br.com.horelia/settings';
  static const String openNotificationSettings = 'openNotificationSettings';

  final MethodChannel _channel;

  /// Throws when the phone cannot open them.
  Future<void> openNotifications() =>
      _channel.invokeMethod<void>(openNotificationSettings);
}

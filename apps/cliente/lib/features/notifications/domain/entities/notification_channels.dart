import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_channels.freezed.dart';

/// The channels the notifications go by today (spec 005, research R18). The
/// list of the app always; e-mail, WhatsApp and push only once Horélia turns
/// them on, so a screen never promises a channel that does not exist.
@freezed
abstract class NotificationChannels with _$NotificationChannels {
  const factory NotificationChannels({
    /// The list of notifications of the app (CLI-51).
    @Default(true) bool inApp,
    @Default(false) bool email,
    @Default(false) bool whatsapp,
    @Default(false) bool push,
  }) = _NotificationChannels;
}

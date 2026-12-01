import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Reads the channels she gets her notices by; [GetActiveChannels] in the
/// app, a fake in tests.
typedef ActiveChannels = Future<Result<NotificationChannels>> Function();

/// The channels the client really gets her notices by, now (FR-037), for
/// the texts of CLI-36, CLI-46 and CLI-62: the list of the app always; the
/// notification of the app when Horélia turned push on, she keeps it on in
/// her preferences and this phone allows it; e-mail when Horélia turned it
/// on and she keeps it on. WhatsApp is not a channel in this slice (Q5).
class GetActiveChannels {
  const GetActiveChannels(this._notifications, this._push);

  final NotificationsRepository _notifications;
  final PushRepository _push;

  Future<Result<NotificationChannels>> call() async {
    final (channels, preferences, permission) = await (
      _notifications.activeChannels(),
      _notifications.preferences(),
      _push.permission(),
    ).wait;
    if (channels case Failure(:final failure)) return Failure(failure);
    if (preferences case Failure(:final failure)) return Failure(failure);
    final on = channels.valueOrNull!;
    final chosen = preferences.valueOrNull!;
    return Success(
      combine(on, chosen, permission.valueOrNull ?? PushPermission.unsupported),
    );
  }

  /// The channels she gets by, from the channels Horélia turned [on], what
  /// she [chosen] and the [permission] of this phone.
  static NotificationChannels combine(
    NotificationChannels on,
    NotificationPreferences chosen,
    PushPermission permission,
  ) => NotificationChannels(
    push: on.push && chosen.push && permission == PushPermission.granted,
    email: on.email && chosen.email,
  );
}

import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

/// The client's notifications and what she chose to receive (spec 002,
/// contracts/repositories.md). A guest gets `UnauthenticatedFailure`.
abstract interface class NotificationsRepository {
  /// The notifications, newest first.
  Future<Result<List<NotificationItem>>> list();

  /// Marks one notification as read.
  Future<Result<void>> markRead(String id);

  /// Marks every notification as read.
  Future<Result<void>> markAllRead();

  /// How many notifications were not read yet, now and at every change, for
  /// the dot on the bell.
  Stream<int> watchUnreadCount();

  /// What she chose to receive.
  Future<Result<NotificationPreferences>> preferences();

  /// Saves what she chose and answers what was saved.
  Future<Result<NotificationPreferences>> savePreferences(
    NotificationPreferences preferences,
  );
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_core/horelia_core.dart';

part 'notifications_state.freezed.dart';

@freezed
sealed class NotificationsState with _$NotificationsState {
  /// Before the first load.
  const factory NotificationsState.initial() = NotificationsInitial;

  /// Loading the notifications.
  const factory NotificationsState.loading() = NotificationsLoading;

  /// The notifications, newest first.
  const factory NotificationsState.success(
    List<NotificationItem> items, {

    /// The notification whose time is being read for "Quero a vaga".
    String? openingId,

    /// The time of the last "Quero a vaga" is no longer hers (CLI-51).
    @Default(false) bool offerExpired,

    /// Why the last "Quero a vaga" did not open.
    AppFailure? offerFailure,
  }) = NotificationsSuccess;

  /// No notification yet.
  const factory NotificationsState.empty() = NotificationsEmpty;

  /// A guest: notifications come with an account.
  const factory NotificationsState.guest() = NotificationsGuest;

  /// The notifications could not load.
  const factory NotificationsState.failure(AppFailure failure) =
      NotificationsFailure;

  const NotificationsState._();

  /// Whether something on screen was not read yet.
  bool get hasUnread => switch (this) {
    NotificationsSuccess(:final items) => items.any((item) => !item.read),
    _ => false,
  };
}

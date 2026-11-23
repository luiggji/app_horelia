import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Notificações (CLI-51).
class NotificationsViewModel extends Cubit<NotificationsState> {
  NotificationsViewModel(this._notifications)
    : super(const NotificationsState.initial());

  final NotificationsRepository _notifications;

  /// Loads the notifications, also to try again.
  Future<void> load() async {
    emit(const NotificationsState.loading());
    final result = await _notifications.list();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) when value.isEmpty =>
        const NotificationsState.empty(),
      Success(:final value) => NotificationsState.success(value),
      Failure(failure: UnauthenticatedFailure()) =>
        const NotificationsState.guest(),
      Failure(:final failure) => NotificationsState.failure(failure),
    });
  }

  /// Marks one notification as read, when she opens or answers it. The dot
  /// leaves at once and comes back if it could not be saved.
  Future<void> markRead(String id) =>
      _markRead((item) => item.id == id, () => _notifications.markRead(id));

  /// "Marcar como lidas": every notification at once.
  Future<void> markAllRead() =>
      _markRead((_) => true, _notifications.markAllRead);

  Future<void> _markRead(
    bool Function(NotificationItem item) chosen,
    Future<Result<void>> Function() save,
  ) async {
    final before = state;
    if (before is! NotificationsSuccess) return;
    final unread = {
      for (final item in before.items)
        if (!item.read && chosen(item)) item.id,
    };
    if (unread.isEmpty) return;
    emit(_marked(before, unread, read: true));
    final result = await save();
    if (isClosed || result is Success) return;
    if (state case final NotificationsSuccess current) {
      emit(_marked(current, unread, read: false));
    }
  }

  NotificationsState _marked(
    NotificationsSuccess shown,
    Set<String> ids, {
    required bool read,
  }) => NotificationsState.success([
    for (final item in shown.items)
      if (ids.contains(item.id)) item.copyWith(read: read) else item,
  ]);
}

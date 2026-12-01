import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Notificações (CLI-51). The list loads again, without the loading state,
/// when the count of unread ones changes: a new notification, or one read
/// on another screen (spec 005, live signals).
class NotificationsViewModel extends Cubit<NotificationsState> {
  NotificationsViewModel(this._notifications)
    : super(const NotificationsState.initial());

  final NotificationsRepository _notifications;
  StreamSubscription<int>? _changes;
  int? _unread;

  @override
  Future<void> close() async {
    await _changes?.cancel();
    await super.close();
  }

  void _follow() {
    _changes ??= _notifications.watchUnreadCount().listen((count) {
      final before = _unread;
      _unread = count;
      if (before != null && before != count) unawaited(_refresh());
    });
  }

  /// The list as it is now, keeping what is on screen when it fails.
  Future<void> _refresh() async {
    final before = state;
    if (before is! NotificationsSuccess && before is! NotificationsEmpty) {
      return;
    }
    final result = await _notifications.list();
    if (isClosed) return;
    final current = state;
    if (current is! NotificationsSuccess && current is! NotificationsEmpty) {
      return;
    }
    if (result case Success(:final value)) {
      emit(switch (current) {
        _ when value.isEmpty => const NotificationsState.empty(),
        NotificationsSuccess() => current.copyWith(items: value),
        _ => NotificationsState.success(value),
      });
    }
  }

  /// Loads the notifications, also to try again.
  Future<void> load() async {
    _follow();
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

  /// "Quero a vaga" on [item]: the time that opened, to open the booking on
  /// its day. Null when there is nothing to open, with the reason on the
  /// state (the time is no longer hers, or it did not load), and while
  /// another one is on its way (flow rule 13).
  Future<WaitlistOfferOpen?> takeOffer(NotificationItem item) async {
    final before = state;
    if (isClosed || before is! NotificationsSuccess) return null;
    if (before.openingId != null) return null;
    emit(
      before.copyWith(
        openingId: item.id,
        offerExpired: false,
        offerFailure: null,
      ),
    );
    final result = await _notifications.waitlistOffer(item.id);
    if (isClosed) return null;
    final current = state;
    if (current is! NotificationsSuccess) return null;
    final idle = current.copyWith(openingId: null);
    switch (result) {
      case Success(value: final WaitlistOfferOpen offer):
        emit(idle);
        return offer;
      // Over, left, taken, or not hers: the same clear state (rule 15).
      case Success(value: WaitlistOfferExpired()) ||
          Failure(failure: NotFoundFailure()):
        emit(idle.copyWith(offerExpired: true));
        return null;
      case Failure(:final failure):
        emit(idle.copyWith(offerFailure: failure));
        return null;
    }
  }

  /// "Quero a vaga" of the notice [id], from a tap on its notification
  /// (spec 006): one that is not on the list (gone after 90 days, or not
  /// hers) is no longer hers, as on the list (flow rule 15).
  Future<WaitlistOfferOpen?> takeOfferById(String id) async {
    final current = state;
    if (current is NotificationsEmpty) {
      emit(
        const NotificationsState.success(
          <NotificationItem>[],
          offerExpired: true,
        ),
      );
      return null;
    }
    if (current is! NotificationsSuccess) return null;
    final item = current.items.where((item) => item.id == id).firstOrNull;
    if (item == null ||
        item.kind != NotificationKind.waitlistOpening ||
        !item.hasOffer) {
      emit(current.copyWith(offerExpired: true));
      return null;
    }
    return await takeOffer(item);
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
  }) => shown.copyWith(
    items: [
      for (final item in shown.items)
        if (ids.contains(item.id)) item.copyWith(read: read) else item,
    ],
  );
}

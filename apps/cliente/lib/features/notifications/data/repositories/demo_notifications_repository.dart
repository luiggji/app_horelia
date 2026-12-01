import 'dart:async';

import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_notifications.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [NotificationsRepository] of the demonstration: the notifications of
/// CLI-51, with what was read and what she chose to receive kept in memory.
/// Only with an account.
class DemoNotificationsRepository implements NotificationsRepository {
  DemoNotificationsRepository(this._demo);

  final DemoController _demo;
  final StreamController<int> _unread = StreamController<int>.broadcast();

  DemoNotificationsMemory get _memory =>
      _demo.memory(DemoNotificationsMemory.new);

  bool get _signedIn => _demo.session.value == DemoSession.signedIn;

  List<NotificationItem> get _all =>
      DemoNotifications.all(_demo.clock.nowUtc(), read: _memory.readIds);

  int get _unreadCount =>
      _signedIn ? _all.where((item) => !item.read).length : 0;

  /// Keeps [answer] for an account; a guest gets the sign-in failure.
  Result<T> _withAccount<T>(Result<T> answer) =>
      answer is Success<T> && !_signedIn
      ? const Failure(UnauthenticatedFailure())
      : answer;

  @override
  Future<Result<List<NotificationItem>>> list() async =>
      _withAccount(await _demo.respondList(() => _all));

  @override
  Future<Result<void>> markRead(String id) => _read({id});

  @override
  Future<Result<void>> markAllRead() =>
      _read({for (final item in _all) item.id});

  Future<Result<void>> _read(Set<String> ids) async {
    final answer = _withAccount<void>(await _demo.respond(() {}));
    if (answer is Success) {
      _memory.readIds.addAll(ids);
      _unread.add(_unreadCount);
    }
    return answer;
  }

  @override
  Stream<int> watchUnreadCount() async* {
    yield _unreadCount;
    yield* _unread.stream;
  }

  @override
  Future<Result<NotificationPreferences>> preferences() async =>
      _withAccount(await _demo.respond(() => _memory.preferences));

  @override
  Future<Result<NotificationPreferences>> setPreference(
    PreferenceKey key, {
    required bool value,
  }) => _save(_memory.preferences.withValue(key, value: value));

  @override
  Future<Result<NotificationPreferences>> saveReminderLead(ReminderLead lead) =>
      _save(_memory.preferences.copyWith(reminderLead: lead));

  Future<Result<NotificationPreferences>> _save(
    NotificationPreferences preferences,
  ) async {
    final answer = _withAccount(await _demo.respond(() => preferences));
    if (answer is Success) _memory.preferences = preferences;
    return answer;
  }

  /// The channels of the demonstration: the notification of the app.
  @override
  Future<Result<NotificationChannels>> activeChannels() async => _withAccount(
    await _demo.respond(() => const NotificationChannels(push: true)),
  );

  /// The demonstration keeps no waitlist offer to read: "Quero a vaga"
  /// opens the place, as in spec 002.
  @override
  Future<Result<WaitlistOffer>> waitlistOffer(String notificationId) async =>
      const Failure(NotFoundFailure());

  /// Ends the stream of the unread count, with the app.
  Future<void> dispose() => _unread.close();
}

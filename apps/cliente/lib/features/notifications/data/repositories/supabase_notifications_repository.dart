import 'dart:async';

import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/booking/data/services/account_signals.dart';
import 'package:horelia_cliente/features/notifications/data/mappers/notification_mapper.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_cliente/features/notifications/data/services/notifications_service.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Listens to the live signals of a private topic (`HoreliaRealtime.watch`).
typedef NotificationSignals = Stream<void> Function(String topic);

/// [NotificationsRepository] on the database (spec 005,
/// contracts/rpc-cliente.md, "Avisos e preferência"). The texts come from
/// the server (research R17). The dot on the bell is the count of the
/// database, read again on the live signal of the account, when the app
/// comes back to the foreground and after she reads something here.
class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseNotificationsRepository(
    this._service, {
    required this._signals,
    required this._resumes,
    this._accountChanges = noAccountChanges,
  });

  final NotificationsService _service;
  final NotificationSignals _signals;
  final Stream<void> Function() _resumes;

  /// Says the session may have changed, so the topic follows the account.
  final Stream<void> Function() _accountChanges;
  final StreamController<void> _reads = StreamController<void>.broadcast();

  /// Releases the signals of what was read here.
  Future<void> dispose() => _reads.close();

  @override
  Future<Result<List<NotificationItem>>> list() => _signedIn(
    () => guardAgenda(
      () async => NotificationMapper.toItems(
        NotificationDto.readList(await _service.list()),
      ),
    ),
  );

  @override
  Future<Result<void>> markRead(String id) =>
      _read(() => _service.markRead(id));

  @override
  Future<Result<void>> markAllRead() => _read(_service.markAllRead);

  Future<Result<void>> _read(Future<Object?> Function() call) =>
      _signedIn(() async {
        final result = await guardAgenda(call);
        if (result is Success) _reads.add(null);
        return result.map((_) {});
      });

  /// Zero for a guest; the count of the database for an account, now and
  /// at every signal. A count that does not load keeps the last one.
  @override
  Stream<int> watchUnreadCount() {
    final subscriptions = <StreamSubscription<void>>[];
    late final StreamController<int> controller;
    var generation = 0;
    Future<void> fetch() async {
      final mine = ++generation;
      if (_service.accountId == null) {
        controller.add(0);
        return;
      }
      final result = await guardAgenda(_service.unreadCount);
      if (mine != generation || controller.isClosed) return;
      if (result case Success(:final value)) {
        final count = value is num ? value.toInt() : 0;
        controller.add(count < 0 ? 0 : count);
      }
    }

    controller = StreamController<int>(
      onListen: () {
        void again(void _) => unawaited(fetch());
        subscriptions
          ..add(_reads.stream.listen(again))
          ..add(_resumes().listen(again))
          ..add(
            accountSignals(
              accountId: () => _service.accountId,
              signals: _signals,
              accountChanges: _accountChanges,
            ).listen(again),
          );
        unawaited(fetch());
      },
      onCancel: () async {
        generation++;
        final active = [...subscriptions];
        subscriptions.clear();
        await Future.wait([for (final item in active) item.cancel()]);
      },
    );
    return controller.stream;
  }

  @override
  Future<Result<NotificationPreferences>> preferences() => _signedIn(
    () => guardAgenda(
      () async =>
          NotificationMapper.toPreferences(await _service.preferences()),
    ),
  );

  @override
  Future<Result<NotificationPreferences>> setPreference(
    PreferenceKey key, {
    required bool value,
  }) => _signedIn(
    () => guardAgenda(
      () async => NotificationMapper.toPreferences(
        await _service.setPreference(
          NotificationMapper.preferenceKey(key),
          value: value,
        ),
      ),
    ),
  );

  /// `save_notification_preferences` answers only the lead (spec 005), so
  /// the rest is read again after it.
  @override
  Future<Result<NotificationPreferences>> saveReminderLead(ReminderLead lead) =>
      _signedIn(
        () => guardAgenda(() async {
          await _service.savePreferences(
            AppointmentMapper.reminderLeadParam(lead),
          );
          return NotificationMapper.toPreferences(await _service.preferences());
        }),
      );

  @override
  Future<Result<NotificationChannels>> activeChannels() => _signedIn(
    () => guardAgenda(
      () async => NotificationMapper.toChannels(await _service.channels()),
    ),
  );

  @override
  Future<Result<WaitlistOffer>> waitlistOffer(String notificationId) =>
      _signedIn(
        () => guardAgenda(
          () async => NotificationMapper.toOffer(
            WaitlistOfferDto.read(await _service.waitlistOffer(notificationId)),
          ),
        ),
      );

  Future<Result<T>> _signedIn<T>(Future<Result<T>> Function() body) async {
    if (_service.accountId == null) {
      return const Failure(UnauthenticatedFailure());
    }
    return await body();
  }
}

import 'package:horelia_cliente/features/push/data/mappers/push_message_mapper.dart';
import 'package:horelia_cliente/features/push/data/models/push_message_dto.dart';
import 'package:horelia_cliente/features/push/data/push_text.dart';
import 'package:horelia_cliente/features/push/data/services/local_notifications_service.dart';
import 'package:horelia_cliente/features/push/data/services/push_device_store.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';
import 'package:horelia_core/horelia_core.dart';

/// What happened to a message that arrived.
enum PushOutcome {
  /// Shown in the tray.
  shown,

  /// Of another version, of a kind the app does not show, or incomplete.
  unreadable,

  /// Of another account, or with no account on this phone (FR-021).
  otherAccount,

  /// Its time already started, or its day is over (FR-004).
  expired,
}

/// Turns a message of the push service into a notification of the phone
/// (spec 006, contracts/app.md, "Mostrar a notificação"). The same code
/// runs with the app open (`onMessage`) and in the background (the
/// top-level handler, wired with the packages in T044). Nothing of the
/// message goes to the logs (FR-045).
class PushMessageHandler {
  const PushMessageHandler({
    required this._store,
    required this._notifications,
    required this._text,
    required this._clock,
  });

  final PushDeviceStore _store;
  final LocalNotificationsService _notifications;
  final PushText _text;
  final Clock _clock;

  Future<PushOutcome> handle(Map<String, Object?> data) async {
    final message = PushMessageMapper.toMessage(PushMessageDto.read(data));
    if (message == null) return PushOutcome.unreadable;
    final kept = await _store.deviceId();
    if (kept == null || kept != message.deviceId) {
      return PushOutcome.otherAccount;
    }
    final left = message.expiresAt.difference(_clock.nowUtc());
    if (left <= Duration.zero) return PushOutcome.expired;
    final texts = _text.of(message);
    await _notifications.show(
      displayOf(message, title: texts.title, body: texts.body, left: left),
    );
    return PushOutcome.shown;
  }

  /// The notification of [message]. A notice about an appointment is known
  /// in the tray by the appointment, so the cancellation takes the place of
  /// its reminder (P2); an open time, by its notice. Both go away when
  /// [left] is over (P3).
  static PushDisplay displayOf(
    PushMessage message, {
    required String title,
    required String body,
    required Duration left,
  }) {
    final about = message.kind.isAboutAppointment
        ? 'appointment:${message.appointmentId}'
        : 'notification:${message.notificationId}';
    return (
      id: stableId(about),
      tag: about,
      category: message.kind == PushKind.waitlistOpening
          ? PushCategory.waitlist
          : PushCategory.appointments,
      title: title,
      body: body,
      timeoutAfter: left,
      payload: {
        'notification_id': message.notificationId,
        'kind': PushMessageMapper.kindName(message.kind),
        'device_id': message.deviceId,
        'appointment_id': ?message.appointmentId,
        'merge_request_id': ?message.mergeRequestId,
      },
    );
  }

  /// A positive 31-bit number for [text], the same on every run (FNV-1a):
  /// the id of a notification must not change between the background and
  /// the app.
  static int stableId(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}

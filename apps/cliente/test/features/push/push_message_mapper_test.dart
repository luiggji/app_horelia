import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/push/data/mappers/push_message_mapper.dart';
import 'package:horelia_cliente/features/push/data/models/push_message_dto.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';

/// The message of the contract (contracts/envio-push-e-sentry.md).
Map<String, Object?> reminderData({Map<String, Object?> more = const {}}) => {
  'v': '1',
  'notification_id': 'n-1',
  'kind': 'appointment_reminder',
  'device_id': 'd-1',
  'establishment_name': 'Studio Bela Flor',
  'timezone': 'America/Sao_Paulo',
  'starts_at': '2026-12-05T12:00:00Z',
  'appointment_id': 'a-1',
  'ask_attendance': '1',
  'expires_at': '2026-12-05T12:00:00Z',
  ...more,
};

Map<String, Object?> waitlistData({Map<String, Object?> more = const {}}) => {
  'v': '1',
  'notification_id': 'n-2',
  'kind': 'waitlist_opening',
  'device_id': 'd-1',
  'establishment_name': 'Studio Bela Flor',
  'timezone': 'America/Sao_Paulo',
  'local_date': '2026-12-05',
  'period_label': 'de manhã',
  'expires_at': '2026-12-06T03:00:00Z',
  ...more,
};

/// The invitation to review (spec 007, avisos.md): no time, no service.
Map<String, Object?> reviewData({Map<String, Object?> more = const {}}) => {
  'v': '1',
  'notification_id': 'n-3',
  'kind': 'review_invitation',
  'device_id': 'd-1',
  'establishment_name': 'Studio Bela Flor',
  'timezone': 'America/Sao_Paulo',
  'appointment_id': 'a-1',
  'expires_at': '2026-12-30T03:00:00Z',
  ...more,
};

PushMessage? read(Map<String, Object?> data) =>
    PushMessageMapper.toMessage(PushMessageDto.read(data));

void main() {
  group('PushMessageMapper', () {
    test('reads the reminder of the contract', () {
      expect(
        read(reminderData()),
        PushMessage(
          notificationId: 'n-1',
          kind: PushKind.appointmentReminder,
          deviceId: 'd-1',
          establishmentName: 'Studio Bela Flor',
          timezone: 'America/Sao_Paulo',
          expiresAt: DateTime.utc(2026, 12, 5, 12),
          startsAt: DateTime.utc(2026, 12, 5, 12),
          appointmentId: 'a-1',
          askAttendance: true,
        ),
      );
    });

    test('reads the invitation to review, by its appointment', () {
      expect(
        read(reviewData()),
        PushMessage(
          notificationId: 'n-3',
          kind: PushKind.reviewInvitation,
          deviceId: 'd-1',
          establishmentName: 'Studio Bela Flor',
          timezone: 'America/Sao_Paulo',
          expiresAt: DateTime.utc(2026, 12, 30, 3),
          appointmentId: 'a-1',
        ),
      );
      expect(read(reviewData(more: {'appointment_id': null})), isNull);
      expect(
        PushMessageMapper.kindName(PushKind.reviewInvitation),
        'review_invitation',
      );
    });

    test('reads the cancellation without "Você vem?"', () {
      final message = read(
        reminderData(
          more: {
            'kind': 'appointment_cancelled_by_establishment',
            'ask_attendance': null,
          },
        ),
      );
      expect(message?.kind, PushKind.appointmentCancelled);
      expect(message?.askAttendance, isFalse);
    });

    test('reads the open time of the waiting list', () {
      final message = read(waitlistData());
      expect(message?.kind, PushKind.waitlistOpening);
      expect(message?.localDate, (year: 2026, month: 12, day: 5));
      expect(message?.periodLabel, 'de manhã');
      expect(message?.appointmentId, isNull);
    });

    test('drops another version and an unknown kind', () {
      expect(read(reminderData(more: {'v': '2'})), isNull);
      expect(read(reminderData(more: {'v': null})), isNull);
      expect(read(reminderData(more: {'kind': 'review_request'})), isNull);
      expect(
        read(reminderData(more: {'kind': 'appointment_confirmed'})),
        isNull,
      );
    });

    test('drops a message with a field missing or wrong', () {
      for (final key in [
        'notification_id',
        'device_id',
        'establishment_name',
        'timezone',
        'expires_at',
        'starts_at',
        'appointment_id',
      ]) {
        expect(read(reminderData(more: {key: null})), isNull, reason: key);
        expect(read(reminderData(more: {key: '  '})), isNull, reason: key);
      }
      expect(read(reminderData(more: {'timezone': 'Mars/Base'})), isNull);
      expect(read(waitlistData(more: {'local_date': null})), isNull);
      expect(read(waitlistData(more: {'local_date': '2026-02-30'})), isNull);
      expect(read(waitlistData(more: {'local_date': '5/12'})), isNull);
      expect(read(waitlistData(more: {'period_label': null})), isNull);
    });

    test('drops an instant with no zone (FR-028)', () {
      expect(
        read(reminderData(more: {'starts_at': '2026-12-05T09:00:00'})),
        isNull,
      );
      expect(
        read(reminderData(more: {'expires_at': '2026-12-05T09:00:00'})),
        isNull,
      );
      expect(
        read(reminderData(more: {'starts_at': '2026-12-05T09:00:00-03:00'})),
        isNotNull,
      );
    });

    test('names each kind as the database does', () {
      for (final kind in PushKind.values) {
        expect(
          PushMessageMapper.kindOf(PushMessageMapper.kindName(kind)),
          kind,
        );
      }
    });
  });
}

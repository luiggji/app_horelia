import 'package:freezed_annotation/freezed_annotation.dart';

part 'push_message_dto.freezed.dart';

/// The `data` of a push (contracts/envio-push-e-sentry.md): every value is
/// text, as the push service requires, and an empty field does not come.
@freezed
abstract class PushMessageDto with _$PushMessageDto {
  const factory PushMessageDto({
    String? version,
    String? notificationId,
    String? kind,
    String? deviceId,
    String? establishmentName,
    String? timezone,
    String? startsAt,
    String? appointmentId,
    String? askAttendance,
    String? localDate,
    String? periodLabel,
    String? expiresAt,
    String? mergeRequestId,
  }) = _PushMessageDto;

  /// Reads the `data` map as the push service hands it.
  factory PushMessageDto.read(Map<String, Object?> data) {
    String? text(String key) => switch (data[key]) {
      final String value when value.trim().isNotEmpty => value.trim(),
      final num value => '$value',
      final bool value => '$value',
      _ => null,
    };
    return PushMessageDto(
      version: text('v'),
      notificationId: text('notification_id'),
      kind: text('kind'),
      deviceId: text('device_id'),
      establishmentName: text('establishment_name'),
      timezone: text('timezone'),
      startsAt: text('starts_at'),
      appointmentId: text('appointment_id'),
      askAttendance: text('ask_attendance'),
      localDate: text('local_date'),
      periodLabel: text('period_label'),
      expiresAt: text('expires_at'),
      mergeRequestId: text('merge_request_id'),
    );
  }
}

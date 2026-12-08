import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';

part 'merge_request_dto.freezed.dart';

/// The answer of `get_merge_request` (spec 008, contracts/rpc-cliente.md):
/// `{ id, state, establishment: { id, name, logo_path, district, city,
/// address_line, initials, accent_color }, completed_count, upcoming_count,
/// expires_at, answered_at, timezone }`. The last three keys of the
/// establishment came later (CLI-47): an older answer may not bring them.
@freezed
abstract class MergeRequestDto with _$MergeRequestDto {
  const factory MergeRequestDto({
    required String id,

    /// `pending`, `expired`, `accepted`, `declined` or `cancelled`.
    required String state,
    required String establishmentId,
    required String establishmentName,
    required int completedCount,
    required int upcomingCount,
    required DateTime expiresAt,

    /// The IANA zone of the salon.
    required String timezone,

    /// The path of the logo in the bucket of the catalog.
    String? logoPath,
    String? district,
    String? city,

    /// Street and number with the district ("Rua das Acácias, 120 ·
    /// Centro"); null for whoever goes to the client.
    String? addressLine,

    /// The initials of the salon.
    String? initials,

    /// The color of the salon, `#RRGGBB`.
    String? accentColor,

    /// When she answered; null while the request waits.
    DateTime? answeredAt,
  }) = _MergeRequestDto;

  factory MergeRequestDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'merge request');
    final establishment = JsonFields.object(
      json['establishment'],
      'establishment',
    );
    return MergeRequestDto(
      id: JsonFields.text(json, 'id'),
      state: JsonFields.text(json, 'state'),
      establishmentId: JsonFields.text(establishment, 'id'),
      establishmentName: JsonFields.text(establishment, 'name'),
      completedCount: JsonFields.optionalInteger(json, 'completed_count') ?? 0,
      upcomingCount: JsonFields.optionalInteger(json, 'upcoming_count') ?? 0,
      expiresAt: JsonFields.instant(json, 'expires_at'),
      timezone: JsonFields.text(json, 'timezone'),
      logoPath: JsonFields.optionalText(establishment, 'logo_path'),
      district: JsonFields.optionalText(establishment, 'district'),
      city: JsonFields.optionalText(establishment, 'city'),
      addressLine: JsonFields.optionalText(establishment, 'address_line'),
      initials: JsonFields.optionalText(establishment, 'initials'),
      accentColor: JsonFields.optionalText(establishment, 'accent_color'),
      answeredAt: JsonFields.optionalInstant(json, 'answered_at'),
    );
  }
}

/// The answer of `answer_merge_request`: `{ state, moved_appointments }`.
@freezed
abstract class MergeAnswerDto with _$MergeAnswerDto {
  const factory MergeAnswerDto({
    required String state,
    @Default(0) int movedAppointments,
  }) = _MergeAnswerDto;

  factory MergeAnswerDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'merge answer');
    return MergeAnswerDto(
      state: JsonFields.text(json, 'state'),
      movedAppointments:
          JsonFields.optionalInteger(json, 'moved_appointments') ?? 0,
    );
  }
}

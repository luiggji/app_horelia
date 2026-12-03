import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';

part 'merge_request_dto.freezed.dart';

/// The answer of `get_merge_request` (spec 008, contracts/rpc-cliente.md):
/// `{ id, state, establishment: { id, name }, completed_count,
/// upcoming_count, expires_at, timezone }`.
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

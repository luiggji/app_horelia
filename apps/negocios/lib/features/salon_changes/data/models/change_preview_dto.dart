import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'change_preview_dto.freezed.dart';

/// The raw answer of `preview_salon_change` (contracts/rpc.md, "A
/// prévia"), read field by field: a value of the wrong type reads as
/// missing. The mapper turns it into a `ChangePreview`.

@freezed
abstract class HourRangeDto with _$HourRangeDto {
  const factory HourRangeDto({int? weekday, String? startsAt, String? endsAt}) =
      _HourRangeDto;

  factory HourRangeDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final weekday = map['weekday'];
    return HourRangeDto(
      weekday: weekday is num ? weekday.toInt() : null,
      startsAt: JsonReader.string(map['starts_at']),
      endsAt: JsonReader.string(map['ends_at']),
    );
  }
}

@freezed
abstract class AffectedAppointmentDto with _$AffectedAppointmentDto {
  const factory AffectedAppointmentDto({
    String? appointmentId,
    DateTime? startsAt,
    DateTime? endsAt,
    String? clientLabel,
    String? staffMemberId,
    String? staffDisplayName,
    @Default([]) List<String> services,
  }) = _AffectedAppointmentDto;

  factory AffectedAppointmentDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return AffectedAppointmentDto(
      appointmentId: JsonReader.string(map['appointment_id']),
      startsAt: JsonReader.instant(map['starts_at']),
      endsAt: JsonReader.instant(map['ends_at']),
      clientLabel: JsonReader.string(map['client_label']),
      staffMemberId: JsonReader.string(map['staff_member_id']),
      staffDisplayName: JsonReader.string(map['staff_display_name']),
      services: JsonReader.strings(map['services']),
    );
  }
}

@freezed
abstract class ReleasedItemDto with _$ReleasedItemDto {
  const factory ReleasedItemDto({
    String? kind,
    DateTime? startsAt,
    DateTime? endsAt,
  }) = _ReleasedItemDto;

  factory ReleasedItemDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ReleasedItemDto(
      kind: JsonReader.string(map['kind']),
      startsAt: JsonReader.instant(map['starts_at']),
      endsAt: JsonReader.instant(map['ends_at']),
    );
  }
}

@freezed
abstract class ScheduleDiffDto with _$ScheduleDiffDto {
  const factory ScheduleDiffDto({
    String? staffMemberId,
    String? displayName,
    @Default([]) List<HourRangeDto> before,
    @Default([]) List<HourRangeDto> after,
  }) = _ScheduleDiffDto;

  factory ScheduleDiffDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ScheduleDiffDto(
      staffMemberId: JsonReader.string(map['staff_member_id']),
      displayName: JsonReader.string(map['display_name']),
      before: [
        for (final range in JsonReader.list(map['before']))
          HourRangeDto.fromJson(range),
      ],
      after: [
        for (final range in JsonReader.list(map['after']))
          HourRangeDto.fromJson(range),
      ],
    );
  }
}

@freezed
abstract class ChangePreviewDto with _$ChangePreviewDto {
  const factory ChangePreviewDto({
    String? kind,
    @Default(false) bool blocking,
    String? refusal,
    @Default(0) int appointmentsCount,
    @Default([]) List<AffectedAppointmentDto> appointments,
    @Default(0) int releasedTimeOff,
    @Default(0) int releasedBlocks,
    @Default([]) List<ReleasedItemDto> releasedItems,
    @Default([]) List<ScheduleDiffDto> schedules,
    @Default([]) List<({String? id, String? name})> servicesWithoutStaff,
  }) = _ChangePreviewDto;

  factory ChangePreviewDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final released = JsonReader.map(map['released']);
    return ChangePreviewDto(
      kind: JsonReader.string(map['kind']),
      blocking: JsonReader.boolean(map['blocking']),
      refusal: JsonReader.string(map['refusal']),
      appointmentsCount: JsonReader.integer(map['appointments_count']),
      appointments: [
        for (final item in JsonReader.list(map['appointments']))
          AffectedAppointmentDto.fromJson(item),
      ],
      releasedTimeOff: JsonReader.integer(released['time_off']),
      releasedBlocks: JsonReader.integer(released['blocks']),
      releasedItems: [
        for (final item in JsonReader.list(released['items']))
          ReleasedItemDto.fromJson(item),
      ],
      schedules: [
        for (final item in JsonReader.list(map['schedules']))
          ScheduleDiffDto.fromJson(item),
      ],
      servicesWithoutStaff: [
        for (final item in JsonReader.list(map['services_without_staff']))
          (
            id: JsonReader.string(JsonReader.map(item)['id']),
            name: JsonReader.string(JsonReader.map(item)['name']),
          ),
      ],
    );
  }
}

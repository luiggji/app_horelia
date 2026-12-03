import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'salon_schedule_dto.freezed.dart';

/// The raw answers of `get_salon_schedule` and `update_business_hours`
/// (contracts/rpc.md), read field by field: a value of the wrong type reads
/// as missing, so one odd row never breaks the screen.

int? _int(Object? value) => value is num ? value.toInt() : null;

@freezed
abstract class HourRangeDto with _$HourRangeDto {
  const factory HourRangeDto({int? weekday, String? startsAt, String? endsAt}) =
      _HourRangeDto;

  factory HourRangeDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return HourRangeDto(
      weekday: _int(map['weekday']),
      startsAt: JsonReader.string(map['starts_at']),
      endsAt: JsonReader.string(map['ends_at']),
    );
  }
}

List<HourRangeDto> _ranges(Object? value) => [
  for (final item in JsonReader.list(value)) HourRangeDto.fromJson(item),
];

@freezed
abstract class StaffScheduleDto with _$StaffScheduleDto {
  const factory StaffScheduleDto({
    String? staffMemberId,
    String? displayName,
    @Default(true) bool active,
    @Default([]) List<HourRangeDto> ranges,
  }) = _StaffScheduleDto;

  factory StaffScheduleDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return StaffScheduleDto(
      staffMemberId: JsonReader.string(map['staff_member_id']),
      displayName: JsonReader.string(map['display_name']),
      active: map['active'] != false,
      ranges: _ranges(map['ranges']),
    );
  }
}

@freezed
abstract class ClosureDto with _$ClosureDto {
  const factory ClosureDto({
    String? id,
    String? startsOn,
    String? endsOn,
    String? note,
  }) = _ClosureDto;

  factory ClosureDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ClosureDto(
      id: JsonReader.string(map['id']),
      startsOn: JsonReader.string(map['starts_on']),
      endsOn: JsonReader.string(map['ends_on']),
      note: JsonReader.string(map['note']),
    );
  }
}

@freezed
abstract class HolidayDto with _$HolidayDto {
  const factory HolidayDto({
    String? id,
    String? date,
    String? name,
    @Default(false) bool opens,
  }) = _HolidayDto;

  factory HolidayDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return HolidayDto(
      id: JsonReader.string(map['id']),
      date: JsonReader.string(map['date']),
      name: JsonReader.string(map['name']),
      opens: JsonReader.boolean(map['opens']),
    );
  }
}

@freezed
abstract class TimeOffDto with _$TimeOffDto {
  const factory TimeOffDto({
    String? id,
    String? staffMemberId,
    String? kind,
    DateTime? startsAt,
    DateTime? endsAt,
    @Default(false) bool allDay,
    String? reason,
    @Default(false) bool started,
  }) = _TimeOffDto;

  factory TimeOffDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return TimeOffDto(
      id: JsonReader.string(map['id']),
      staffMemberId: JsonReader.string(map['staff_member_id']),
      kind: JsonReader.string(map['kind']),
      startsAt: JsonReader.instant(map['starts_at']),
      endsAt: JsonReader.instant(map['ends_at']),
      allDay: JsonReader.boolean(map['all_day']),
      reason: JsonReader.string(map['reason']),
      started: JsonReader.boolean(map['started']),
    );
  }
}

@freezed
abstract class SalonScheduleDto with _$SalonScheduleDto {
  const factory SalonScheduleDto({
    String? timezone,
    @Default(false) bool canEdit,
    @Default(false) bool canManageTimeOff,
    @Default([]) List<HourRangeDto> businessHours,
    @Default([]) List<StaffScheduleDto> workSchedules,
    @Default([]) List<ClosureDto> closures,
    @Default([]) List<HolidayDto> holidays,
    @Default([]) List<TimeOffDto> timeOff,
  }) = _SalonScheduleDto;

  factory SalonScheduleDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return SalonScheduleDto(
      timezone: JsonReader.string(map['timezone']),
      canEdit: JsonReader.boolean(map['can_edit']),
      canManageTimeOff: JsonReader.boolean(map['can_manage_time_off']),
      businessHours: _ranges(map['business_hours']),
      workSchedules: [
        for (final item in JsonReader.list(map['work_schedules']))
          StaffScheduleDto.fromJson(item),
      ],
      closures: [
        for (final item in JsonReader.list(map['closures']))
          ClosureDto.fromJson(item),
      ],
      holidays: [
        for (final item in JsonReader.list(map['holidays']))
          HolidayDto.fromJson(item),
      ],
      timeOff: [
        for (final item in JsonReader.list(map['time_off']))
          TimeOffDto.fromJson(item),
      ],
    );
  }
}

/// A schedule cut by `update_business_hours`.
@freezed
abstract class TrimmedScheduleDto with _$TrimmedScheduleDto {
  const factory TrimmedScheduleDto({
    String? staffMemberId,
    String? displayName,
  }) = _TrimmedScheduleDto;

  factory TrimmedScheduleDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return TrimmedScheduleDto(
      staffMemberId: JsonReader.string(map['staff_member_id']),
      displayName: JsonReader.string(map['display_name']),
    );
  }

  /// The list `schedules_trimmed` of the answer.
  static List<TrimmedScheduleDto> listFrom(Object? json) => [
    for (final item in JsonReader.list(
      JsonReader.map(json)['schedules_trimmed'],
    ))
      TrimmedScheduleDto.fromJson(item),
  ];
}

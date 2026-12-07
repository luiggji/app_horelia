import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/schedule/data/models/salon_schedule_dto.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';

/// Between the schedule functions and the entities. Rows that cannot be
/// read are left out; the salon's zone falls back to São Paulo time.
abstract final class SalonScheduleMapper {
  static HourRange? range(HourRangeDto dto) {
    final weekday = dto.weekday;
    if (weekday == null || !Weekdays.isValid(weekday)) return null;
    final start = WallClockTime.parse(dto.startsAt ?? '').valueOrNull;
    // A range until midnight ends at "24:00".
    final end = WallClockTime.parseEnd(dto.endsAt ?? '').valueOrNull;
    if (start == null || end == null) return null;
    final range = WallClockRange.of(start, end).valueOrNull;
    return range == null ? null : HourRange(weekday: weekday, range: range);
  }

  static WeekHours week(List<HourRangeDto> ranges) =>
      WeekHours([for (final dto in ranges) ?range(dto)]);

  /// The wire name of [kind] (`public.time_off_kind`).
  static String kindCode(TimeOffKind kind) => switch (kind) {
    TimeOffKind.dayOff => 'day_off',
    TimeOffKind.vacation => 'vacation',
    TimeOffKind.block => 'block',
    TimeOffKind.other => 'other',
  };

  static TimeOffKind? _kind(String? code) => switch (code) {
    'day_off' => TimeOffKind.dayOff,
    'vacation' => TimeOffKind.vacation,
    'block' => TimeOffKind.block,
    'other' => TimeOffKind.other,
    _ => null,
  };

  static StaffSchedule? staff(StaffScheduleDto dto) {
    final id = dto.staffMemberId;
    final name = dto.displayName;
    if (id == null || name == null) return null;
    return StaffSchedule(
      staffMemberId: id,
      displayName: name,
      active: dto.active,
      week: week(dto.ranges),
    );
  }

  static Closure? closure(ClosureDto dto) {
    final id = dto.id;
    final startsOn = SalonDate.tryParse(dto.startsOn);
    final endsOn = SalonDate.tryParse(dto.endsOn);
    if (id == null || startsOn == null || endsOn == null) return null;
    final note = dto.note?.trim();
    return Closure(
      id: id,
      startsOn: startsOn,
      endsOn: endsOn,
      note: note == null || note.isEmpty ? null : note,
    );
  }

  static HolidayOpening? holiday(HolidayDto dto) {
    final id = dto.id;
    final date = SalonDate.tryParse(dto.date);
    final name = dto.name;
    if (id == null || date == null || name == null) return null;
    return HolidayOpening(id: id, date: date, name: name, opens: dto.opens);
  }

  static TimeOff? timeOff(TimeOffDto dto) {
    final id = dto.id;
    final staff = dto.staffMemberId;
    final kind = _kind(dto.kind);
    final startsAt = dto.startsAt;
    final endsAt = dto.endsAt;
    if (id == null ||
        staff == null ||
        kind == null ||
        startsAt == null ||
        endsAt == null) {
      return null;
    }
    final reason = dto.reason?.trim();
    return TimeOff(
      id: id,
      staffMemberId: staff,
      kind: kind,
      startsAt: startsAt,
      endsAt: endsAt,
      allDay: dto.allDay,
      reason: reason == null || reason.isEmpty ? null : reason,
      started: dto.started,
    );
  }

  static SalonSchedule schedule(SalonScheduleDto dto) => SalonSchedule(
    zone: dto.timezone == null
        ? EstablishmentTimeZone.saoPaulo
        : EstablishmentTimeZone.parse(dto.timezone!).valueOrNull ??
              EstablishmentTimeZone.saoPaulo,
    canEdit: dto.canEdit,
    canManageTimeOff: dto.canManageTimeOff,
    businessHours: week(dto.businessHours),
    staff: [for (final item in dto.workSchedules) ?staff(item)],
    closures: [for (final item in dto.closures) ?closure(item)],
    holidays: [for (final item in dto.holidays) ?holiday(item)],
    timeOff: [for (final item in dto.timeOff) ?timeOff(item)],
  );

  static List<TrimmedSchedule> trimmed(List<TrimmedScheduleDto> dtos) => [
    for (final dto in dtos)
      if (dto.staffMemberId != null && dto.displayName != null)
        TrimmedSchedule(
          staffMemberId: dto.staffMemberId!,
          displayName: dto.displayName!,
        ),
  ];

  /// The end `create_time_off` takes: for whole days, an instant inside
  /// the last day (the function keeps it to the midnight after); for
  /// hours, the end itself.
  static DateTime endParameter(TimeOffRequest request) => request.allDay
      ? request.endsAt.subtract(const Duration(minutes: 1))
      : request.endsAt;
}

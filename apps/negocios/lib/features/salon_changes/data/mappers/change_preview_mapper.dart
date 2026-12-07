import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/data/models/change_preview_dto.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';

/// Between the preview of the database and the entities: the change goes
/// as the `p_change` of `preview_salon_change`, the answer comes back as a
/// [ChangePreview]. Rows that cannot be read are left out.
abstract final class ChangePreviewMapper {
  /// The wire name of [kind].
  static String kindCode(ChangeKind kind) => switch (kind) {
    ChangeKind.serviceUpdate => 'service_update',
    ChangeKind.servicePause => 'service_pause',
    ChangeKind.serviceDelete => 'service_delete',
    ChangeKind.staffDeactivate => 'staff_deactivate',
    ChangeKind.staffServices => 'staff_services',
    ChangeKind.workSchedule => 'work_schedule',
    ChangeKind.businessHours => 'business_hours',
    ChangeKind.closure => 'closure',
    ChangeKind.holidayClose => 'holiday_close',
    ChangeKind.timeOff => 'time_off',
  };

  static ChangeKind? _kind(String? code) {
    for (final kind in ChangeKind.values) {
      if (kindCode(kind) == code) return kind;
    }
    return null;
  }

  /// `"2026-12-24"`.
  static String date(SalonDate date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// The week as `set_work_schedule` takes it.
  static List<Map<String, Object>> week(List<HourRange> week) => [
    for (final line in week)
      {
        'weekday': line.weekday,
        'starts_at': line.range.start.value,
        'ends_at': line.range.end.value,
      },
  ];

  static Map<String, Object> _item(ServiceItemChange item) => {
    'id': item.id,
    'price_cents': ?item.price?.cents,
    'duration_minutes': ?item.duration?.inMinutes,
  };

  /// The `p_change` of [change].
  static Map<String, Object> change(ScheduleChange change) => {
    'kind': kindCode(change.kind),
    ...switch (change) {
      ServiceUpdateChange() => {
        'service_id': change.serviceId,
        'price_cents': ?change.price?.cents,
        'duration_minutes': ?change.duration?.inMinutes,
        if (change.variants.isNotEmpty)
          'variants': [for (final item in change.variants) _item(item)],
        if (change.addons.isNotEmpty)
          'addons': [for (final item in change.addons) _item(item)],
      },
      ServicePauseChange(:final serviceId) ||
      ServiceDeleteChange(:final serviceId) => {'service_id': serviceId},
      StaffDeactivateChange(:final staffMemberId) => {
        'staff_member_id': staffMemberId,
      },
      StaffServicesChange() => {
        'staff_member_id': change.staffMemberId,
        'service_ids': change.serviceIds,
      },
      WorkScheduleChange() => {
        'staff_member_id': change.staffMemberId,
        'week': week(change.week),
      },
      BusinessHoursChange() => {'week': week(change.week)},
      ClosureChange() => {
        'starts_on': date(change.startsOn),
        'ends_on': date(change.endsOn),
      },
      HolidayCloseChange(:final holidayId) => {'holiday_id': holidayId},
      TimeOffChange() => {
        'staff_member_id': change.staffMemberId,
        'starts_at': change.startsAt.toUtc().toIso8601String(),
        'ends_at': change.endsAt.toUtc().toIso8601String(),
      },
    },
  };

  /// The line of hours [dto], or null when it cannot be read.
  static HourRange? hourRange(HourRangeDto dto) {
    final weekday = dto.weekday;
    final start = WallClockTime.parse(dto.startsAt ?? '').valueOrNull;
    // A range until midnight ends at "24:00".
    final end = WallClockTime.parseEnd(dto.endsAt ?? '').valueOrNull;
    if (weekday == null || !HourRange.isWeekday(weekday)) return null;
    if (start == null || end == null) return null;
    final range = WallClockRange.of(start, end).valueOrNull;
    return range == null ? null : HourRange(weekday: weekday, range: range);
  }

  static List<HourRange> _ranges(List<HourRangeDto> list) => [
    for (final dto in list) ?hourRange(dto),
  ];

  /// The preview of [dto]; [asked] is the kind of the change, used when the
  /// answer does not say it.
  static ChangePreview preview(ChangePreviewDto dto, ChangeKind asked) {
    final appointments = [
      for (final item in dto.appointments)
        if (item.appointmentId != null &&
            item.startsAt != null &&
            item.endsAt != null)
          AffectedAppointment(
            appointmentId: item.appointmentId!,
            startsAt: item.startsAt!,
            endsAt: item.endsAt!,
            clientLabel: item.clientLabel ?? '',
            staffMemberId: item.staffMemberId,
            staffDisplayName: item.staffDisplayName ?? '',
            services: item.services,
          ),
    ];
    return ChangePreview(
      kind: _kind(dto.kind) ?? asked,
      blocking: dto.blocking,
      refusal: dto.refusal,
      appointmentsCount: dto.appointmentsCount < appointments.length
          ? appointments.length
          : dto.appointmentsCount,
      appointments: appointments,
      released: ReleasedAgenda(
        timeOff: dto.releasedTimeOff,
        blocks: dto.releasedBlocks,
        items: [
          for (final item in dto.releasedItems)
            if (item.kind != null &&
                item.startsAt != null &&
                item.endsAt != null)
              ReleasedItem(
                kind: item.kind!,
                startsAt: item.startsAt!,
                endsAt: item.endsAt!,
              ),
        ],
      ),
      schedules: [
        for (final item in dto.schedules)
          if (item.staffMemberId != null)
            ScheduleDiff(
              staffMemberId: item.staffMemberId!,
              displayName: item.displayName ?? '',
              before: _ranges(item.before),
              after: _ranges(item.after),
            ),
      ],
      servicesWithoutStaff: [
        for (final item in dto.servicesWithoutStaff)
          if (item.id != null && item.name != null)
            ServiceRef(id: item.id!, name: item.name!),
      ],
    );
  }
}

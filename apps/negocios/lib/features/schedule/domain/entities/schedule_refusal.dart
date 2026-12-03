import 'dart:convert';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';

/// A professional and a day whose schedule would go beyond the hours of the
/// salon (the `detail` of `work_schedule_outside_business_hours`).
typedef OutsideDay = ({String staffMemberId, String displayName, int weekday});

/// Reads what a refusal of the schedule functions points at (`detail`).
abstract final class ScheduleRefusal {
  /// The day of `invalid_time_range` (`detail` = the weekday), or null.
  static int? weekday(AppFailure failure) {
    if (failure is! ConflictFailure ||
        failure.code != ConflictCodes.invalidTimeRange) {
      return null;
    }
    final day = int.tryParse(failure.detail?.trim() ?? '');
    return day != null && Weekdays.isValid(day) ? day : null;
  }

  /// The schedules of `work_schedule_outside_business_hours` (`detail` =
  /// a JSON list of `{staff_member_id, display_name, weekday}`), in the
  /// order the database sent; empty when there is none to read.
  static List<OutsideDay> outsideDays(AppFailure failure) {
    if (failure is! ConflictFailure ||
        failure.code != ConflictCodes.workScheduleOutsideBusinessHours) {
      return const [];
    }
    final detail = failure.detail;
    if (detail == null) return const [];
    Object? parsed;
    try {
      parsed = jsonDecode(detail);
    } on FormatException {
      return const [];
    }
    if (parsed is! List) return const [];
    return [
      for (final item in parsed)
        if (item is Map &&
            item['staff_member_id'] is String &&
            item['display_name'] is String &&
            item['weekday'] is int &&
            Weekdays.isValid(item['weekday'] as int))
          (
            staffMemberId: item['staff_member_id'] as String,
            displayName: item['display_name'] as String,
            weekday: item['weekday'] as int,
          ),
    ];
  }
}

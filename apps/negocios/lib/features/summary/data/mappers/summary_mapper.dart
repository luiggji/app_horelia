import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';

/// Reads `get_salon_summary` (spec 010, data-model, migration 7): `{plan:
/// {code, name, staff_limit, activated_at} | null, active_staff,
/// over_limit, trial: {days_left, ends_on, ending_soon, ended} | null,
/// metrics: {booked, completed, no_show, cancelled_by_client,
/// cancelled_late, cancelled_by_establishment, no_show_rate,
/// late_cancel_rate}}`.
abstract final class SummaryMapper {
  static SalonSummary fromJson(Object? json) {
    final map = _map(json);
    final plan = _map(map['plan']);
    final trial = _map(map['trial']);
    final metrics = _map(map['metrics']);
    final endsOn = _day(trial['ends_on']);
    return SalonSummary(
      plan: plan['name'] is String
          ? SummaryPlan(
              name: plan['name'] as String,
              staffLimit: _int(plan['staff_limit']),
              activatedAt: _instant(plan['activated_at']),
            )
          : null,
      trial: endsOn == null
          ? null
          : SummaryTrial(
              daysLeft: _int(trial['days_left']) ?? 0,
              endsOn: endsOn,
              endingSoon: trial['ending_soon'] == true,
              ended: trial['ended'] == true,
            ),
      activeStaff: _int(map['active_staff']) ?? 0,
      overLimit: map['over_limit'] == true,
      numbers: MonthNumbers(
        booked: _int(metrics['booked']) ?? 0,
        completed: _int(metrics['completed']) ?? 0,
        noShow: _int(metrics['no_show']) ?? 0,
        cancelledByClient: _int(metrics['cancelled_by_client']) ?? 0,
        cancelledLate: _int(metrics['cancelled_late']) ?? 0,
        cancelledBySalon: _int(metrics['cancelled_by_establishment']) ?? 0,
        noShowRate: _rate(metrics['no_show_rate']),
        lateCancelRate: _rate(metrics['late_cancel_rate']),
      ),
    );
  }

  static int? _int(Object? value) => switch (value) {
    final int number => number,
    final num number => number.round(),
    _ => null,
  };

  static double? _rate(Object? value) => switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };

  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  static DateTime? _day(Object? value) {
    if (value is! String) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(value);
    if (match == null) return null;
    return DateTime.utc(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};
}

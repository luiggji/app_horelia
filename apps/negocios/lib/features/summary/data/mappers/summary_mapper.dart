import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';

/// Reads `get_salon_summary` (spec 010, migration M7): `{plan: {code,
/// name, max_active_staff}, active_staff, over_limit, trial: {starts_on,
/// ends_on, days_left, ending_soon, ended, activated}, metrics: {booked,
/// completed, no_show, cancelled_by_client, cancelled_late,
/// cancelled_by_establishment, no_show_rate, late_cancel_rate}}`. The plan
/// counts only once Horélia activated it (`trial.activated`); until then
/// the summary shows the trial, with no limit of professionals.
abstract final class SummaryMapper {
  static SalonSummary fromJson(Object? json) {
    final map = _map(json);
    final plan = _map(map['plan']);
    final trial = _map(map['trial']);
    final metrics = _map(map['metrics']);
    final endsOn = _day(trial['ends_on']);
    final activated = trial.isEmpty || trial['activated'] == true;
    return SalonSummary(
      plan: activated && plan['name'] is String
          ? SummaryPlan(
              name: plan['name'] as String,
              staffLimit: _int(plan['max_active_staff']),
              activatedAt: _instant(plan['activated_at']),
            )
          : null,
      trial: endsOn == null || activated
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

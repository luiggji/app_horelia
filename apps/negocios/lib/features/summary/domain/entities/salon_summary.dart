import 'package:meta/meta.dart';

/// The plan activated by Horélia, or the trial (spec 010, FR-031, FR-032).
@immutable
class SummaryPlan {
  const SummaryPlan({required this.name, this.staffLimit, this.activatedAt});

  /// "Flor".
  final String name;

  /// Active professionals the plan takes; null with no limit (the trial
  /// and Jardim, answers of 07/12/2026).
  final int? staffLimit;
  final DateTime? activatedAt;

  @override
  bool operator ==(Object other) =>
      other is SummaryPlan &&
      other.name == name &&
      other.staffLimit == staffLimit &&
      other.activatedAt == activatedAt;

  @override
  int get hashCode => Object.hash(name, staffLimit, activatedAt);
}

/// The free trial of 30 days from the approval (FR-031, FR-033).
@immutable
class SummaryTrial {
  const SummaryTrial({
    required this.daysLeft,
    required this.endsOn,
    this.endingSoon = false,
    this.ended = false,
  });

  final int daysLeft;

  /// The last day, in the salon's calendar.
  final DateTime endsOn;

  /// 7 days or less.
  final bool endingSoon;
  final bool ended;

  @override
  bool operator ==(Object other) =>
      other is SummaryTrial &&
      other.daysLeft == daysLeft &&
      other.endsOn == endsOn &&
      other.endingSoon == endingSoon &&
      other.ended == ended;

  @override
  int get hashCode => Object.hash(daysLeft, endsOn, endingSoon, ended);
}

/// The numbers of a month in the salon's zone (`get_attendance_metrics`,
/// FR-034). A rate is null without any finished appointment ("ainda sem
/// atendimentos").
@immutable
class MonthNumbers {
  const MonthNumbers({
    this.booked = 0,
    this.completed = 0,
    this.noShow = 0,
    this.cancelledByClient = 0,
    this.cancelledLate = 0,
    this.cancelledBySalon = 0,
    this.noShowRate,
    this.lateCancelRate,
  });

  final int booked;
  final int completed;
  final int noShow;
  final int cancelledByClient;
  final int cancelledLate;
  final int cancelledBySalon;

  /// Between 0 and 1.
  final double? noShowRate;
  final double? lateCancelRate;

  @override
  bool operator ==(Object other) =>
      other is MonthNumbers &&
      other.booked == booked &&
      other.completed == completed &&
      other.noShow == noShow &&
      other.cancelledByClient == cancelledByClient &&
      other.cancelledLate == cancelledLate &&
      other.cancelledBySalon == cancelledBySalon &&
      other.noShowRate == noShowRate &&
      other.lateCancelRate == lateCancelRate;

  @override
  int get hashCode => Object.hash(
    booked,
    completed,
    noShow,
    cancelledByClient,
    cancelledLate,
    cancelledBySalon,
    noShowRate,
    lateCancelRate,
  );
}

/// The summary of the owner (`get_salon_summary`): the plan or the trial,
/// the active professionals and the numbers of the month. Never a price
/// nor a way to pay (FR-032).
@immutable
class SalonSummary {
  const SalonSummary({
    required this.activeStaff,
    required this.numbers,
    this.plan,
    this.trial,
    this.overLimit = false,
  });

  final SummaryPlan? plan;
  final SummaryTrial? trial;
  final int activeStaff;
  final bool overLimit;
  final MonthNumbers numbers;

  @override
  bool operator ==(Object other) =>
      other is SalonSummary &&
      other.plan == plan &&
      other.trial == trial &&
      other.activeStaff == activeStaff &&
      other.overLimit == overLimit &&
      other.numbers == numbers;

  @override
  int get hashCode => Object.hash(plan, trial, activeStaff, overLimit, numbers);
}

/// A month of the salon's calendar.
@immutable
class SummaryMonth implements Comparable<SummaryMonth> {
  const SummaryMonth(this.year, this.month);

  /// Reads `YYYY-MM`; null for anything else (rule 15: a bad month opens
  /// the current one).
  static SummaryMonth? tryParse(String? value) {
    if (value == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final month = int.parse(match.group(2)!);
    if (month < 1 || month > 12) return null;
    return SummaryMonth(int.parse(match.group(1)!), month);
  }

  final int year;
  final int month;

  SummaryMonth get previous =>
      month == 1 ? SummaryMonth(year - 1, 12) : SummaryMonth(year, month - 1);

  SummaryMonth get next =>
      month == 12 ? SummaryMonth(year + 1, 1) : SummaryMonth(year, month + 1);

  /// `YYYY-MM`.
  String toIso() => '$year-${'$month'.padLeft(2, '0')}';

  @override
  int compareTo(SummaryMonth other) =>
      year != other.year ? year - other.year : month - other.month;

  @override
  bool operator ==(Object other) =>
      other is SummaryMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}

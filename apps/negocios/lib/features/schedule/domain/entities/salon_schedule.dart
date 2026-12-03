import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:meta/meta.dart';

/// The work schedule of one professional (NGW-10, NGW-11).
@immutable
class StaffSchedule {
  const StaffSchedule({
    required this.staffMemberId,
    required this.displayName,
    required this.week,
    this.active = true,
  });

  final String staffMemberId;
  final String displayName;
  final bool active;
  final WeekHours week;
}

/// A closure of the salon (a recess, a holiday of the city), whole days of
/// its calendar (spec 004, FR-025).
@immutable
class Closure {
  const Closure({
    required this.id,
    required this.startsOn,
    required this.endsOn,
    this.note,
  });

  final String id;
  final SalonDate startsOn;

  /// The last day closed (included).
  final SalonDate endsOn;

  /// "Recesso de fim de ano".
  final String? note;

  /// A single day.
  bool get oneDay => startsOn == endsOn;
}

/// Whole days from [from] to [to] (negative when [to] is earlier).
int daysBetween(SalonDate from, SalonDate to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// The longest closure the database takes, in days after the first.
const int closureMaxDays = 365;

/// The longest note of a closure.
const int closureNoteMaxLength = 120;

/// What is wrong with a closure typed, before asking the database (which
/// decides: `invalid_closure_range`, `text_too_long`).
enum ClosureIssue { startMissing, endMissing, endBeforeStart, tooLong, note }

/// A closure as typed in "Lançar fechamento".
@immutable
class ClosureDraft {
  const ClosureDraft({this.startsOn, this.endsOn, this.note = ''});

  final SalonDate? startsOn;
  final SalonDate? endsOn;
  final String note;

  /// The issues, empty when the database may be asked.
  Set<ClosureIssue> issues() => {
    if (startsOn == null) ClosureIssue.startMissing,
    if (endsOn == null) ClosureIssue.endMissing,
    if (startsOn != null && endsOn != null && endsOn!.isBefore(startsOn!))
      ClosureIssue.endBeforeStart,
    if (startsOn != null &&
        endsOn != null &&
        daysBetween(startsOn!, endsOn!) > closureMaxDays)
      ClosureIssue.tooLong,
    if (note.trim().length > closureNoteMaxLength) ClosureIssue.note,
  };
}

/// A national holiday and the salon's choice to open on it (closed by
/// default, spec 004, Q6c).
@immutable
class HolidayOpening {
  const HolidayOpening({
    required this.id,
    required this.date,
    required this.name,
    required this.opens,
  });

  final String id;
  final SalonDate date;
  final String name;
  final bool opens;
}

/// A work schedule the database cut to fit the new hours (choice 3B).
@immutable
class TrimmedSchedule {
  const TrimmedSchedule({
    required this.staffMemberId,
    required this.displayName,
  });

  final String staffMemberId;
  final String displayName;
}

/// The hours, the schedules, the closures, the holidays and the time off of
/// a salon, as `get_salon_schedule` reads them in the salon's zone. What
/// each person may change comes from the database (FR-008).
@immutable
class SalonSchedule {
  const SalonSchedule({
    required this.zone,
    required this.businessHours,
    this.canEdit = false,
    this.canManageTimeOff = false,
    this.staff = const [],
    this.closures = const [],
    this.holidays = const [],
    this.timeOff = const [],
  });

  /// The salon's zone: every hour on screen is in it, written (R15).
  final EstablishmentTimeZone zone;

  /// Only the owner changes hours, closures and holidays (FR-005).
  final bool canEdit;

  /// The owner, the manager and the professional herself (FR-006, FR-007).
  final bool canManageTimeOff;
  final WeekHours businessHours;

  /// Every professional for the owner and the manager; only herself for a
  /// professional.
  final List<StaffSchedule> staff;

  /// Closures not over yet, by their first day.
  final List<Closure> closures;

  /// Holidays of this year and the next.
  final List<HolidayOpening> holidays;

  /// Time off ahead or under way, by its start.
  final List<TimeOff> timeOff;

  StaffSchedule? staffById(String id) {
    for (final member in staff) {
      if (member.staffMemberId == id) return member;
    }
    return null;
  }

  /// The professionals still active, those time off can be given to
  /// (FR-021).
  List<StaffSchedule> get activeStaff => [
    for (final member in staff)
      if (member.active) member,
  ];

  /// The holidays from [today] on (those already past are of no use to
  /// change).
  List<HolidayOpening> holidaysFrom(SalonDate today) => [
    for (final holiday in holidays)
      if (!holiday.date.isBefore(today)) holiday,
  ];

  /// The time off of [staffMemberId], or of everyone when null.
  List<TimeOff> timeOffOf(String? staffMemberId) => [
    for (final item in timeOff)
      if (staffMemberId == null || item.staffMemberId == staffMemberId) item,
  ];
}

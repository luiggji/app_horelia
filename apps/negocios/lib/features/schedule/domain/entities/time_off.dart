import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:meta/meta.dart';

/// The kinds of absence (`public.time_off_kind`, spec 004, FR-027).
enum TimeOffKind {
  /// "Folga".
  dayOff,

  /// "Férias".
  vacation,

  /// "Bloqueio do dia".
  block,

  /// "Outra ausência".
  other,
}

/// A time off, vacation, block or other absence of a professional, ahead or
/// under way. Never seen by a client (FR-031).
@immutable
class TimeOff {
  const TimeOff({
    required this.id,
    required this.staffMemberId,
    required this.kind,
    required this.startsAt,
    required this.endsAt,
    this.allDay = false,
    this.reason,
    this.started = false,
  });

  final String id;
  final String staffMemberId;
  final TimeOffKind kind;

  /// UTC. A whole-day absence starts at midnight in the salon's zone.
  final DateTime startsAt;

  /// UTC, not included. A whole-day absence ends at the midnight after its
  /// last day.
  final DateTime endsAt;
  final bool allDay;

  /// The internal reason; null when the person may not read it (FR-031).
  final String? reason;

  /// Already began: cancelling it ends only the rest (FR-030).
  final bool started;

  /// The first day, in the salon's calendar.
  SalonDate firstDay(EstablishmentTimeZone zone) =>
      SalonDate.of(startsAt, zone);

  /// The last day it covers, in the salon's calendar.
  SalonDate lastDay(EstablishmentTimeZone zone) =>
      SalonDate.of(endsAt.subtract(const Duration(minutes: 1)), zone);
}

/// The longest absence the database takes.
const Duration timeOffMaxLength = Duration(days: 366);

/// The longest internal reason (`clean_text(p_reason, 200)`).
const int timeOffReasonMaxLength = 200;

/// What is wrong with an absence typed. Only anticipates the refusals of
/// the database (`invalid_time_off_range`, `staff_inactive`,
/// `text_too_long`), which decides (FR-001).
enum TimeOffIssue {
  staffMissing,
  staffInactive,
  startMissing,
  endMissing,
  invalidTime,
  endBeforeStart,
  tooLong,
  reasonTooLong,
}

/// What `create_time_off` is asked to keep: the absence as two instants
/// (UTC), from [startsAt] to [endsAt] (not included).
@immutable
class TimeOffRequest {
  const TimeOffRequest({
    required this.staffMemberId,
    required this.kind,
    required this.startsAt,
    required this.endsAt,
    this.allDay = false,
    this.reason,
  });

  final String staffMemberId;
  final TimeOffKind kind;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool allDay;
  final String? reason;

  @override
  bool operator ==(Object other) =>
      other is TimeOffRequest &&
      other.staffMemberId == staffMemberId &&
      other.kind == kind &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.allDay == allDay &&
      other.reason == reason;

  @override
  int get hashCode =>
      Object.hash(staffMemberId, kind, startsAt, endsAt, allDay, reason);
}

/// An absence as typed in NGW-12: whole days from [startsOn] to [endsOn],
/// or, not [allDay], one day from [startTime] to [endTime]. Every day and
/// hour is of the salon's calendar, never of the browser (R15).
@immutable
class TimeOffDraft {
  const TimeOffDraft({
    this.staffMemberId,
    this.kind = TimeOffKind.dayOff,
    this.allDay = true,
    this.startsOn,
    this.endsOn,
    this.startTime = '',
    this.endTime = '',
    this.reason = '',
  });

  final String? staffMemberId;
  final TimeOffKind kind;
  final bool allDay;
  final SalonDate? startsOn;

  /// The last day (included); unused when not [allDay].
  final SalonDate? endsOn;

  /// `"HH:MM"`; used when not [allDay].
  final String startTime;
  final String endTime;
  final String reason;

  /// Another professional: the days chosen for the one before do not carry
  /// over (rule 14).
  TimeOffDraft forStaff(String? staffMemberId) =>
      staffMemberId == this.staffMemberId
      ? this
      : TimeOffDraft(
          staffMemberId: staffMemberId,
          kind: kind,
          allDay: allDay,
          reason: reason,
        );

  TimeOffDraft copyWith({
    TimeOffKind? kind,
    bool? allDay,
    SalonDate? startsOn,
    SalonDate? endsOn,
    String? startTime,
    String? endTime,
    String? reason,
  }) => TimeOffDraft(
    staffMemberId: staffMemberId,
    kind: kind ?? this.kind,
    allDay: allDay ?? this.allDay,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn ?? this.endsOn,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    reason: reason ?? this.reason,
  );

  /// The first day as typed; null while it cannot be read.
  TimeOffDraft withStart(SalonDate? day) => TimeOffDraft(
    staffMemberId: staffMemberId,
    kind: kind,
    allDay: allDay,
    startsOn: day,
    endsOn: endsOn,
    startTime: startTime,
    endTime: endTime,
    reason: reason,
  );

  /// The last day as typed; null while it cannot be read.
  TimeOffDraft withEnd(SalonDate? day) => TimeOffDraft(
    staffMemberId: staffMemberId,
    kind: kind,
    allDay: allDay,
    startsOn: startsOn,
    endsOn: day,
    startTime: startTime,
    endTime: endTime,
    reason: reason,
  );

  /// The instants of this absence in [zone], or null while a day or an hour
  /// is missing.
  ({DateTime start, DateTime end})? instants(EstablishmentTimeZone zone) {
    final first = startsOn;
    if (first == null) return null;
    if (allDay) {
      final last = endsOn;
      if (last == null) return null;
      return (start: first.startIn(zone), end: last.plusDays(1).startIn(zone));
    }
    final from = WallClockTime.parse(startTime).valueOrNull;
    final to = WallClockTime.parse(endTime).valueOrNull;
    if (from == null || to == null) return null;
    DateTime at(WallClockTime time) => ZonedDateTime.local(
      zone,
      first.year,
      first.month,
      first.day,
      time.hour,
      time.minute,
    ).utc;
    return (start: at(from), end: at(to));
  }

  /// The issues, empty when the database may be asked. [activeStaff]: the
  /// ids of the professionals still active (FR-021).
  Set<TimeOffIssue> issues(
    EstablishmentTimeZone zone, {
    required Set<String> activeStaff,
  }) {
    final staff = staffMemberId;
    final found = <TimeOffIssue>{
      if (staff == null) TimeOffIssue.staffMissing,
      if (staff != null && !activeStaff.contains(staff))
        TimeOffIssue.staffInactive,
      if (startsOn == null) TimeOffIssue.startMissing,
      if (allDay && endsOn == null) TimeOffIssue.endMissing,
      if (!allDay &&
          (WallClockTime.parse(startTime).isFailure ||
              WallClockTime.parse(endTime).isFailure))
        TimeOffIssue.invalidTime,
      if (reason.trim().length > timeOffReasonMaxLength)
        TimeOffIssue.reasonTooLong,
    };
    final range = instants(zone);
    if (range != null) {
      if (!range.end.isAfter(range.start)) {
        found.add(TimeOffIssue.endBeforeStart);
      } else if (range.end.difference(range.start) > timeOffMaxLength) {
        found.add(TimeOffIssue.tooLong);
      }
    }
    return found;
  }

  /// What to ask the database, or null while [issues] is not empty.
  TimeOffRequest? toRequest(
    EstablishmentTimeZone zone, {
    required Set<String> activeStaff,
  }) {
    if (issues(zone, activeStaff: activeStaff).isNotEmpty) return null;
    final range = instants(zone)!;
    final note = reason.trim();
    return TimeOffRequest(
      staffMemberId: staffMemberId!,
      kind: kind,
      startsAt: range.start,
      endsAt: range.end,
      allDay: allDay,
      reason: note.isEmpty ? null : note,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TimeOffDraft &&
      other.staffMemberId == staffMemberId &&
      other.kind == kind &&
      other.allDay == allDay &&
      other.startsOn == startsOn &&
      other.endsOn == endsOn &&
      other.startTime == startTime &&
      other.endTime == endTime &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(
    staffMemberId,
    kind,
    allDay,
    startsOn,
    endsOn,
    startTime,
    endTime,
    reason,
  );
}

import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:meta/meta.dart';

/// An appointment a change reaches (always kept: a booked time never
/// changes by itself, FR-002).
@immutable
class AffectedAppointment {
  const AffectedAppointment({
    required this.appointmentId,
    required this.startsAt,
    required this.endsAt,
    required this.clientLabel,
    required this.staffDisplayName,
    this.staffMemberId,
    this.services = const [],
  });

  final String appointmentId;

  /// UTC.
  final DateTime startsAt;
  final DateTime endsAt;

  /// The client as the agenda names her ("Cliente" for a professional).
  final String clientLabel;
  final String? staffMemberId;
  final String staffDisplayName;
  final List<String> services;
}

/// A time off or block of the agenda that stops being valid.
@immutable
class ReleasedItem {
  const ReleasedItem({
    required this.kind,
    required this.startsAt,
    required this.endsAt,
  });

  /// `vacation`, `block`, ... as the function writes it.
  final String kind;
  final DateTime startsAt;
  final DateTime endsAt;
}

/// Time off and blocks that stop being valid (deactivating a professional).
@immutable
class ReleasedAgenda {
  const ReleasedAgenda({
    this.timeOff = 0,
    this.blocks = 0,
    this.items = const [],
  });

  final int timeOff;
  final int blocks;
  final List<ReleasedItem> items;

  int get total => timeOff + blocks;
}

/// A work schedule before and after the change.
@immutable
class ScheduleDiff {
  const ScheduleDiff({
    required this.staffMemberId,
    required this.displayName,
    this.before = const [],
    this.after = const [],
  });

  final String staffMemberId;
  final String displayName;
  final List<HourRange> before;
  final List<HourRange> after;
}

/// A service by its id and name.
@immutable
class ServiceRef {
  const ServiceRef({required this.id, required this.name});

  final String id;
  final String name;
}

/// One line of what a change reaches, in the order the sheet shows them.
/// The screen writes the words; this only says which lines there are.
@immutable
sealed class PreviewLine {
  const PreviewLine();
}

/// The appointments keep the price and duration of when they were booked
/// (`service_update`).
final class KeptPriceLine extends PreviewLine {
  const KeptPriceLine(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is KeptPriceLine && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// The appointments continue valid, marked in the agenda for her to decide.
final class KeptAppointmentsLine extends PreviewLine {
  const KeptAppointmentsLine(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is KeptAppointmentsLine && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// Appointments in the way: the change will be refused (`agenda_conflict`).
final class BlockingAppointmentsLine extends PreviewLine {
  const BlockingAppointmentsLine(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is BlockingAppointmentsLine && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// Time off and blocks that stop being valid and do not come back.
final class ReleasedLine extends PreviewLine {
  const ReleasedLine(this.count);

  final int count;

  @override
  bool operator ==(Object other) =>
      other is ReleasedLine && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// Work schedules cut to fit the new hours (choice 3B).
final class TrimmedSchedulesLine extends PreviewLine {
  const TrimmedSchedulesLine(this.names);

  final List<String> names;

  @override
  bool operator ==(Object other) =>
      other is TrimmedSchedulesLine && _sameList(other.names, names);

  @override
  int get hashCode => Object.hashAll(names);
}

/// Services nobody else does: the client stops seeing them.
final class ServicesWithoutStaffLine extends PreviewLine {
  const ServicesWithoutStaffLine(this.names);

  final List<String> names;

  @override
  bool operator ==(Object other) =>
      other is ServicesWithoutStaffLine && _sameList(other.names, names);

  @override
  int get hashCode => Object.hashAll(names);
}

/// A rule already known will refuse the change (`refusal`).
final class RefusalLine extends PreviewLine {
  const RefusalLine(this.code);

  final String code;

  @override
  bool operator ==(Object other) => other is RefusalLine && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// What a change reaches, calculated by the database and never kept
/// (`preview_salon_change`, FR-003). The screen only shows it (rule 17).
@immutable
class ChangePreview {
  const ChangePreview({
    required this.kind,
    this.blocking = false,
    this.refusal,
    this.appointmentsCount = 0,
    this.appointments = const [],
    this.released = const ReleasedAgenda(),
    this.schedules = const [],
    this.servicesWithoutStaff = const [],
  });

  final ChangeKind kind;

  /// The saving will be refused with `agenda_conflict`: the sheet says
  /// "Entendi" instead of confirming.
  final bool blocking;

  /// The code the saving would give by a rule already known, or null.
  final String? refusal;

  /// Always exact, even when [appointments] stops at 50.
  final int appointmentsCount;
  final List<AffectedAppointment> appointments;
  final ReleasedAgenda released;
  final List<ScheduleDiff> schedules;
  final List<ServiceRef> servicesWithoutStaff;

  /// The change will be refused: "Entendi", never "Confirmar".
  bool get refused => blocking || refusal != null;

  /// Appointments counted but not listed: "e mais 12".
  int get notListed {
    final rest = appointmentsCount - appointments.length;
    return rest < 0 ? 0 : rest;
  }

  /// Nothing reached: the change is made directly, without the sheet.
  bool get reachesNothing =>
      !refused &&
      appointmentsCount == 0 &&
      released.total == 0 &&
      schedules.isEmpty &&
      servicesWithoutStaff.isEmpty;

  /// The lines of the summary for [kind], in the order of the sheet.
  List<PreviewLine> get lines => [
    if (refusal != null) RefusalLine(refusal!),
    if (appointmentsCount > 0)
      if (kind == ChangeKind.serviceUpdate)
        KeptPriceLine(appointmentsCount)
      else if (blocking)
        BlockingAppointmentsLine(appointmentsCount)
      else
        KeptAppointmentsLine(appointmentsCount),
    if (released.total > 0) ReleasedLine(released.total),
    if (schedules.isNotEmpty)
      TrimmedSchedulesLine([for (final s in schedules) s.displayName]),
    if (servicesWithoutStaff.isNotEmpty)
      ServicesWithoutStaffLine([for (final s in servicesWithoutStaff) s.name]),
  ];
}

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:meta/meta.dart';

/// The ten kinds of change the preview knows (`preview_salon_change`,
/// contracts/rpc.md, "A prévia").
enum ChangeKind {
  serviceUpdate,
  servicePause,
  serviceDelete,
  staffDeactivate,
  staffServices,
  workSchedule,
  businessHours,
  closure,
  holidayClose,
  timeOff,
}

/// A change of the salon, asked to the preview before it is made (FR-003).
/// Each kind carries the fields the function takes.
@immutable
sealed class ScheduleChange {
  const ScheduleChange();

  ChangeKind get kind;
}

/// A new price or duration of an option or add-on of a service.
@immutable
class ServiceItemChange {
  const ServiceItemChange({required this.id, this.price, this.duration});

  final String id;
  final Money? price;
  final Duration? duration;

  @override
  bool operator ==(Object other) =>
      other is ServiceItemChange &&
      other.id == id &&
      other.price == price &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(id, price, duration);
}

/// What a service changes in price or duration (only "quantos são",
/// FR-012).
final class ServiceUpdateChange extends ScheduleChange {
  const ServiceUpdateChange({
    required this.serviceId,
    this.price,
    this.duration,
    this.variants = const [],
    this.addons = const [],
  });

  final String serviceId;
  final Money? price;
  final Duration? duration;
  final List<ServiceItemChange> variants;
  final List<ServiceItemChange> addons;

  @override
  ChangeKind get kind => ChangeKind.serviceUpdate;
}

/// Pausing a service.
final class ServicePauseChange extends ScheduleChange {
  const ServicePauseChange(this.serviceId);

  final String serviceId;

  @override
  ChangeKind get kind => ChangeKind.servicePause;
}

/// Deleting a service.
final class ServiceDeleteChange extends ScheduleChange {
  const ServiceDeleteChange(this.serviceId);

  final String serviceId;

  @override
  ChangeKind get kind => ChangeKind.serviceDelete;
}

/// Deactivating a professional.
final class StaffDeactivateChange extends ScheduleChange {
  const StaffDeactivateChange(this.staffMemberId);

  final String staffMemberId;

  @override
  ChangeKind get kind => ChangeKind.staffDeactivate;
}

/// The new list of services a professional does.
final class StaffServicesChange extends ScheduleChange {
  const StaffServicesChange({
    required this.staffMemberId,
    required this.serviceIds,
  });

  final String staffMemberId;
  final List<String> serviceIds;

  @override
  ChangeKind get kind => ChangeKind.staffServices;
}

/// A new work schedule of a professional.
final class WorkScheduleChange extends ScheduleChange {
  const WorkScheduleChange({required this.staffMemberId, required this.week});

  final String staffMemberId;
  final List<HourRange> week;

  @override
  ChangeKind get kind => ChangeKind.workSchedule;
}

/// New hours of the salon.
final class BusinessHoursChange extends ScheduleChange {
  const BusinessHoursChange(this.week);

  final List<HourRange> week;

  @override
  ChangeKind get kind => ChangeKind.businessHours;
}

/// A closure of the salon, from [startsOn] to [endsOn], days of its
/// calendar.
final class ClosureChange extends ScheduleChange {
  const ClosureChange({required this.startsOn, required this.endsOn});

  final SalonDate startsOn;
  final SalonDate endsOn;

  @override
  ChangeKind get kind => ChangeKind.closure;
}

/// Closing on a national holiday.
final class HolidayCloseChange extends ScheduleChange {
  const HolidayCloseChange(this.holidayId);

  final String holidayId;

  @override
  ChangeKind get kind => ChangeKind.holidayClose;
}

/// A time off of a professional, between two instants (UTC).
final class TimeOffChange extends ScheduleChange {
  const TimeOffChange({
    required this.staffMemberId,
    required this.startsAt,
    required this.endsAt,
  });

  final String staffMemberId;
  final DateTime startsAt;
  final DateTime endsAt;

  @override
  ChangeKind get kind => ChangeKind.timeOff;
}

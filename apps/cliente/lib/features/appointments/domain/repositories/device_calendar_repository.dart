import 'package:horelia_cliente/features/appointments/domain/entities/calendar_event.dart';
import 'package:horelia_core/horelia_core.dart';

/// Codes of the `ConflictFailure`s of [DeviceCalendarRepository].
abstract final class CalendarFailures {
  /// The phone cannot open its new-event screen without asking for
  /// calendar access (no calendar app, or a system too old for it).
  static const String unavailable = 'calendar_unavailable';
}

/// The calendar of the phone (spec 005, FR-071): it only opens the system's
/// own new-event screen, filled in. It never asks for calendar access and
/// never reads, changes or deletes an event.
abstract interface class DeviceCalendarRepository {
  /// Opens the new-event screen with [event]. Success also when she closes
  /// it without saving; `ConflictFailure(calendar_unavailable)` when the
  /// phone cannot open it.
  Future<Result<void>> addEvent(CalendarEvent event);
}

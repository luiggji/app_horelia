import 'package:horelia_cliente/features/appointments/data/services/device_calendar_service.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/calendar_event.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/device_calendar_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [DeviceCalendarRepository] on the new-event screen of the system (spec
/// 005, FR-071; ADR-0032). Where that screen would need calendar access, it
/// does not open at all.
class SystemCalendarRepository implements DeviceCalendarRepository {
  SystemCalendarRepository(this._service);

  final DeviceCalendarService _service;

  static const ConflictFailure _unavailable = ConflictFailure(
    code: CalendarFailures.unavailable,
  );

  @override
  Future<Result<void>> addEvent(CalendarEvent event) async {
    final platform = _service.platform;
    if (platform == CalendarPlatform.unsupported) {
      return const Failure(_unavailable);
    }
    final bool opened;
    try {
      opened = await _service.open(event);
    } on Object catch (error, stackTrace) {
      return Failure(
        ConflictFailure(
          code: CalendarFailures.unavailable,
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
    // On iOS false only means she closed the sheet without saving.
    if (!opened && platform == CalendarPlatform.android) {
      return const Failure(_unavailable);
    }
    return const Success(null);
  }
}

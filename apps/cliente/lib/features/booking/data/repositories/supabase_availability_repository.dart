import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/availability_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/booking_lines_mapper.dart';
import 'package:horelia_cliente/features/booking/data/models/availability_dto.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [AvailabilityRepository] on the agenda of the database (spec 005,
/// contracts/rpc-cliente.md, "Horários livres"). The database decides what
/// is free (flow rule 17); this only asks and reads the answer in the time
/// zone of the place. A guest can ask too (FR-010).
class SupabaseAvailabilityRepository implements AvailabilityRepository {
  SupabaseAvailabilityRepository(this._agenda);

  final AgendaService _agenda;

  /// The most the agenda answers for the closest times.
  static const int maxNearest = 3;

  @override
  Future<Result<MonthAvailability>> daysWithSlots(
    BookingDraft draft, {
    required int year,
    required int month,
  }) => guardAgenda(() async {
    final answer = await _agenda.availabilityMonth(
      establishmentId: draft.place.id,
      lines: BookingLinesMapper.toLines(draft),
      year: year,
      month: month,
    );
    final dto = AvailabilityMonthDto.read(answer);
    return AvailabilityMapper.toMonth(
      dto,
      AvailabilityMapper.zoneOf(dto.timezone, draft.place.timeZone),
    );
  });

  @override
  Future<Result<List<ZonedDateTime>>> slots(
    BookingDraft draft,
    ZonedDateTime day,
  ) => guardAgenda(() async {
    final zone = draft.place.timeZone;
    final answer = await _agenda.availableSlots(
      establishmentId: draft.place.id,
      lines: BookingLinesMapper.toLines(draft),
      // The day of the calendar of the place, whatever zone it came in.
      date: AvailabilityMapper.dateParam(ZonedDateTime.fromUtc(day.utc, zone)),
    );
    final dto = SlotsDto.read(answer);
    return AvailabilityMapper.toSlots(
      dto,
      AvailabilityMapper.zoneOf(dto.timezone, zone),
    );
  });

  @override
  Future<Result<List<ZonedDateTime>>> nearestSlots(
    BookingDraft draft,
    ZonedDateTime around, {
    int limit = 3,
  }) async {
    if (limit <= 0) return const Success([]);
    return await guardAgenda(() async {
      final answer = await _agenda.nearestSlots(
        establishmentId: draft.place.id,
        lines: BookingLinesMapper.toLines(draft),
        aroundUtc: around.utc,
        limit: limit > maxNearest ? maxNearest : limit,
      );
      final dto = SlotsDto.read(answer);
      final slots = AvailabilityMapper.toSlots(
        dto,
        AvailabilityMapper.zoneOf(dto.timezone, draft.place.timeZone),
      );
      // Never the time itself, as the interface promises.
      return [
        for (final slot in slots)
          if (slot.utc != around.utc) slot,
      ].take(limit).toList();
    });
  }
}

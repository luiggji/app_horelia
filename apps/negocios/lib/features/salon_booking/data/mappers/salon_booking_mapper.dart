import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';

/// From and to the answers of booking for the client (DTO ≠ entity).
abstract final class SalonBookingMapper {
  /// `p_lines`, as spec 005 takes them.
  static List<Map<String, Object?>> lines(List<BookingLine> lines) => [
    for (final line in lines)
      {
        'service_id': line.service.id,
        'variant_id': line.variantId,
        'addon_ids': line.addonIds.toList(),
        'staff_member_id': line.staffMemberId,
      },
  ];

  /// `p_moves` of the reschedule.
  static List<Map<String, Object?>> moves(List<RescheduleMove> moves) => [
    for (final move in moves)
      {'item_id': move.itemId, 'staff_member_id': move.staffMemberId},
  ];

  /// The services the salon can book: on the air, with someone who does
  /// them (spec 009, `get_salon_services`).
  static List<BookableService> services(SalonServices services) => [
    for (final category in services.categories)
      for (final service in category.services)
        if (service.visibleToClient)
          BookableService(
            id: service.id,
            name: service.name,
            category: category.niche.name,
            duration: service.duration ?? Duration.zero,
            price: service.price,
            priceFrom: service.priceMode == PriceMode.from,
            optionsTitle: service.optionsTitle,
            variants: [
              for (final item in service.variants)
                if (item.id != null) _option(item),
            ],
            addons: [
              for (final item in service.addons)
                if (item.id != null) _option(item),
            ],
            staff: [
              for (final person in service.staff)
                BookableStaff(
                  id: person.id,
                  name: person.displayName,
                  active: person.active,
                ),
            ],
          ),
  ];

  static BookableOption _option(ServiceItem item) => BookableOption(
    id: item.id!,
    name: item.name,
    duration: item.duration,
    price: item.price,
  );

  /// The answer of `get_availability_month`.
  static MonthAvailability month(
    Object? json, {
    required int year,
    required int month,
  }) {
    final map = JsonReader.map(json);
    final days = <int, DayLevel>{};
    for (final item in JsonReader.list(map['days'])) {
      final day = JsonReader.map(item);
      final date = JsonReader.string(day['date']);
      final parts = date?.split('-');
      if (parts == null || parts.length != 3) continue;
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != year || m != month || d == null) continue;
      days[d] = switch (day['level']) {
        'available' => DayLevel.available,
        'few' => DayLevel.few,
        'full' => DayLevel.full,
        _ => DayLevel.closed,
      };
    }
    return MonthAvailability(
      year: year,
      month: month,
      days: days,
      hasPrevious: JsonReader.boolean(map['has_previous']),
      hasNext: JsonReader.boolean(map['has_next']),
    );
  }

  /// The starts of `get_available_slots` and `get_nearest_slots`, in order.
  static List<DateTime> slots(Object? json) => [
    for (final value in JsonReader.list(JsonReader.map(json)['slots']))
      if (JsonReader.instant(value) case final DateTime instant) instant,
  ]..sort();

  /// The detail of `outside_hours`.
  static List<OutsideHoursStaff> outsideHours(Object? detail) => [
    for (final item in JsonReader.list(detail))
      if (JsonReader.string(JsonReader.map(item)['staff_member_id'])
          case final String id)
        OutsideHoursStaff(
          staffMemberId: id,
          name: JsonReader.string(JsonReader.map(item)['display_name']) ?? '',
          closedDay: JsonReader.map(item)['reason'] == 'closed_day',
        ),
  ];
}

import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';

/// The services of a booking in the making as the agenda functions take
/// them (`p_lines`, contracts/rpc-cliente.md): in the order they happen,
/// with the option, the add-ons and who does each one; a null professional
/// is "sem preferência".
abstract final class BookingLinesMapper {
  static List<Map<String, Object?>> toLines(BookingDraft draft) => [
    for (final line in draft.lines)
      {
        'service_id': line.choice.service.id,
        'variant_id': line.choice.optionId,
        'addon_ids': [...line.choice.addOnIds],
        'staff_member_id': line.professional?.id,
      },
  ];
}

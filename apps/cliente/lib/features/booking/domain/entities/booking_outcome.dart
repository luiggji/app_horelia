import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_core/horelia_core.dart';

part 'booking_outcome.freezed.dart';

/// A booking that went through (CLI-35, "Horário marcado"), with the
/// appointment it created. With a free time it is confirmed at once: there
/// is no approval by the place in the MVP (owner, 23/11/2026).
@freezed
abstract class BookingOutcome with _$BookingOutcome {
  const factory BookingOutcome({required Appointment appointment}) =
      _BookingOutcome;
}

/// What the client asks the waitlist for (CLI-36): the same services, on the
/// days and parts of the day that work for her.
@freezed
abstract class WaitlistRequest with _$WaitlistRequest {
  const factory WaitlistRequest({
    required BookingDraft draft,

    /// The days she can come, each at its first instant in the time zone of
    /// the place.
    required List<ZonedDateTime> days,
    required List<DayPart> periods,
  }) = _WaitlistRequest;
}

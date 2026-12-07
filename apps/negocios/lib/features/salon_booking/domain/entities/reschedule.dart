import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';

/// Who does one service of the appointment after the reschedule.
class RescheduleMove {
  const RescheduleMove({required this.itemId, required this.staffMemberId});

  final String itemId;
  final String staffMemberId;
}

/// What is sent to reschedule by the salon: a free slot ([startsAt]) or a
/// fit-in ([fitIn]), with the professional of each service ([moves]). The
/// services never change (FR-011); the same destination again changes
/// nothing, so no request id is needed.
class RescheduleSubmission {
  const RescheduleSubmission({
    required this.appointmentId,
    required this.moves,
    this.startsAt,
    this.fitIn,
  }) : assert((startsAt == null) != (fitIn == null), 'a free slot or a fit-in');

  final String appointmentId;
  final List<RescheduleMove> moves;
  final DateTime? startsAt;
  final FitInRequest? fitIn;
}

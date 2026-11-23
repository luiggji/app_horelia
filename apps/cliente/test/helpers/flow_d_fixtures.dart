import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

import 'flow_c_fixtures.dart';
import 'flow_e_fixtures.dart';

/// What the tests of flow D (booking, CLI-30 to CLI-37) share: the Studio of
/// flow C, the November of flow E, and "now" at 10:00 of Wednesday,
/// 11/11/2026, the "today" of the V2 screens.
final DateTime bookingNow = DateTime.utc(2026, 11, 11, 13);

/// Ana Paula as on CLI-30: free today at 15:00.
final Professional ana = anaPaula.copyWith(
  role: 'Cor e cachos',
  nextFreeSlot: november(11, 15),
);

final Professional juliana = Professional(
  id: 'juliana',
  placeId: 'studio',
  name: 'Juliana',
  role: 'Cortes e escovas',
  bio: 'Corta e escova.',
  photoRef: 'assets/demo/pro-juliana.jpg',
  serviceIds: const ['escova'],
  nextFreeSlot: november(12, 10),
);

final Professional bianca = Professional(
  id: 'bianca',
  placeId: 'studio',
  name: 'Bianca',
  role: 'Unhas em gel',
  bio: 'Faz unhas em gel.',
  photoRef: 'assets/demo/pro-bianca.jpg',
  serviceIds: const ['manicure'],
  nextFreeSlot: november(11, 16, 30),
);

final Professional carla = Professional(
  id: 'carla',
  placeId: 'studio',
  name: 'Carla',
  role: 'Manicure e pedicure',
  bio: 'Faz manicure e pedicure.',
  photoRef: 'assets/demo/pro-carla.jpg',
  serviceIds: const ['manicure'],
  nextFreeSlot: november(11, 17),
);

/// Who attends at the Studio in these tests.
final List<Professional> bookingTeam = [ana, juliana, bianca, carla];

/// Who does each of the two services of [bookingDraft].
final List<List<Professional>> bookingCandidates = [
  [ana, juliana],
  [bianca, carla],
];

/// A blow-dry and a manicure at the Studio, as on the V2 screens.
BookingDraft bookingDraft({
  Professional? first,
  Professional? second,
  ZonedDateTime? start,
  String? note,
}) => BookingDraft(
  place: belaFlor,
  lines: [
    BookingLine(
      choice: const ServiceChoice(service: escova),
      professional: first,
    ),
    BookingLine(
      choice: const ServiceChoice(service: manicure),
      professional: second,
    ),
  ],
  start: start,
  note: note,
);

/// The booking with both professionals chosen, on Friday at 15:00.
final BookingDraft fridayDraft = bookingDraft(
  first: ana,
  second: bianca,
  start: november(13, 15),
);

/// The free times of Friday, the 13th, as on CLI-31.
final List<ZonedDateTime> fridaySlots = [
  november(13, 9),
  november(13, 9, 30),
  november(13, 10, 30),
  november(13, 11),
  november(13, 13, 30),
  november(13, 14),
  november(13, 15),
  november(13, 16, 30),
  november(13, 18),
];

/// A booking under way at [step].
BookingReady bookingReady({
  required BookingStep step,
  BookingDraft? draft,
  int lineIndex = 0,
  MonthAvailability? month,
  bool monthLoading = false,
  ZonedDateTime? day,
  List<ZonedDateTime>? slots,
  AppFailure? slotsFailure,
  List<ZonedDateTime> alternatives = const [],
  ZonedDateTime? taken,
  bool submitting = false,
  AppFailure? failure,
}) => BookingReady(
  draft: draft ?? bookingDraft(),
  step: step,
  candidates: bookingCandidates,
  nowUtc: bookingNow,
  lineIndex: lineIndex,
  month: month,
  monthLoading: monthLoading,
  day: day,
  slots: slots,
  slotsFailure: slotsFailure,
  alternatives: alternatives,
  taken: taken,
  submitting: submitting,
  failure: failure,
);

/// "Quando fica bom?" on Friday with 15:00 chosen (CLI-31).
final BookingReady scheduleOnFriday = bookingReady(
  step: BookingStep.schedule,
  draft: fridayDraft,
  month: novemberMonth,
  day: november(13),
  slots: fridaySlots,
);

/// "Quando fica bom?" on the full Saturday (CLI-32).
final BookingReady scheduleOnFullDay = bookingReady(
  step: BookingStep.schedule,
  draft: bookingDraft(first: ana, second: bianca),
  month: novemberMonth,
  day: november(14),
  slots: const [],
  alternatives: [november(13, 15), november(16, 9)],
);

/// The review of Friday at 15:00 (CLI-33).
final BookingReady reviewOfFriday = bookingReady(
  step: BookingStep.review,
  draft: fridayDraft,
  month: novemberMonth,
  day: november(13),
  slots: fridaySlots,
);

/// Friday at 15:00 was taken (CLI-37).
final BookingReady fridayTaken = bookingReady(
  step: BookingStep.unavailable,
  draft: bookingDraft(first: ana, second: bianca),
  month: novemberMonth,
  day: november(13),
  taken: november(13, 15),
  alternatives: [november(13, 16, 30), november(13, 18), november(16, 15)],
);

/// The waitlist of the full Saturday (CLI-36).
final WaitlistReady waitlistOfSaturday = WaitlistReady(
  draft: bookingDraft(),
  dayOptions: [november(13), november(14), november(16), november(17)],
  days: [november(14)],
  periods: const [DayPart.morning, DayPart.afternoon],
);

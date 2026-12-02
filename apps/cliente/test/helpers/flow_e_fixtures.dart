import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';

/// Data for the tests of Agendamentos, independent of the demonstration
/// data. "Now" is 10:00 of Wednesday, 11/11/2026, in São Paulo, the "today"
/// of the V2 screens.
final Clock wednesday = FixedClock(DateTime.utc(2026, 11, 11, 13));

final EstablishmentTimeZone zone = EstablishmentTimeZone.saoPaulo;

/// [hour]:[minute] of the day [day] of November 2026.
ZonedDateTime november(int day, [int hour = 0, int minute = 0]) =>
    ZonedDateTime.local(zone, 2026, 11, day, hour, minute);

const AppointmentPlace studioPlace = AppointmentPlace(
  id: 'studio',
  slug: 'studio-bela-flor',
  name: 'Studio Bela Flor',
  initials: 'BF',
  accentColor: 0xFF5E7A64,
  addressLine: 'Rua das Flores, 120 · Centro',
  whatsapp: '5543999990101',
);

const AppointmentPlace daliaPlace = AppointmentPlace(
  id: 'dalia',
  slug: 'espaco-dalia',
  name: 'Espaço Dália',
  initials: 'ED',
  accentColor: 0xFFA4573F,
  addressLine: 'Rua das Acácias, 48 · Vila Rica',
);

/// An appointment at the Studio that starts at [start]: a blow-dry with Ana
/// Paula and, 45 minutes later, a manicure with Bianca. The place asks for
/// 24 hours of notice.
Appointment appointmentAt(
  ZonedDateTime start, {
  String id = 'friday',
  AppointmentStatus status = AppointmentStatus.confirmed,
  bool attendanceRequested = false,
  int? rating,
  AppointmentPlace place = studioPlace,
}) => Appointment(
  id: id,
  place: place,
  services: [
    AppointmentService(
      name: 'Escova modelada',
      professionalName: 'Ana Paula',
      start: start,
      durationMinutes: 45,
      price: const Money.fromReais(60),
    ),
    AppointmentService(
      name: 'Manicure em gel',
      professionalName: 'Bianca',
      start: start.add(const Duration(minutes: 45)),
      durationMinutes: 75,
      price: const Money.fromReais(85),
    ),
  ],
  start: start,
  end: start.add(const Duration(hours: 2)),
  status: status,
  freeCancelUntil: start.add(const Duration(hours: -24)),
  cancelNoticeHours: 24,
  total: const Money.fromReais(145),
  attendanceRequested: attendanceRequested,
  rating: rating,
);

/// Friday at 15:00, confirmed, and the place asks whether she is coming.
/// There is still notice to cancel.
final Appointment friday = appointmentAt(
  november(13, 15),
  attendanceRequested: true,
);

/// Today at 16:00: the notice to cancel is over.
final Appointment today = appointmentAt(november(11, 16), id: 'today');

/// Next Tuesday, at another place, and nobody asked her anything yet.
final Appointment tuesday = appointmentAt(
  november(17, 9, 30),
  id: 'tuesday',
  place: daliaPlace,
);

/// Done on the 2nd, not rated yet.
final Appointment done =
    appointmentAt(
      november(2, 14),
      id: 'done',
      status: AppointmentStatus.completed,
    ).copyWith(
      canReview: true,
      reviewDeadline: november(3).add(const Duration(days: 30)),
    );

/// Done in October and rated with five stars.
final Appointment rated =
    appointmentAt(
      ZonedDateTime.local(zone, 2026, 10, 19, 10),
      id: 'rated',
      status: AppointmentStatus.completed,
      rating: 5,
    ).copyWith(
      review: MyReviewSummary(
        id: 'review-rated',
        status: MyReviewStatus.published,
        rating: 5,
        publishedAt: ZonedDateTime.local(zone, 2026, 10, 19, 18),
      ),
    );

/// Cancelled by her in October.
final Appointment cancelled = appointmentAt(
  ZonedDateTime.local(zone, 2026, 10, 5, 15),
  id: 'cancelled',
  status: AppointmentStatus.cancelledByClient,
  place: daliaPlace,
);

/// Saturday, in the morning or in the afternoon.
final WaitlistItem saturday = WaitlistItem(
  id: 'saturday',
  placeName: 'Espaço Dália',
  serviceName: 'Limpeza de pele',
  day: november(14),
  periods: const [DayPart.morning, DayPart.afternoon],
);

/// What "Próximos" shows.
final UpcomingAppointments upcomingList = UpcomingAppointments(
  appointments: [friday, tuesday],
  waitlist: [saturday],
);

/// What "Anteriores" shows.
final List<Appointment> pastList = [done, rated, cancelled];

/// November 2026 as on CLI-43: the days that are gone and the Sundays are
/// closed, few times today, on the 19th and on the 27th, and the 14th is
/// full.
final MonthAvailability novemberMonth = MonthAvailability(
  year: 2026,
  month: 11,
  today: november(11),
  hasPrevious: false,
  hasNext: true,
  days: [
    for (var day = 1; day <= 30; day++)
      DayAvailability(
        day: november(day),
        level: switch (day) {
          < 11 => AvailabilityLevel.closed,
          _ when november(day).weekday == DateTime.sunday =>
            AvailabilityLevel.closed,
          11 || 19 || 27 => AvailabilityLevel.few,
          14 => AvailabilityLevel.full,
          _ => AvailabilityLevel.available,
        },
      ),
  ],
);

/// December 2026, all open, the last month that can be booked.
final MonthAvailability decemberMonth = MonthAvailability(
  year: 2026,
  month: 12,
  today: november(11),
  hasPrevious: true,
  hasNext: false,
  days: [
    for (var day = 1; day <= 31; day++)
      DayAvailability(
        day: ZonedDateTime.local(zone, 2026, 12, day),
        level: AvailabilityLevel.available,
      ),
  ],
);

/// The free times of Monday, the 16th.
final List<ZonedDateTime> mondaySlots = [
  november(16, 9),
  november(16, 10, 30),
  november(16, 14),
  november(16, 18),
];

import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_core/horelia_core.dart';

/// The appointments of the demonstration client, kept in memory (spec 002,
/// data-model.md). Dates are relative to the day the app opens, so they
/// never look old: one appointment within a day (outside the notice to
/// cancel), one in two days (within it, and the place asks whether she is
/// coming), one at Ateliê Íris, a day on the waitlist and three past ones.
/// Never real data.
class DemoAppointments {
  DemoAppointments(DateTime nowUtc)
    : appointments = _appointments(nowUtc),
      waitlist = _waitlist(nowUtc);

  /// The same appointment Início shows as the next one (CLI-10).
  static const String nextId = 'appointment-manicure';

  /// The appointment of the V2 screens (CLI-40, CLI-41): two services, in
  /// two days.
  static const String blowDryId = 'appointment-escova';

  /// At another place, Ateliê Íris, in six days.
  static const String browsId = 'appointment-sobrancelhas';

  /// Done, not rated yet.
  static const String pastManicureId = 'appointment-manicure-anterior';

  /// Done and rated with five stars.
  static const String pastStraighteningId = 'appointment-progressiva';

  /// Cancelled by her.
  static const String pastCleansingId = 'appointment-limpeza';

  /// The day she is on the waitlist for.
  static const String waitlistId = 'waitlist-limpeza';

  /// The notice every demonstration place asks for to cancel.
  static const int cancelNoticeHours = 24;

  /// The photo that stands for a service on the card of Início.
  static String photoOf(String serviceName) => switch (serviceName) {
    'Escova modelada' => DemoPlaces.blowDryPhoto,
    'Design de sobrancelhas' => DemoPlaces.browsPhoto,
    _ => DemoPlaces.manicurePhoto,
  };

  /// The appointments still to come, soonest first.
  List<Appointment> get upcoming => [
    for (final appointment in appointments)
      if (appointment.isUpcoming) appointment,
  ]..sort((a, b) => a.start.compareTo(b.start));

  final List<Appointment> appointments;
  final List<WaitlistItem> waitlist;

  static final EstablishmentTimeZone _zone = DemoPlaces.timeZone;

  static final AppointmentPlace studioBelaFlor = AppointmentPlace(
    id: DemoPlaces.studioBelaFlor.id,
    slug: DemoPlaces.studioBelaFlor.slug,
    name: DemoPlaces.studioBelaFlor.name,
    initials: 'BF',
    accentColor: 0xFF5E7A64,
    addressLine: 'Rua das Flores, 120 · Centro',
    whatsapp: '5543999990101',
  );

  static final AppointmentPlace espacoDalia = AppointmentPlace(
    id: DemoPlaces.espacoDalia.id,
    slug: DemoPlaces.espacoDalia.slug,
    name: DemoPlaces.espacoDalia.name,
    initials: 'ED',
    accentColor: 0xFFA4573F,
    addressLine: 'Rua das Acácias, 48 · Vila Rica',
    whatsapp: '5543999990102',
  );

  static final AppointmentPlace atelieIris = AppointmentPlace(
    id: DemoPlaces.atelieIris.id,
    slug: DemoPlaces.atelieIris.slug,
    name: DemoPlaces.atelieIris.name,
    initials: 'AÍ',
    accentColor: 0xFF2F5D73,
    addressLine: 'Avenida das Palmeiras, 310 · Centro',
    whatsapp: '5543999990103',
  );

  /// [hour]:[minute] of the day [days] from today.
  static ZonedDateTime _at(
    DateTime nowUtc,
    int days,
    int hour, [
    int minute = 0,
  ]) {
    final today = ZonedDateTime.fromUtc(nowUtc, _zone);
    return ZonedDateTime.local(
      _zone,
      today.year,
      today.month,
      today.day + days,
      hour,
      minute,
    );
  }

  /// Like [_at], one day later when it would fall on a Sunday, when the
  /// demonstration places are closed.
  static ZonedDateTime _atOpenDay(
    DateTime nowUtc,
    int days,
    int hour, [
    int minute = 0,
  ]) {
    final at = _at(nowUtc, days, hour, minute);
    return at.weekday == DateTime.sunday ? at.plusDays(1) : at;
  }

  /// The id of [name] in the team of [place], so the appointment takes her
  /// agenda; null when she is not there.
  static String? _professionalId(AppointmentPlace place, String name) {
    for (final member
        in DemoPlaceProfiles.byId(place.id)?.team ??
            const <DemoProfessional>[]) {
      if (member.name == name) return member.id;
    }
    return null;
  }

  /// An appointment of [services], each given as name, professional, minutes
  /// and price, one after the other from [start].
  static Appointment _appointment({
    required String id,
    required AppointmentPlace place,
    required ZonedDateTime start,
    required AppointmentStatus status,
    required List<(String, String, int, Money)> services,
    bool attendanceRequested = false,
    int? rating,
  }) {
    var cursor = start;
    final lines = <AppointmentService>[];
    for (final (name, professional, minutes, price) in services) {
      lines.add(
        AppointmentService(
          name: name,
          professionalName: professional,
          professionalId: _professionalId(place, professional),
          start: cursor,
          durationMinutes: minutes,
          price: price,
        ),
      );
      cursor = cursor.add(Duration(minutes: minutes));
    }
    return Appointment(
      id: id,
      place: place,
      services: lines,
      start: start,
      end: cursor,
      status: status,
      freeCancelUntil: start.add(const Duration(hours: -cancelNoticeHours)),
      cancelNoticeHours: cancelNoticeHours,
      total: Money.sum([for (final line in lines) line.price]),
      attendanceRequested: attendanceRequested,
      rating: rating,
    );
  }

  static List<Appointment> _appointments(DateTime nowUtc) {
    // As Início: today at 16:00 while it is still ahead; otherwise tomorrow.
    final today16 = _at(nowUtc, 0, 16);
    final next = nowUtc.isBefore(today16.utc) ? today16 : today16.plusDays(1);
    return [
      _appointment(
        id: nextId,
        place: studioBelaFlor,
        start: next,
        status: AppointmentStatus.confirmed,
        services: const [
          ('Manicure em gel', 'Bianca', 75, Money.fromReais(85)),
        ],
      ),
      _appointment(
        id: blowDryId,
        place: studioBelaFlor,
        start: _atOpenDay(nowUtc, 2, 15),
        status: AppointmentStatus.confirmed,
        attendanceRequested: true,
        services: const [
          ('Escova modelada', 'Ana Paula', 45, Money.fromReais(60)),
          ('Manicure em gel', 'Bianca', 75, Money.fromReais(85)),
        ],
      ),
      _appointment(
        id: browsId,
        place: atelieIris,
        start: _atOpenDay(nowUtc, 6, 9, 30),
        status: AppointmentStatus.confirmed,
        services: const [
          ('Design de sobrancelhas', 'Íris Nogueira', 40, Money.fromReais(80)),
        ],
      ),
      _appointment(
        id: pastManicureId,
        place: studioBelaFlor,
        start: _at(nowUtc, -9, 14),
        status: AppointmentStatus.completed,
        services: const [
          ('Manicure em gel', 'Bianca', 75, Money.fromReais(85)),
        ],
      ),
      _appointment(
        id: pastStraighteningId,
        place: studioBelaFlor,
        start: _at(nowUtc, -23, 10),
        status: AppointmentStatus.completed,
        rating: 5,
        services: const [
          ('Progressiva', 'Ana Paula', 150, Money.fromReais(220)),
        ],
      ),
      _appointment(
        id: pastCleansingId,
        place: espacoDalia,
        start: _at(nowUtc, -37, 15),
        status: AppointmentStatus.cancelledByClient,
        services: const [
          ('Limpeza de pele', 'Lívia', 60, Money.fromReais(120)),
        ],
      ),
    ];
  }

  static List<WaitlistItem> _waitlist(DateTime nowUtc) => [
    WaitlistItem(
      id: waitlistId,
      placeName: espacoDalia.name,
      serviceName: 'Limpeza de pele',
      day: _atOpenDay(nowUtc, 3, 0).startOfDay(),
      periods: const [DayPart.morning, DayPart.afternoon],
    ),
  ];
}

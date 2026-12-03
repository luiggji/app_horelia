import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';

/// The appointments of the demonstration client, kept in memory (spec 002,
/// data-model.md). Dates are relative to the day the app opens, so they
/// never look old: one appointment within a day (outside the notice to
/// cancel), one in two days (within it, and the place asks whether she is
/// coming), one at Ateliê Íris, a day on the waitlist and six past ones:
/// among them the services Início offers to book again and the lashes of
/// its care reminder. Never real data.
class DemoAppointments {
  DemoAppointments(DateTime nowUtc)
    : appointments = _appointments(nowUtc),
      waitlist = _waitlist(nowUtc);

  /// The same appointment Início shows as the next one (CLI-10).
  static const String nextId = 'appointment-manicure';

  /// How long the next appointment takes (one manicure em gel).
  static const int _nextMinutes = 75;

  /// When the next appointment starts: always within [cancelNoticeHours],
  /// so it stays outside the notice to cancel, and while Studio Bela Flor is
  /// open. Today at 16:00 while it is still ahead, otherwise tomorrow at
  /// 16:00; when the Studio is closed then (Sunday), the first half hour
  /// ahead that the Studio is open for the whole of it. From Saturday after
  /// 17:30 to Sunday at 09:00 no such time is within the notice (the Studio
  /// closes on Sunday): then it is the first time the Studio opens, on
  /// Monday morning, outside the notice.
  static ZonedDateTime nextStart(DateTime nowUtc) {
    final today16 = _at(nowUtc, 0, 16);
    final at16 = nowUtc.isBefore(today16.utc) ? today16 : today16.plusDays(1);
    if (_fitsOpen(studioBelaFlor, at16, _nextMinutes)) return at16;
    final now = ZonedDateTime.fromUtc(nowUtc, _zone);
    // The first half hour after now.
    var at = _at(nowUtc, 0, now.hour, now.minute < 30 ? 30 : 60);
    final notice = nowUtc.add(const Duration(hours: cancelNoticeHours));
    ZonedDateTime? firstOpen;
    for (var step = 0; step < 2 * 24 * 8; step++) {
      if (_fitsOpen(studioBelaFlor, at, _nextMinutes)) {
        if (!at.utc.isAfter(notice)) return at;
        firstOpen ??= at;
        break;
      }
      at = at.add(const Duration(minutes: 30));
    }
    return firstOpen ?? at16;
  }

  /// Whether [place] is open from [start] for [minutes] in its week.
  static bool _fitsOpen(
    AppointmentPlace place,
    ZonedDateTime start,
    int minutes,
  ) {
    final week = DemoPlaceProfiles.byId(place.id)!.weekHours;
    final from = start.hour * 60 + start.minute;
    final to = from + minutes;
    return week.any(
      (day) =>
          day.weekday == start.weekday &&
          day.ranges.any((range) => from >= range.start && to <= range.end),
    );
  }

  /// The appointment of the V2 screens (CLI-40, CLI-41): two services, in
  /// two days.
  static const String blowDryId = 'appointment-escova';

  /// At another place, Ateliê Íris, in six days at 14:30 (it opens after
  /// lunch), or on the first day after it that the Ateliê opens. The Ateliê
  /// booked it for her (spec 008): it carries "Marcado pelo salão" and the
  /// notices "Horário marcado pelo salão" and "Seu horário mudou".
  static const String browsId = 'appointment-sobrancelhas';

  /// When the brows at Ateliê Íris are ([browsId]).
  static ZonedDateTime browsStart(DateTime nowUtc) =>
      _atOpenDayAfter(nowUtc, atelieIris, 6, 14, 30);

  /// Done, not rated yet.
  static const String pastManicureId = 'appointment-manicure-anterior';

  /// Done and rated with five stars.
  static const String pastStraighteningId = 'appointment-progressiva';

  /// Cancelled by her.
  static const String pastCleansingId = 'appointment-limpeza';

  /// The blow-dry at Espaço Dália of the day before, not rated yet: the
  /// first "Agendar de novo" of Início and the subject of the notifications
  /// "Lembrete do seu horário" and "Como foi?".
  static const String pastDaliaBlowDryId = 'appointment-escova-dalia';

  /// The lash extension at Ateliê Íris of the care reminder of Início.
  static const String pastLashesId = 'appointment-cilios';

  /// The brows at Ateliê Íris, the second "Agendar de novo" of Início.
  static const String pastBrowsId = 'appointment-sobrancelhas-anterior';

  /// How many days ago the lashes were done (the care reminder of Início:
  /// "Seus cílios estão no 18º dia").
  static const int lashesDaysAgo = 18;

  /// When the blow-dry at Espaço Dália was: the day before at 16:00, or the
  /// last day before it that the place opened.
  static ZonedDateTime pastDaliaBlowDryStart(DateTime nowUtc) =>
      _atOpenDayBefore(nowUtc, espacoDalia, 1, 16);

  /// When the lashes at Ateliê Íris were done: [lashesDaysAgo] days ago at
  /// 14:00, or the last day before it that the place opened.
  static ZonedDateTime pastLashesStart(DateTime nowUtc) =>
      _atOpenDayBefore(nowUtc, atelieIris, lashesDaysAgo, 14);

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

  static final AppointmentPlace studioBelaFlor = _placeOf(
    DemoPlaces.studioBelaFlor,
  );

  static final AppointmentPlace espacoDalia = _placeOf(DemoPlaces.espacoDalia);

  static final AppointmentPlace atelieIris = _placeOf(DemoPlaces.atelieIris);

  /// The place as its profile shows it, so an appointment has the address,
  /// the letters, the color and the WhatsApp of the tab Sobre.
  static AppointmentPlace _placeOf(DemoPlace place) {
    final profile = DemoPlaceProfiles.byId(place.id)!;
    return AppointmentPlace(
      id: place.id,
      slug: place.slug,
      name: place.name,
      initials: profile.identity.initials,
      accentColor: profile.identity.accentColor,
      addressLine: '${profile.street} · ${profile.neighborhood}',
      logoRef: profile.identity.logoRef,
      whatsapp: profile.whatsapp,
    );
  }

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

  /// [hour]:[minute] of the day [days] from today, or of the first day
  /// after it that [place] opens.
  static ZonedDateTime _atOpenDayAfter(
    DateTime nowUtc,
    AppointmentPlace place,
    int days,
    int hour, [
    int minute = 0,
  ]) {
    final week = DemoPlaceProfiles.byId(place.id)!.weekHours;
    var at = _at(nowUtc, days, hour, minute);
    while (week.any((day) => day.weekday == at.weekday && day.isClosed)) {
      at = at.plusDays(1);
    }
    return at;
  }

  /// [hour]:[minute] of the day [days] before today, or of the last day
  /// before it that [place] opened.
  static ZonedDateTime _atOpenDayBefore(
    DateTime nowUtc,
    AppointmentPlace place,
    int days,
    int hour, [
    int minute = 0,
  ]) {
    final week = DemoPlaceProfiles.byId(place.id)!.weekHours;
    var at = _at(nowUtc, -days, hour, minute);
    while (week.any((day) => day.weekday == at.weekday && day.isClosed)) {
      at = at.plusDays(-1);
    }
    return at;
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
    bool bookedByEstablishment = false,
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
      bookedByEstablishment: bookedByEstablishment,
    );
  }

  /// How long after the visit it can be reviewed, in days (spec 007,
  /// FR-010).
  static const int reviewWindowDays = 30;

  /// The end of the 30th day after the visit, in the zone of the place.
  static ZonedDateTime reviewDeadline(Appointment appointment) {
    final start = appointment.start;
    return ZonedDateTime.local(
      start.zone,
      start.year,
      start.month,
      start.day + reviewWindowDays + 1,
    );
  }

  /// Whether [appointment] could be reviewed at [nowUtc], with no review
  /// yet: done and within the 30 days.
  static bool reviewable(Appointment appointment, DateTime nowUtc) =>
      appointment.status == AppointmentStatus.completed &&
      nowUtc.isBefore(reviewDeadline(appointment).utc);

  /// What the database says of the review of each visit (spec 007): the
  /// rated ones have a published review, the rest can be reviewed while
  /// within the 30 days.
  static List<Appointment> _appointments(DateTime nowUtc) => [
    for (final appointment in _plain(nowUtc))
      appointment.copyWith(
        reviewDeadline: reviewDeadline(appointment),
        canReview:
            appointment.rating == null && reviewable(appointment, nowUtc),
        review: switch (appointment.rating) {
          final rating? => MyReviewSummary(
            id: 'demo-review-${appointment.id}',
            status: MyReviewStatus.published,
            rating: rating,
            publishedAt: appointment.end.add(const Duration(hours: 2)),
          ),
          null => null,
        },
      ),
  ];

  static List<Appointment> _plain(DateTime nowUtc) {
    return [
      _appointment(
        id: nextId,
        place: studioBelaFlor,
        start: nextStart(nowUtc),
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
        start: browsStart(nowUtc),
        status: AppointmentStatus.confirmed,
        bookedByEstablishment: true,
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
        id: pastDaliaBlowDryId,
        place: espacoDalia,
        start: pastDaliaBlowDryStart(nowUtc),
        status: AppointmentStatus.completed,
        services: const [('Escova modelada', 'Carla', 45, Money.fromReais(65))],
      ),
      _appointment(
        id: pastLashesId,
        place: atelieIris,
        start: pastLashesStart(nowUtc),
        status: AppointmentStatus.completed,
        rating: 5,
        services: const [
          ('Extensão de cílios', 'Íris Nogueira', 120, Money.fromReais(180)),
        ],
      ),
      _appointment(
        id: pastBrowsId,
        place: atelieIris,
        start: _atOpenDayBefore(nowUtc, atelieIris, 30, 15),
        status: AppointmentStatus.completed,
        rating: 5,
        services: const [
          ('Design de sobrancelhas', 'Íris Nogueira', 40, Money.fromReais(80)),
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
          ('Limpeza de pele', 'Juliana', 90, Money.fromReais(150)),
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

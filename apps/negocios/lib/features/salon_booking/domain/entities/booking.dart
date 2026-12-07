import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:meta/meta.dart';

/// A professional who does a service.
class BookableStaff {
  const BookableStaff({
    required this.id,
    required this.name,
    this.active = true,
  });

  final String id;
  final String name;
  final bool active;
}

/// An option or an add-on of a service.
class BookableOption {
  const BookableOption({
    required this.id,
    required this.name,
    this.duration,
    this.price,
  });

  final String id;
  final String name;

  /// The length it takes (an option) or adds (an add-on).
  final Duration? duration;

  /// Its price (an option) or what it adds (an add-on).
  final Money? price;
}

/// A service the salon can book, with who does it (NGW-21).
class BookableService {
  const BookableService({
    required this.id,
    required this.name,
    required this.category,
    this.duration = Duration.zero,
    this.price,
    this.priceFrom = false,
    this.optionsTitle,
    this.variants = const [],
    this.addons = const [],
    this.staff = const [],
  });

  final String id;
  final String name;

  /// The name of its category ("Cabelo").
  final String category;
  final Duration duration;
  final Money? price;

  /// "a partir de": the price changes with the option.
  final bool priceFrom;

  /// What the options are about ("Comprimento do cabelo").
  final String? optionsTitle;
  final List<BookableOption> variants;
  final List<BookableOption> addons;
  final List<BookableStaff> staff;

  /// The professionals who do it now.
  List<BookableStaff> get activeStaff => [
    for (final person in staff)
      if (person.active) person,
  ];
}

/// What "Marcar" needs to know about the salon and who is booking.
class BookingCatalog {
  const BookingCatalog({
    required this.zone,
    required this.role,
    this.ownStaffMemberId,
    this.services = const [],
  });

  final EstablishmentTimeZone zone;
  final MembershipRole role;

  /// Her professional record, when she is one.
  final String? ownStaffMemberId;

  /// The services on the air, in the order of the salon.
  final List<BookableService> services;

  /// A professional books only in her own agenda (FR-001).
  bool get onlyOwnAgenda => role == MembershipRole.professional;

  /// "Sem preferência" is for the owner and the management (FR-001).
  bool get canChooseNoPreference => !onlyOwnAgenda;

  /// What she can book: every service, or for a professional only the
  /// ones she does (her own agenda).
  List<BookableService> get bookableServices => [
    for (final service in services)
      if (!onlyOwnAgenda ||
          service.activeStaff.any((s) => s.id == ownStaffMemberId))
        service,
  ];

  BookableService? serviceById(String id) {
    for (final service in services) {
      if (service.id == id) return service;
    }
    return null;
  }

  /// Every professional who does a service, once, in the order seen.
  List<BookableStaff> get staff {
    final seen = <String, BookableStaff>{};
    for (final service in services) {
      for (final person in service.staff) {
        seen.putIfAbsent(person.id, () => person);
      }
    }
    return seen.values.toList();
  }
}

/// One service of the booking: the option, the add-ons and who does it
/// (null is "Sem preferência").
class BookingLine {
  const BookingLine({
    required this.service,
    this.variantId,
    this.addonIds = const {},
    this.staffMemberId,
  });

  /// The most services in one booking (spec 005, R5).
  static const int maxLines = 5;

  final BookableService service;
  final String? variantId;
  final Set<String> addonIds;
  final String? staffMemberId;

  BookableOption? get variant {
    for (final option in service.variants) {
      if (option.id == variantId) return option;
    }
    return null;
  }

  List<BookableOption> get addons => [
    for (final addon in service.addons)
      if (addonIds.contains(addon.id)) addon,
  ];

  /// Whether an option is still to be chosen.
  bool get needsVariant => service.variants.isNotEmpty && variant == null;

  /// How long it takes, with the option and the add-ons.
  Duration get duration =>
      (variant?.duration ?? service.duration) +
      addons.fold(
        Duration.zero,
        (sum, addon) => sum + (addon.duration ?? Duration.zero),
      );

  /// What it costs, with the option and the add-ons; null when unknown.
  Money? get price {
    final base = variant?.price ?? service.price;
    if (base == null) return null;
    return addons.fold<Money>(
      base,
      (sum, addon) => addon.price == null ? sum : sum + addon.price!,
    );
  }

  String? get staffName {
    for (final person in service.staff) {
      if (person.id == staffMemberId) return person.name;
    }
    return null;
  }

  BookingLine copyWith({
    String? variantId,
    Set<String>? addonIds,
    String? Function()? staffMemberId,
  }) => BookingLine(
    service: service,
    variantId: variantId ?? this.variantId,
    addonIds: addonIds ?? this.addonIds,
    staffMemberId: staffMemberId == null ? this.staffMemberId : staffMemberId(),
  );
}

/// How free a day is (`get_availability_month`, `level`).
enum DayLevel { available, few, full, closed }

/// The days of a month for the services chosen.
class MonthAvailability {
  const MonthAvailability({
    required this.year,
    required this.month,
    this.days = const {},
    this.hasPrevious = false,
    this.hasNext = false,
  });

  final int year;
  final int month;

  /// By day of the month; a day missing reads as closed.
  final Map<int, DayLevel> days;
  final bool hasPrevious;
  final bool hasNext;

  DayLevel levelOf(int day) => days[day] ?? DayLevel.closed;
}

/// The hour and minute of a fit-in, typed by the salon, in its own clock
/// (never converted by the computer's zone).
@immutable
class FitInTime {
  const FitInTime(this.hour, this.minute);

  final int hour;
  final int minute;

  /// `08:30`.
  String get label =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// `08:30:00`, as `time` in Postgres.
  String get iso => '$label:00';

  @override
  bool operator ==(Object other) =>
      other is FitInTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// A fit-in: the day and the time of the salon, and whether she already
/// confirmed "Marcar mesmo assim?" (FR-007, FR-008).
class FitInRequest {
  const FitInRequest({
    required this.date,
    required this.time,
    this.confirmOutsideHours = false,
  });

  final SalonDate date;
  final FitInTime time;
  final bool confirmOutsideHours;
}

/// What is sent to book: a free slot ([startsAt]) or a fit-in ([fitIn]).
class BookingSubmission {
  const BookingSubmission({
    required this.establishmentId,
    required this.clientId,
    required this.lines,
    required this.requestId,
    this.startsAt,
    this.fitIn,
    this.staffNote,
  }) : assert((startsAt == null) != (fitIn == null), 'a free slot or a fit-in');

  final String establishmentId;
  final String clientId;
  final List<BookingLine> lines;

  /// One per review: the same id again after a failed connection or the
  /// confirmation, so the database never books twice (FR-005).
  final String requestId;
  final DateTime? startsAt;
  final FitInRequest? fitIn;
  final String? staffNote;
}

/// A professional out of her working hours on the fit-in.
class OutsideHoursStaff {
  const OutsideHoursStaff({
    required this.staffMemberId,
    required this.name,
    this.closedDay = false,
  });

  final String staffMemberId;
  final String name;

  /// The salon does not open on that day ("O salão não abre neste dia").
  final bool closedDay;
}

/// How sending a booking ended.
sealed class BookingOutcome {
  const BookingOutcome();
}

/// Booked: the detail of the appointment.
final class BookingDone extends BookingOutcome {
  const BookingDone(this.appointment);

  final SalonAppointment appointment;
}

/// Outside the working hours or on a closed day: the database asks for the
/// confirmation (`outside_hours`); nothing was booked.
final class BookingNeedsConfirmation extends BookingOutcome {
  const BookingNeedsConfirmation(this.staff);

  final List<OutsideHoursStaff> staff;

  bool get closedDay => staff.any((person) => person.closedDay);
}

/// Something is in the way of the fit-in (`agenda_conflict`); of another
/// salon only "Ocupado".
final class BookingConflict extends BookingOutcome {
  const BookingConflict(this.items);

  final List<AgendaConflictItem> items;
}

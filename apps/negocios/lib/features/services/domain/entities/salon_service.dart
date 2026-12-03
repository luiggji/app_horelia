import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:meta/meta.dart';

/// How the client sees the price (spec 004, `price_mode`).
enum PriceMode {
  /// "R$ 70,00".
  fixed,

  /// "a partir de R$ 180,00".
  from,

  /// "Sob avaliação": no price.
  onEvaluation,
}

/// The situation the salon gives a service. Deleted services never come.
enum ServiceStatus { active, paused }

/// Why the client may not see a service that is active.
enum ServiceWarning {
  /// No active professional does it: the client does not see it.
  noStaff,

  /// Whoever does it has no work schedule on any day.
  noSchedule,
}

/// A niche of Horélia: the category of a service.
@immutable
class Niche {
  const Niche({required this.id, required this.name, this.code});

  final String id;
  final String name;
  final String? code;

  @override
  bool operator ==(Object other) =>
      other is Niche && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// A kind of service of a niche ("Escova" in Cabelo).
@immutable
class ServiceType {
  const ServiceType({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is ServiceType && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Taken down by Horélia, with the reason told to the salon (FR-015).
@immutable
class TakenDown {
  const TakenDown({required this.reason, this.at});

  final String reason;
  final DateTime? at;

  @override
  bool operator ==(Object other) =>
      other is TakenDown && other.reason == reason && other.at == at;

  @override
  int get hashCode => Object.hash(reason, at);
}

/// A professional of the salon, as the services show her.
@immutable
class ServiceStaff {
  const ServiceStaff({
    required this.id,
    required this.displayName,
    this.active = true,
    this.roleShort,
  });

  final String id;
  final String displayName;
  final bool active;

  /// "Cabeleireira".
  final String? roleShort;

  @override
  bool operator ==(Object other) =>
      other is ServiceStaff &&
      other.id == id &&
      other.displayName == displayName &&
      other.active == active &&
      other.roleShort == roleShort;

  @override
  int get hashCode => Object.hash(id, displayName, active, roleShort);
}

/// An option (the client picks one) or an add-on (she adds any).
@immutable
class ServiceItem {
  const ServiceItem({required this.name, this.id, this.duration, this.price});

  /// Null for one not saved yet.
  final String? id;
  final String name;
  final Duration? duration;
  final Money? price;

  ServiceItem copyWith({String? name, Duration? duration, Money? price}) =>
      ServiceItem(
        id: id,
        name: name ?? this.name,
        duration: duration ?? this.duration,
        price: price ?? this.price,
      );

  @override
  bool operator ==(Object other) =>
      other is ServiceItem &&
      other.id == id &&
      other.name == name &&
      other.duration == duration &&
      other.price == price;

  @override
  int get hashCode => Object.hash(id, name, duration, price);
}

/// A service of the salon (`get_salon_services`). The detail fields come
/// only when it is read alone, for the form.
@immutable
class SalonService {
  const SalonService({
    required this.id,
    required this.name,
    required this.nicheId,
    this.serviceType,
    this.status = ServiceStatus.active,
    this.takenDown,
    this.priceMode = PriceMode.fixed,
    this.price,
    this.duration,
    this.hasPhoto = false,
    this.staff = const [],
    this.warnings = const {},
    this.description,
    this.preparationNote,
    this.optionsTitle,
    this.buffer = Duration.zero,
    this.maintenanceCycleDays,
    this.variants = const [],
    this.addons = const [],
  });

  final String id;
  final String name;
  final String nicheId;
  final ServiceType? serviceType;
  final ServiceStatus status;
  final TakenDown? takenDown;
  final PriceMode priceMode;

  /// The price, or the "a partir de" price; null "sob avaliação" or with
  /// options.
  final Money? price;
  final Duration? duration;
  final bool hasPhoto;

  /// Who does it.
  final List<ServiceStaff> staff;
  final Set<ServiceWarning> warnings;

  final String? description;

  /// "Antes de vir".
  final String? preparationNote;

  /// The question that presents the options.
  final String? optionsTitle;

  /// Cleaning time after it.
  final Duration buffer;
  final int? maintenanceCycleDays;
  final List<ServiceItem> variants;
  final List<ServiceItem> addons;

  /// Whether the client sees it in the salon's profile.
  bool get visibleToClient =>
      status == ServiceStatus.active &&
      takenDown == null &&
      !warnings.contains(ServiceWarning.noStaff);
}

/// The services of one niche, in the order the client sees them.
@immutable
class ServiceCategory {
  const ServiceCategory({required this.niche, this.services = const []});

  final Niche niche;
  final List<SalonService> services;
}

/// What NGW-07 shows: the services by category and what she may change.
@immutable
class SalonServices {
  const SalonServices({
    required this.zone,
    this.canEdit = false,
    this.status,
    this.categories = const [],
  });

  /// The salon's zone (`establishment.timezone`).
  final EstablishmentTimeZone zone;

  /// The database says she may change the services (FR-005).
  final bool canEdit;
  final EstablishmentStatus? status;
  final List<ServiceCategory> categories;

  List<SalonService> get all => [
    for (final category in categories) ...category.services,
  ];

  bool get isEmpty => all.isEmpty;

  int get visibleCount => all.where((s) => s.visibleToClient).length;

  /// The service [id], or null when it is not in the salon (or deleted).
  SalonService? byId(String id) {
    for (final service in all) {
      if (service.id == id) return service;
    }
    return null;
  }

  /// The category that holds [serviceId].
  ServiceCategory? categoryOf(String serviceId) {
    for (final category in categories) {
      if (category.services.any((s) => s.id == serviceId)) return category;
    }
    return null;
  }
}

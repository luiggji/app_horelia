import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:meta/meta.dart';

/// What the form holds before it is saved (`save_service` and
/// `set_service_staff`). One price and one duration for any professional
/// (FR-011): there is no price per professional.
@immutable
class ServiceDraft {
  const ServiceDraft({
    this.id,
    this.nicheId,
    this.serviceTypeId,
    this.name = '',
    this.priceMode = PriceMode.fixed,
    this.price,
    this.duration,
    this.optionsTitle = '',
    this.variants = const [],
    this.addons = const [],
    this.description = '',
    this.preparationNote = '',
    this.buffer = Duration.zero,
    this.maintenanceCycleDays,
    this.staffIds = const {},
  });

  /// The draft of [service], as saved.
  factory ServiceDraft.of(SalonService service) => ServiceDraft(
    id: service.id,
    nicheId: service.nicheId,
    serviceTypeId: service.serviceType?.id,
    name: service.name,
    priceMode: service.priceMode,
    price: service.price,
    duration: service.duration,
    optionsTitle: service.optionsTitle ?? '',
    variants: service.variants,
    addons: service.addons,
    description: service.description ?? '',
    preparationNote: service.preparationNote ?? '',
    buffer: service.buffer,
    maintenanceCycleDays: service.maintenanceCycleDays,
    staffIds: {for (final staff in service.staff) staff.id},
  );

  /// Null for a new service.
  final String? id;
  final String? nicheId;
  final String? serviceTypeId;
  final String name;
  final PriceMode priceMode;
  final Money? price;
  final Duration? duration;
  final String optionsTitle;
  final List<ServiceItem> variants;
  final List<ServiceItem> addons;
  final String description;
  final String preparationNote;
  final Duration buffer;
  final int? maintenanceCycleDays;

  /// Who does it.
  final Set<String> staffIds;

  bool get isNew => id == null;

  static const Object _keep = Object();

  ServiceDraft copyWith({
    Object? nicheId = _keep,
    Object? serviceTypeId = _keep,
    String? name,
    PriceMode? priceMode,
    Object? price = _keep,
    Object? duration = _keep,
    String? optionsTitle,
    List<ServiceItem>? variants,
    List<ServiceItem>? addons,
    String? description,
    String? preparationNote,
    Duration? buffer,
    Object? maintenanceCycleDays = _keep,
    Set<String>? staffIds,
  }) => ServiceDraft(
    id: id,
    nicheId: identical(nicheId, _keep) ? this.nicheId : nicheId as String?,
    serviceTypeId: identical(serviceTypeId, _keep)
        ? this.serviceTypeId
        : serviceTypeId as String?,
    name: name ?? this.name,
    priceMode: priceMode ?? this.priceMode,
    price: identical(price, _keep) ? this.price : price as Money?,
    duration: identical(duration, _keep)
        ? this.duration
        : duration as Duration?,
    optionsTitle: optionsTitle ?? this.optionsTitle,
    variants: variants ?? this.variants,
    addons: addons ?? this.addons,
    description: description ?? this.description,
    preparationNote: preparationNote ?? this.preparationNote,
    buffer: buffer ?? this.buffer,
    maintenanceCycleDays: identical(maintenanceCycleDays, _keep)
        ? this.maintenanceCycleDays
        : maintenanceCycleDays as int?,
    staffIds: staffIds ?? this.staffIds,
  );

  @override
  bool operator ==(Object other) =>
      other is ServiceDraft &&
      other.id == id &&
      other.nicheId == nicheId &&
      other.serviceTypeId == serviceTypeId &&
      other.name == name &&
      other.priceMode == priceMode &&
      other.price == price &&
      other.duration == duration &&
      other.optionsTitle == optionsTitle &&
      _sameItems(other.variants, variants) &&
      _sameItems(other.addons, addons) &&
      other.description == description &&
      other.preparationNote == preparationNote &&
      other.buffer == buffer &&
      other.maintenanceCycleDays == maintenanceCycleDays &&
      other.staffIds.length == staffIds.length &&
      other.staffIds.containsAll(staffIds);

  @override
  int get hashCode => Object.hash(
    id,
    nicheId,
    serviceTypeId,
    name,
    priceMode,
    price,
    duration,
    optionsTitle,
    Object.hashAll(variants),
    Object.hashAll(addons),
    description,
    preparationNote,
    buffer,
    maintenanceCycleDays,
    Object.hashAllUnordered(staffIds),
  );
}

bool _sameItems(List<ServiceItem> a, List<ServiceItem> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

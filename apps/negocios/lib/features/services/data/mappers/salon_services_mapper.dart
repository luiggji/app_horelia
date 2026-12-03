import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/services/data/models/salon_services_dto.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';

/// Between the service functions and the entities. Rows that cannot be
/// read are left out; the salon's zone falls back to São Paulo time.
abstract final class SalonServicesMapper {
  static PriceMode _priceMode(String? code) => switch (code) {
    'from' => PriceMode.from,
    'on_evaluation' => PriceMode.onEvaluation,
    _ => PriceMode.fixed,
  };

  /// The wire name of [mode].
  static String priceModeCode(PriceMode mode) => switch (mode) {
    PriceMode.fixed => 'fixed',
    PriceMode.from => 'from',
    PriceMode.onEvaluation => 'on_evaluation',
  };

  /// The wire name of [status].
  static String statusCode(ServiceStatus status) => switch (status) {
    ServiceStatus.active => 'active',
    ServiceStatus.paused => 'paused',
  };

  static EstablishmentStatus? _establishmentStatus(String? code) =>
      switch (code) {
        'draft' => EstablishmentStatus.draft,
        'pending_review' => EstablishmentStatus.pendingReview,
        'approved' => EstablishmentStatus.approved,
        'suspended' => EstablishmentStatus.suspended,
        'closed' => EstablishmentStatus.closed,
        _ => null,
      };

  static ServiceItem? _item(ServiceItemDto dto) {
    final name = dto.name;
    if (name == null) return null;
    return ServiceItem(
      id: dto.id,
      name: name,
      duration: dto.durationMinutes == null
          ? null
          : Duration(minutes: dto.durationMinutes!),
      price: dto.priceCents == null ? null : Money.fromCents(dto.priceCents!),
    );
  }

  static ServiceStaff? staff(ServiceStaffDto dto) {
    final id = dto.id;
    final name = dto.displayName;
    if (id == null || name == null) return null;
    return ServiceStaff(
      id: id,
      displayName: name,
      active: dto.active,
      roleShort: dto.roleShort,
    );
  }

  static SalonService? service(SalonServiceDto dto, String nicheId) {
    final id = dto.id;
    final name = dto.name;
    if (id == null || name == null || dto.status == 'deleted') return null;
    final mode = _priceMode(dto.priceMode);
    final cents = mode == PriceMode.from
        ? dto.priceFromCents ?? dto.priceCents
        : dto.priceCents;
    return SalonService(
      id: id,
      name: name,
      nicheId: nicheId,
      serviceType: dto.serviceTypeId == null
          ? null
          : ServiceType(
              id: dto.serviceTypeId!,
              name: dto.serviceTypeName ?? '',
            ),
      status: dto.status == 'paused'
          ? ServiceStatus.paused
          : ServiceStatus.active,
      takenDown: dto.takenDownReason == null
          ? null
          : TakenDown(reason: dto.takenDownReason!, at: dto.takenDownAt),
      priceMode: mode,
      price: mode == PriceMode.onEvaluation || cents == null
          ? null
          : Money.fromCents(cents),
      duration: dto.durationMinutes == null
          ? null
          : Duration(minutes: dto.durationMinutes!),
      hasPhoto: dto.photoPath != null,
      staff: [for (final item in dto.staff) ?staff(item)],
      warnings: {
        for (final code in dto.warnings)
          if (code == 'no_staff')
            ServiceWarning.noStaff
          else if (code == 'no_schedule')
            ServiceWarning.noSchedule,
      },
      description: dto.description,
      preparationNote: dto.preparationNote,
      optionsTitle: dto.optionsTitle,
      buffer: Duration(minutes: dto.bufferAfterMinutes ?? 0),
      maintenanceCycleDays: dto.maintenanceCycleDays,
      variants: [for (final item in dto.variants) ?_item(item)],
      addons: [for (final item in dto.addons) ?_item(item)],
    );
  }

  static SalonServices services(SalonServicesDto dto) => SalonServices(
    zone: dto.timezone == null
        ? EstablishmentTimeZone.saoPaulo
        : EstablishmentTimeZone.parse(dto.timezone!).valueOrNull ??
              EstablishmentTimeZone.saoPaulo,
    canEdit: dto.canEdit,
    status: _establishmentStatus(dto.status),
    categories: [
      for (final category in dto.categories)
        if (category.nicheId != null && category.nicheName != null)
          ServiceCategory(
            niche: Niche(
              id: category.nicheId!,
              name: category.nicheName!,
              code: category.nicheSlug,
            ),
            services: [
              for (final item in category.services)
                ?service(item, category.nicheId!),
            ],
          ),
    ],
  );

  static Map<String, Object?> _itemJson(ServiceItem item) => {
    'id': item.id,
    'name': item.name.trim(),
    'duration_minutes': item.duration?.inMinutes,
    'price_cents': item.price?.cents,
  };

  static String? _text(String value) {
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  /// The `p_service` of `save_service` (spec 004, contracts/rpc.md). The
  /// price goes as the form has it; the database refuses what does not fit
  /// the mode (rule 17).
  static Map<String, Object?> draft(ServiceDraft draft) {
    final withOptions = draft.variants.isNotEmpty;
    return {
      'id': ?draft.id,
      'service_type_id': draft.serviceTypeId,
      'name': draft.name.trim(),
      'description': _text(draft.description),
      'preparation_note': _text(draft.preparationNote),
      'price_mode': priceModeCode(draft.priceMode),
      'price_cents': withOptions ? null : draft.price?.cents,
      'duration_minutes': withOptions ? null : draft.duration?.inMinutes,
      'options_title': withOptions ? _text(draft.optionsTitle) : null,
      'buffer_after_minutes': draft.buffer.inMinutes,
      'maintenance_cycle_days': draft.maintenanceCycleDays,
      'variants': [for (final item in draft.variants) _itemJson(item)],
      'addons': [for (final item in draft.addons) _itemJson(item)],
    };
  }

  /// The niches of the platform table, active only.
  static List<Niche> niches(Object? rows) => [
    for (final row in JsonReader.list(rows))
      if (JsonReader.map(row) case final map
          when map['id'] is String && map['name'] is String)
        Niche(
          id: map['id'] as String,
          name: map['name'] as String,
          code: JsonReader.string(map['code']),
        ),
  ];

  /// The kinds of service of the platform table.
  static List<ServiceType> serviceTypes(Object? rows) => [
    for (final row in JsonReader.list(rows))
      if (JsonReader.map(row) case final map
          when map['id'] is String && map['name'] is String)
        ServiceType(id: map['id'] as String, name: map['name'] as String),
  ];

  /// The team of `get_salon_team`, for "Quem faz".
  static List<ServiceStaff> team(Object? json) => [
    for (final row in JsonReader.list(JsonReader.map(json)['staff']))
      ?staff(ServiceStaffDto.fromJson(row)),
  ];
}

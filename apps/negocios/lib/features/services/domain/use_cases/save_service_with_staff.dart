import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';

/// A service saved: its [id] and, when "quem faz" failed after the
/// service was saved, why ([staffFailure]); the form then keeps the id, so
/// trying again never creates it twice.
class SavedService {
  const SavedService(this.id, {this.staffFailure});

  final String id;
  final AppFailure? staffFailure;
}

/// Saves a service and who does it, in this order (spec 009, T054; a use
/// case because it joins two writes): the service first, so a new one has
/// its id; then "quem faz" when it changed. [priceChange] tells whether the
/// preview `service_update` comes first (FR-012).
class SaveServiceWithStaff {
  const SaveServiceWithStaff(this._services);

  final SalonServicesRepository _services;

  /// The change of price or duration from [saved] to [draft], or null when
  /// none (a new service never has one: nothing is booked yet).
  ServiceUpdateChange? priceChange(SalonService? saved, ServiceDraft draft) {
    if (saved == null || draft.id == null) return null;
    final price = draft.price != saved.price ? draft.price : null;
    final duration = draft.duration != saved.duration ? draft.duration : null;
    List<ServiceItemChange> items(
      List<ServiceItem> before,
      List<ServiceItem> after,
    ) => [
      for (final item in after)
        if (item.id != null)
          for (final old in before.where((o) => o.id == item.id))
            if (old.price != item.price || old.duration != item.duration)
              ServiceItemChange(
                id: item.id!,
                price: old.price != item.price ? item.price : null,
                duration: old.duration != item.duration ? item.duration : null,
              ),
    ];
    final variants = items(saved.variants, draft.variants);
    final addons = items(saved.addons, draft.addons);
    if (price == null &&
        duration == null &&
        variants.isEmpty &&
        addons.isEmpty) {
      return null;
    }
    return ServiceUpdateChange(
      serviceId: draft.id!,
      price: price,
      duration: duration,
      variants: variants,
      addons: addons,
    );
  }

  /// Saves [draft]; "quem faz" goes only when it differs from [saved]
  /// (always for a new service, when someone is marked).
  Future<Result<SavedService>> call(
    String establishmentId,
    ServiceDraft draft, {
    SalonService? saved,
  }) async {
    final result = await _services.save(establishmentId, draft);
    if (result case Failure(:final failure)) return Failure(failure);
    final id = result.valueOrNull!;
    final before = {
      for (final staff in saved?.staff ?? const <ServiceStaff>[]) staff.id,
    };
    final same =
        saved != null &&
        before.length == draft.staffIds.length &&
        before.containsAll(draft.staffIds);
    if (same || (saved == null && draft.staffIds.isEmpty)) {
      return Success(SavedService(id));
    }
    final staff = await _services.setStaff(id, draft.staffIds.toList());
    return Success(switch (staff) {
      Success() => SavedService(id),
      Failure(:final failure) => SavedService(id, staffFailure: failure),
    });
  }
}

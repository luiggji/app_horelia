import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/ui/view_models/services_state.dart';

/// NGW-07 (FR-009, FR-014): the services by category in the order the
/// client sees them; pausing and deleting (made by the preview sheet),
/// reactivating and moving up or down, one action at a time. After each
/// action the list is read again: the database decides (rule 17).
class ServicesViewModel extends Cubit<ServicesState> {
  ServicesViewModel(
    this._repository, {
    required this.establishmentId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const ServicesState.loading());

  final SalonServicesRepository _repository;
  final Analytics _analytics;
  final String establishmentId;

  /// An action is being sent: the others wait.
  bool get busy => switch (state) {
    ServicesSuccess(:final busyId) => busyId != null,
    _ => false,
  };

  SalonServices? get _services => switch (state) {
    ServicesSuccess(:final services) ||
    ServicesEmpty(:final services) => services,
    _ => null,
  };

  Future<void> load() async {
    emit(const ServicesState.loading());
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _shown(value),
      Failure(:final failure) => ServicesState.failure(failure),
    });
  }

  Future<void> retry() => load();

  ServicesState _shown(
    SalonServices services, {
    AppFailure? failure,
    MoveAnnouncement? moved,
  }) => services.isEmpty
      ? ServicesState.empty(services)
      : ServicesState.success(services, failure: failure, moved: moved);

  /// Reads the list again without the loading state; a failure keeps what
  /// is on screen with [failure].
  Future<void> _reload({AppFailure? failure, MoveAnnouncement? moved}) async {
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(_shown(value, failure: failure, moved: moved));
      case Failure(failure: final readFailure):
        final services = _services;
        emit(
          services == null
              ? ServicesState.failure(readFailure)
              : ServicesState.success(
                  services,
                  failure: failure ?? readFailure,
                ),
        );
    }
  }

  Future<Result<void>> _act(
    String id,
    Future<Result<void>> Function() act, {
    String? status,
  }) async {
    final services = _services;
    if (services == null || busy) return const Failure(UnexpectedFailure());
    emit(ServicesState.success(services, busyId: id));
    final result = await act();
    if (isClosed) return result;
    if (result.isSuccess && status != null) {
      // Only the new status (ADR-0023): never the name of the service.
      unawaited(
        _analytics.track(
          'catalog_service_status_changed',
          properties: {'status': status},
        ),
      );
    }
    await _reload(failure: result.failureOrNull);
    return result;
  }

  /// Pauses [serviceId]: the commit of the preview sheet.
  Future<Result<void>> pause(String serviceId) => _act(
    serviceId,
    () => _repository.setStatus(serviceId, ServiceStatus.paused),
    status: ServiceStatus.paused.name,
  );

  /// Deletes [serviceId], for good: the commit of the preview sheet.
  Future<Result<void>> delete(String serviceId) =>
      _act(serviceId, () => _repository.delete(serviceId), status: 'deleted');

  /// Puts a paused service back, in the same place of the order. A service
  /// taken down by Horélia is refused (`taken_down`, FR-015).
  Future<void> reactivate(String serviceId) => _act(
    serviceId,
    () => _repository.setStatus(serviceId, ServiceStatus.active),
    status: ServiceStatus.active.name,
  );

  /// Moves [serviceId] one place up ([delta] -1) or down (1) inside its
  /// category.
  Future<void> move(String serviceId, int delta) async {
    final services = _services;
    if (services == null || busy) return;
    final category = services.categoryOf(serviceId);
    if (category == null) return;
    final ids = [for (final s in category.services) s.id];
    final from = ids.indexOf(serviceId);
    final to = from + delta;
    if (to < 0 || to >= ids.length) return;
    ids
      ..removeAt(from)
      ..insert(to, serviceId);
    final name = services.byId(serviceId)!.name;
    emit(ServicesState.success(services, busyId: serviceId));
    final result = await _repository.reorder(
      establishmentId,
      category.niche.id,
      ids,
    );
    if (isClosed) return;
    await _reload(
      failure: result.failureOrNull,
      moved: result.isSuccess
          ? (name: name, position: to + 1, category: category.niche.name)
          : null,
    );
  }

  /// Moves the category [nicheId] one place up (-1) or down (1).
  Future<void> moveCategory(String nicheId, int delta) async {
    final services = _services;
    if (services == null || busy) return;
    final ids = [for (final c in services.categories) c.niche.id];
    final from = ids.indexOf(nicheId);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= ids.length) return;
    ids
      ..removeAt(from)
      ..insert(to, nicheId);
    await _act(
      nicheId,
      () => _repository.reorderCategories(establishmentId, ids),
    );
  }
}

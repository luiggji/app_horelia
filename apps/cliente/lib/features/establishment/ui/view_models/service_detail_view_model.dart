import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The screen of one service (CLI-21): its options, its extras and the price
/// of what is chosen.
class ServiceDetailViewModel extends Cubit<ServiceDetailState> {
  /// `chosen` is how the service is in the booking, when it is there: the
  /// screen opens with the same option and extras.
  ServiceDetailViewModel(this._places, {required this._serviceId, this._chosen})
    : super(const ServiceDetailState.initial());

  final PlaceRepository _places;
  final String _serviceId;
  final ServiceChoice? _chosen;

  /// Reads the service.
  Future<void> load() async {
    emit(const ServiceDetailState.loading());
    final result = await _places.getService(_serviceId);
    if (isClosed) return;
    final chosen = _chosen;
    emit(switch (result) {
      Success(:final value) => ServiceDetailState.success(
        choice: chosen != null && chosen.service.id == value.id
            ? chosen.copyWith(service: value)
            : ServiceChoice(service: value),
        alreadyChosen: chosen != null && chosen.service.id == value.id,
      ),
      Failure(:final failure) => ServiceDetailState.failure(failure),
    });
  }

  /// Chooses one of the options of the service.
  void selectOption(String optionId) {
    if (state case final ServiceDetailSuccess current) {
      emit(
        current.copyWith(choice: current.choice.copyWith(optionId: optionId)),
      );
    }
  }

  /// Adds an extra, or takes it out when it is there.
  void toggleAddOn(String addOnId) {
    if (state case final ServiceDetailSuccess current) {
      final chosen = current.choice.addOnIds;
      emit(
        current.copyWith(
          choice: current.choice.copyWith(
            addOnIds: chosen.contains(addOnId)
                ? [
                    for (final id in chosen)
                      if (id != addOnId) id,
                  ]
                : [...chosen, addOnId],
          ),
        ),
      );
    }
  }
}

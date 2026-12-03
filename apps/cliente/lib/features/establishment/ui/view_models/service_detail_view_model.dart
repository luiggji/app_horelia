import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Which service the screen is for: its id and the place of the address
/// (`/places/<slug>/services/<serviceId>`).
typedef ServiceDetailKey = ({String serviceId, String? slug});

/// The screen of one service (CLI-21): its options, its extras and the price
/// of what is chosen.
class ServiceDetailViewModel extends Cubit<ServiceDetailState> {
  /// `chosen` is how the service is in the booking, when it is there: the
  /// screen opens with the same option and extras. With `slug`, the service
  /// has to be of that place.
  ServiceDetailViewModel(
    this._places, {
    required this._serviceId,
    this._slug,
    this._chosen,
  }) : super(const ServiceDetailState.initial());

  final PlaceRepository _places;
  final String _serviceId;
  final String? _slug;
  final ServiceChoice? _chosen;

  /// Reads the service. Under the address of another place it does not
  /// exist there (rule 15): a link never shows the service of one place
  /// inside another.
  Future<void> load() async {
    emit(const ServiceDetailState.loading());
    final slug = _slug;
    final (result, place) = await (
      _places.getService(_serviceId),
      slug == null ? Future<Result<Place>?>.value() : _places.getPlace(slug),
    ).wait;
    if (isClosed) return;
    if (place case Failure(:final failure)) {
      return emit(ServiceDetailState.failure(failure));
    }
    if ((place, result)
        case (
          Success(value: final Place at),
          Success(value: final Service service),
        )
        when at.id != service.placeId) {
      return emit(const ServiceDetailState.failure(NotFoundFailure()));
    }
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

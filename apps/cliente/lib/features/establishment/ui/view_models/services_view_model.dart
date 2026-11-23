import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The "Serviços" tab of a place (CLI-20): its services by category.
class ServicesViewModel extends Cubit<ServicesState> {
  ServicesViewModel(this._places, {required this._placeId})
    : super(const ServicesState.initial());

  final PlaceRepository _places;
  final String _placeId;

  /// Reads the services of the place.
  Future<void> load() async {
    emit(const ServicesState.loading());
    final result = await _places.getServices(_placeId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) when value.isEmpty => const ServicesState.empty(),
      Success(:final value) => ServicesState.success(services: value),
      Failure(:final failure) => ServicesState.failure(failure),
    });
  }

  /// Shows only [category], or every category with null ("Todos").
  void selectCategory(String? category) {
    if (state case final ServicesSuccess current) {
      emit(current.copyWith(category: category));
    }
  }
}

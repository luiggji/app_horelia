import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The page of a professional (CLI-23) and of one photo of her work: who
/// she is, where she attends and what each photo shows.
class ProfessionalViewModel extends Cubit<ProfessionalState> {
  ProfessionalViewModel(
    this._places, {
    required this._slug,
    required this._professionalId,
  }) : super(const ProfessionalState.initial());

  final PlaceRepository _places;
  final String _slug;
  final String _professionalId;

  /// Reads the place, the professional and the services of the place.
  Future<void> load() async {
    emit(const ProfessionalState.loading());
    final Place place;
    switch (await _places.getPlace(_slug)) {
      case Success(:final value):
        place = value;
      case Failure(:final failure):
        if (!isClosed) emit(ProfessionalState.failure(failure));
        return;
    }
    if (isClosed) return;
    final (Result<Professional> who, Result<List<Service>> services) = await (
      _places.getProfessional(_professionalId),
      _places.getServices(place.id),
    ).wait;
    if (isClosed) return;
    emit(switch (who) {
      Failure(:final failure) => ProfessionalState.failure(failure),
      // Someone of another place does not show under this one.
      Success(:final value) when value.placeId != place.id =>
        const ProfessionalState.failure(NotFoundFailure()),
      Success(:final value) => ProfessionalState.success(
        place: place,
        professional: value,
        // Without the services the photos still show; they only lose the
        // shortcut to book the same.
        services: switch (services) {
          Success(:final value) => value,
          Failure() => const [],
        },
      ),
    });
  }
}

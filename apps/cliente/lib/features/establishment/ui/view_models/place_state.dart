import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

part 'place_state.freezed.dart';

/// The profile of a place. There is no empty state: a place that does not
/// exist is a failure (`NotFoundFailure`); what can be empty is each tab,
/// with its own ViewModel.
@freezed
sealed class PlaceState with _$PlaceState {
  /// Before the place is asked for.
  const factory PlaceState.initial() = PlaceInitial;

  /// Opening the place.
  const factory PlaceState.loading() = PlaceLoading;

  /// The place, and the services the client chose to book there (CLI-20
  /// seleção), in the order she chose them.
  const factory PlaceState.success({
    required Place place,
    @Default(<ServiceChoice>[]) List<ServiceChoice> selection,
  }) = PlaceSuccess;

  /// The place could not be opened.
  const factory PlaceState.failure(AppFailure failure) = PlaceFailure;
}

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

part 'professional_state.freezed.dart';

/// The page of a professional and the photos of her work (CLI-23). There is
/// no empty state: someone who does not attend there is a failure
/// (`NotFoundFailure`); a professional without photos is still a success.
@freezed
sealed class ProfessionalState with _$ProfessionalState {
  /// Before she is asked for.
  const factory ProfessionalState.initial() = ProfessionalInitial;

  /// Asking for her.
  const factory ProfessionalState.loading() = ProfessionalLoading;

  /// The professional, the place she attends at and its services, to tell
  /// which one each photo shows.
  const factory ProfessionalState.success({
    required Place place,
    required Professional professional,
    @Default(<Service>[]) List<Service> services,
  }) = ProfessionalSuccess;

  /// She could not be read.
  const factory ProfessionalState.failure(AppFailure failure) =
      ProfessionalFailure;
}

/// What the page shows of her photos.
extension ProfessionalShown on ProfessionalSuccess {
  /// The service a photo of her portfolio shows, when the place still has
  /// it.
  Service? serviceOf(PortfolioItem item) {
    for (final service in services) {
      if (service.id == item.serviceId) return service;
    }
    return null;
  }
}

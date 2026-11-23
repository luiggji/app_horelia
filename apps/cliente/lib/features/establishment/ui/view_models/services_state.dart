import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

part 'services_state.freezed.dart';

/// The "Serviços" tab of a place (CLI-20).
@freezed
sealed class ServicesState with _$ServicesState {
  /// Before the services are asked for.
  const factory ServicesState.initial() = ServicesInitial;

  /// Asking for the services.
  const factory ServicesState.loading() = ServicesLoading;

  /// The services of the place. [category] is the chip chosen above them;
  /// null shows every category ("Todos").
  const factory ServicesState.success({
    required List<Service> services,
    String? category,
  }) = ServicesSuccess;

  /// The place has no service to show yet.
  const factory ServicesState.empty() = ServicesEmpty;

  /// The services could not be read.
  const factory ServicesState.failure(AppFailure failure) = ServicesFailure;
}

/// What the tab shows of its services.
extension ServicesShown on ServicesSuccess {
  /// The categories of the place, in the order its services come.
  List<String> get categories {
    final seen = <String>[];
    for (final service in services) {
      if (!seen.contains(service.category)) seen.add(service.category);
    }
    return seen;
  }

  /// The services under each category, only the chosen one when there is
  /// one.
  List<(String, List<Service>)> get groups => [
    for (final name in categories)
      if (category == null || category == name)
        (
          name,
          [
            for (final service in services)
              if (service.category == name) service,
          ],
        ),
  ];
}

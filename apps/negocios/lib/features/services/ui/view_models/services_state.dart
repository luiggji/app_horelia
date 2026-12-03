import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';

part 'services_state.freezed.dart';

/// Where a service went after "Mover para cima" or "Mover para baixo",
/// for the screen reader ("Escova modelada agora é a 1ª de Cabelo").
typedef MoveAnnouncement = ({String name, int position, String category});

/// NGW-07, the services of the salon.
@freezed
sealed class ServicesState with _$ServicesState {
  const factory ServicesState.loading() = ServicesLoading;

  /// Could not read; offline told apart from an error (FR-050).
  const factory ServicesState.failure(AppFailure failure) = ServicesFailure;

  /// The salon has no services yet.
  const factory ServicesState.empty(SalonServices services) = ServicesEmpty;

  /// The list. [busyId]: the service (or category) being changed, which
  /// locks the other actions (rule 13). [failure]: the last action failed;
  /// the list is as the database has it.
  const factory ServicesState.success(
    SalonServices services, {
    String? busyId,
    AppFailure? failure,
    MoveAnnouncement? moved,
  }) = ServicesSuccess;
}

/// The failure says there is no connection.
extension ServicesFailureX on ServicesFailure {
  bool get offline => failure is NetworkFailure;
}

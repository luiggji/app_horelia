import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

part 'service_detail_state.freezed.dart';

/// The screen of one service (CLI-21). There is no empty state: a service
/// that does not exist is a failure (`NotFoundFailure`).
@freezed
sealed class ServiceDetailState with _$ServiceDetailState {
  /// Before the service is asked for.
  const factory ServiceDetailState.initial() = ServiceDetailInitial;

  /// Asking for the service.
  const factory ServiceDetailState.loading() = ServiceDetailLoading;

  /// The service as the client is choosing it. [alreadyChosen] says it was
  /// in the booking when the screen opened.
  const factory ServiceDetailState.success({
    required ServiceChoice choice,
    @Default(false) bool alreadyChosen,
  }) = ServiceDetailSuccess;

  /// The service could not be read.
  const factory ServiceDetailState.failure(AppFailure failure) =
      ServiceDetailFailure;
}

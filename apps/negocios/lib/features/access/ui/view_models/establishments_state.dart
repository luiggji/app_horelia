import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';

part 'establishments_state.freezed.dart';

/// NGW-02, choosing the salon.
@freezed
sealed class EstablishmentsState with _$EstablishmentsState {
  const factory EstablishmentsState.initial() = EstablishmentsInitial;

  const factory EstablishmentsState.loading() = EstablishmentsLoading;

  /// No salon and no invitation yet.
  const factory EstablishmentsState.empty() = EstablishmentsEmpty;

  const factory EstablishmentsState.failure(AppFailure failure) =
      EstablishmentsFailure;

  /// Only one salon and no invitation: straight to its agenda.
  const factory EstablishmentsState.single(String establishmentId) =
      EstablishmentsSingle;

  /// The list. [accepting] is the invitation being accepted (the list is
  /// locked meanwhile, rule 13); [acceptFailure] is why the last one failed;
  /// [joined] is the salon just joined, to open its agenda.
  const factory EstablishmentsState.success({
    required MyEstablishments data,
    String? accepting,
    AppFailure? acceptFailure,
    String? joined,
  }) = EstablishmentsSuccess;
}

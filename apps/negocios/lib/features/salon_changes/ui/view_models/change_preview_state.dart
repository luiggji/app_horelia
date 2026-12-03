import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';

part 'change_preview_state.freezed.dart';

/// The sheet "O que muda" (NGW-16).
@freezed
sealed class ChangePreviewState with _$ChangePreviewState {
  /// Asking the database what the change reaches.
  const factory ChangePreviewState.loading() = ChangePreviewLoading;

  /// The preview could not be read: the change is not made without it.
  const factory ChangePreviewState.failure(AppFailure failure) =
      ChangePreviewFailure;

  /// The preview, waiting for "Confirmar" (or "Entendi" when
  /// [ChangePreview.refused]). [changedMeanwhile]: an appointment was
  /// booked between the preview and the confirmation, and this is the new
  /// list (rule 17). [failure]: the confirmation failed; nothing changed.
  const factory ChangePreviewState.ready(
    ChangePreview preview, {
    @Default(false) bool changedMeanwhile,
    AppFailure? failure,
  }) = ChangePreviewReady;

  /// Making the change: everything waits (rule 13).
  const factory ChangePreviewState.confirming(ChangePreview preview) =
      ChangePreviewConfirming;

  /// Made. [direct]: it reached nothing and was made without the sheet.
  const factory ChangePreviewState.done(
    ChangePreview preview, {
    @Default(false) bool direct,
  }) = ChangePreviewDone;
}

/// The failure says there is no connection (FR-050).
extension ChangePreviewFailureX on ChangePreviewFailure {
  bool get offline => failure is NetworkFailure;
}

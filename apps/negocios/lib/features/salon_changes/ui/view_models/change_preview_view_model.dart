import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_state.dart';

/// Makes the change the preview was asked for (the feature's own action,
/// such as pausing a service).
typedef CommitChange = Future<Result<void>> Function();

/// What the sheet needs: the salon, the change and how to make it.
typedef ChangePreviewArgs = ({
  String establishmentId,
  ScheduleChange change,
  CommitChange commit,
});

/// The common confirmation "O que muda" (NGW-16, FR-003): asks the
/// database what [change] reaches, shows it, and makes it only on
/// "Confirmar". Reaching nothing, it is made at once, without the sheet. A
/// change the database will refuse only offers "Entendi". An appointment
/// booked between the preview and the confirmation (`agenda_conflict`)
/// brings the new list (rule 17).
class ChangePreviewViewModel extends Cubit<ChangePreviewState> {
  ChangePreviewViewModel(
    this._repository, {
    required this.establishmentId,
    required this.change,
    required this._commit,
    this._analytics = const DisabledAnalytics(),
  }) : super(const ChangePreviewState.loading());

  final ChangePreviewRepository _repository;
  final Analytics _analytics;
  final String establishmentId;
  final ScheduleChange change;
  final CommitChange _commit;

  /// Something is being sent: closing and the buttons wait (rule 13).
  bool get busy => state is ChangePreviewConfirming;

  /// Asks for the preview; reaching nothing, makes the change.
  Future<void> open() async {
    emit(const ChangePreviewState.loading());
    final result = await _repository.preview(establishmentId, change);
    if (isClosed) return;
    switch (result) {
      case Failure(:final failure):
        emit(ChangePreviewState.failure(failure));
      case Success(:final value) when value.reachesNothing:
        emit(ChangePreviewState.confirming(value));
        final made = await _commit();
        if (isClosed) return;
        emit(switch (made) {
          Success() => ChangePreviewState.done(value, direct: true),
          Failure(:final failure) => ChangePreviewState.ready(
            value,
            failure: failure,
          ),
        });
      case Success(:final value):
        _shown(value);
        emit(ChangePreviewState.ready(value));
    }
  }

  /// `kind` as the function writes it (`service_pause`).
  String get _kindCode => change.kind.name.replaceAllMapped(
    RegExp('[A-Z]'),
    (match) => '_${match[0]!.toLowerCase()}',
  );

  /// The sheet opened (ADR-0023): only the kind and the numbers, never a
  /// name, a price or an id (FR-049).
  void _shown(ChangePreview preview) => unawaited(
    _analytics.track(
      'change_preview_shown',
      properties: {
        'kind': _kindCode,
        'appointments_count': preview.appointmentsCount,
        'blocking': preview.blocking,
      },
    ),
  );

  /// Reads the preview again after a failure.
  Future<void> retry() => open();

  /// "Confirmar": once, never for a change that will be refused.
  Future<void> confirm() async {
    final current = state;
    if (current is! ChangePreviewReady || current.preview.refused) return;
    final preview = current.preview;
    emit(ChangePreviewState.confirming(preview));
    final made = await _commit();
    if (isClosed) return;
    switch (made) {
      case Success():
        unawaited(
          _analytics.track(
            'change_preview_confirmed',
            properties: {'kind': _kindCode},
          ),
        );
        emit(ChangePreviewState.done(preview));
      case Failure(:final ConflictFailure failure)
          when failure.code == ConflictCodes.agendaConflict:
        final again = await _repository.preview(establishmentId, change);
        if (isClosed) return;
        switch (again) {
          case Success(:final value):
            _shown(value);
            emit(ChangePreviewState.ready(value, changedMeanwhile: true));
          case Failure():
            emit(ChangePreviewState.ready(preview, failure: failure));
        }
      case Failure(:final failure):
        emit(ChangePreviewState.ready(preview, failure: failure));
    }
  }
}

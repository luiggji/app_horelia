import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/to_decide_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_state.dart';

/// NGW-17 (FR-013, P1-B): the future booked times a change of the salon
/// left with a mark. "Manter" takes one off the list until a new mark shows;
/// "Cancelar com aviso" is the cancellation by the salon of the agenda,
/// with its reason. One action at a time (rule 13); the database decides
/// (rule 17): a time someone else resolved first reads the list again.
class ToDecideViewModel extends Cubit<ToDecideState> {
  ToDecideViewModel(
    this._repository,
    this._agenda, {
    required this.establishmentId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const ToDecideState.loading());

  final ToDecideRepository _repository;
  final SalonAgendaRepository _agenda;
  final Analytics _analytics;
  final String establishmentId;

  /// The longest reason the agenda takes.
  static const int maxReasonLength = SalonConflictCodes.maxTextLength;

  /// An action is being sent: the others, the filter and the menu wait.
  bool get busy => switch (state) {
    ToDecideSuccess(:final busyId) => busyId != null,
    _ => false,
  };

  FlaggedAppointments? get _list => switch (state) {
    ToDecideSuccess(:final list) || ToDecideEmpty(:final list) => list,
    _ => null,
  };

  AppointmentFlag? get _filter => switch (state) {
    ToDecideSuccess(:final filter) => filter,
    _ => null,
  };

  /// How many times wait for a decision; null while it is not known.
  int? get total => _list?.total;

  Future<void> load() async {
    emit(const ToDecideState.loading());
    final result = await _repository.listFlagged(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _shown(value),
      Failure(:final failure) => ToDecideState.failure(failure),
    });
  }

  Future<void> retry() => load();

  /// Shows only the times with [flag] (null: all). A filter that no time
  /// carries any more falls back to all.
  void select(AppointmentFlag? flag) {
    final current = state;
    if (current is! ToDecideSuccess || busy) return;
    emit(_shown(current.list, filter: flag));
  }

  ToDecideState _shown(
    FlaggedAppointments list, {
    AppointmentFlag? filter,
    ToDecideOutcome? outcome,
    AppFailure? failure,
  }) {
    if (list.isEmpty) return ToDecideState.empty(list, outcome: outcome);
    final kept = filter != null && list.countOf(filter) > 0 ? filter : null;
    return ToDecideState.success(
      list,
      filter: kept,
      outcome: outcome,
      failure: failure,
    );
  }

  /// "Manter" [appointmentId]: once; a second tap does nothing.
  Future<void> keep(String appointmentId) async {
    final list = _list;
    if (list == null || busy || !list.has(appointmentId)) return;
    final filter = _filter;
    emit(
      ToDecideState.success(
        list,
        filter: filter,
        busyId: appointmentId,
        action: ToDecideAction.keeping,
      ),
    );
    final result = await _repository.keep(appointmentId);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          _shown(
            list.without(appointmentId),
            filter: filter,
            outcome: ToDecideOutcome.kept,
          ),
        );
      case Failure(:final failure):
        await _afterFailure(list, filter, failure, shown: true);
    }
  }

  /// "Cancelar com aviso" [appointmentId] with [reason], kept only in the
  /// history (spec 005, FR-025). The reason is checked before sending; the
  /// sheet keeps what was typed when this fails. Answers the failure, or
  /// null when it was cancelled (or resolved by someone else meanwhile).
  Future<AppFailure?> cancel(String appointmentId, String reason) async {
    final list = _list;
    if (list == null || busy || !list.has(appointmentId)) {
      return const UnexpectedFailure();
    }
    final clean = reason.trim();
    if (clean.isEmpty) {
      return const ConflictFailure(code: SalonConflictCodes.reasonRequired);
    }
    if (clean.length > maxReasonLength) {
      return const ConflictFailure(code: SalonConflictCodes.reasonTooLong);
    }
    final filter = _filter;
    emit(
      ToDecideState.success(
        list,
        filter: filter,
        busyId: appointmentId,
        action: ToDecideAction.cancelling,
      ),
    );
    final result = await _agenda.cancelBySalon(appointmentId, clean);
    if (isClosed) return result.failureOrNull;
    switch (result) {
      case Success():
        // The same events as the cancellation from the agenda, never the
        // reason (FR-049).
        _track('appointment_cancelled_by_salon');
        emit(
          _shown(
            list.without(appointmentId),
            filter: filter,
            outcome: ToDecideOutcome.cancelled,
          ),
        );
        return null;
      case Failure(:final failure):
        _track('appointment_cancel_failed', {
          'failure': failureEventName(failure),
        });
        // The sheet shows the failure, with the reason still typed.
        final resolved = await _afterFailure(
          list,
          filter,
          failure,
          shown: false,
        );
        return resolved ? null : failure;
    }
  }

  /// After a refused action: a time someone else resolved first (its
  /// status changed, or it is no longer on the list) reads the list again
  /// with the notice; anything else keeps the list, with the failure when
  /// [shown] (the cancellation shows it in its sheet instead). Answers
  /// whether it was resolved elsewhere.
  Future<bool> _afterFailure(
    FlaggedAppointments list,
    AppointmentFlag? filter,
    AppFailure failure, {
    required bool shown,
  }) async {
    final elsewhere =
        failure is ConflictFailure &&
            failure.code == SalonConflictCodes.invalidAppointmentStatus ||
        failure is NotFoundFailure;
    if (!elsewhere) {
      emit(
        ToDecideState.success(
          list,
          filter: filter,
          failure: shown ? failure : null,
        ),
      );
      return false;
    }
    final again = await _repository.listFlagged(establishmentId);
    if (isClosed) return true;
    emit(switch (again) {
      Success(:final value) => _shown(
        value,
        filter: filter,
        outcome: ToDecideOutcome.resolvedElsewhere,
      ),
      Failure() => ToDecideState.success(
        list,
        filter: filter,
        failure: shown ? failure : null,
      ),
    });
    return true;
  }

  void _track(String event, [Map<String, Object> properties = const {}]) =>
      unawaited(_analytics.track(event, properties: properties));
}

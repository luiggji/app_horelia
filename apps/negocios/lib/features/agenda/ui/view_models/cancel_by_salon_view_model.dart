import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_state.dart';

/// Cancels by the salon with the reason, required and kept only in the
/// history (FR-025). The client gets the neutral notice.
class CancelBySalonViewModel extends Cubit<CancelBySalonState> {
  CancelBySalonViewModel(
    this._repository, {
    required this.appointmentId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const CancelBySalonState.editing());

  final SalonAgendaRepository _repository;
  final Analytics _analytics;
  final String appointmentId;

  static const int maxLength = SalonConflictCodes.maxTextLength;

  /// The reason as typed.
  String get reason => switch (state) {
    CancelEditing(:final reason) || CancelSending(:final reason) => reason,
    CancelDone() => '',
  };

  /// Whether the reason can be sent.
  bool get canSend {
    final clean = reason.trim();
    return state is CancelEditing &&
        clean.isNotEmpty &&
        clean.length <= maxLength;
  }

  void edit(String value) {
    if (state is! CancelEditing) return;
    emit(CancelBySalonState.editing(reason: value));
  }

  /// Sends once; a second tap does nothing.
  Future<void> submit() async {
    if (!canSend) {
      if (state is CancelEditing && reason.trim().isEmpty) {
        emit(
          CancelBySalonState.editing(
            reason: reason,
            failure: const ConflictFailure(
              code: SalonConflictCodes.reasonRequired,
            ),
          ),
        );
      }
      return;
    }
    final typed = reason;
    emit(CancelBySalonState.sending(reason: typed));
    final result = await _repository.cancelBySalon(appointmentId, typed.trim());
    if (isClosed) return;
    // Never the reason: it is personal and stays in the history only.
    unawaited(switch (result) {
      Success() => _analytics.track('appointment_cancelled_by_salon'),
      Failure(:final failure) => _analytics.track(
        'appointment_cancel_failed',
        properties: {'failure': failureEventName(failure)},
      ),
    });
    switch (result) {
      case Success():
        emit(const CancelBySalonState.done());
      case Failure(:final ConflictFailure failure)
          when failure.code == SalonConflictCodes.invalidAppointmentStatus:
        // It started, or the client or someone of the salon acted first
        // (cancelled, completed, no show). Still locked, the appointment is
        // read again to tell which.
        final explained = await _explain(typed, failure);
        if (isClosed) return;
        emit(explained);
      case Failure(:final failure):
        emit(CancelBySalonState.editing(reason: typed, failure: failure));
    }
  }

  /// The refusal [failure] with the appointment as it is now; when it cannot
  /// be read, the refusal alone, as before.
  Future<CancelBySalonState> _explain(String typed, AppFailure failure) async {
    final current = await _repository.appointment(appointmentId);
    return switch (current) {
      Success(:final value) => CancelBySalonState.editing(
        reason: typed,
        failure: failure,
        refusal: switch (value.status) {
          AppointmentStatus.cancelledByClient =>
            CancelRefusal.cancelledByClient,
          AppointmentStatus.cancelledByEstablishment =>
            CancelRefusal.cancelledBySalon,
          AppointmentStatus.completed => CancelRefusal.completed,
          AppointmentStatus.noShow => CancelRefusal.noShow,
          AppointmentStatus.confirmed ||
          AppointmentStatus.attendanceConfirmed => CancelRefusal.alreadyStarted,
        },
        current: value,
      ),
      Failure() => CancelBySalonState.editing(reason: typed, failure: failure),
    };
  }
}

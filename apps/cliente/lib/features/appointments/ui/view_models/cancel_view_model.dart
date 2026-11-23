import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Cancelling an appointment (CLI-42). Whether the notice the place asks
/// for is over comes from the appointment and from the answer of the back
/// end, which has the last word: when it says the notice passed while the
/// sheet was open, the sheet changes to the late version.
class CancelViewModel extends Cubit<CancelState> {
  CancelViewModel(
    this._appointments,
    this._clock,
    this._id, {
    Appointment? appointment,
  }) : _known = appointment,
       super(const CancelState.initial());

  final AppointmentsRepository _appointments;
  final Clock _clock;
  final String _id;
  final Appointment? _known;

  /// Shows the appointment the screen before already had, or loads it.
  Future<void> load() async {
    final known = _known;
    if (known != null) {
      emit(_asking(known));
      return;
    }
    emit(const CancelState.loading());
    final result = await _appointments.get(_id);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _asking(value),
      Failure(:final failure) => CancelState.failure(failure),
    });
  }

  /// Picks why she cancels; the same one again takes it back.
  void selectReason(CancelReason reason) {
    final current = state;
    if (current is! CancelSuccess || current.submitting) return;
    emit(current.copyWith(reason: current.reason == reason ? null : reason));
  }

  /// Cancels the appointment.
  Future<void> cancel() async {
    final before = state;
    if (before is! CancelSuccess || before.submitting) return;
    emit(before.copyWith(submitting: true, failure: null));
    final result = await _appointments.cancel(
      _id,
      reason: before.reason,
      acceptLate: before.late,
    );
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => CancelState.done(appointment: value),
      Failure(
        failure: ConflictFailure(code: AppointmentConflicts.cancelNoticePassed),
      ) =>
        before.copyWith(
          late: true,
          canReschedule: before.appointment.lateRescheduleAvailable,
        ),
      Failure(:final failure) => before.copyWith(failure: failure),
    });
  }

  CancelState _asking(Appointment appointment) => CancelState.success(
    appointment: appointment,
    late: !appointment.isWithinNotice(_clock.nowUtc()),
    canReschedule: appointment.canReschedule(_clock.nowUtc()),
  );
}

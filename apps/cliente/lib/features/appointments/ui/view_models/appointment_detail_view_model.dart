import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// One appointment (CLI-41). It loads again when the appointment changes on
/// another screen: rescheduled, a new reminder, cancelled.
class AppointmentDetailViewModel extends Cubit<AppointmentDetailState> {
  AppointmentDetailViewModel(this._appointments, this._clock, this._id)
    : super(const AppointmentDetailState.initial()) {
    _changes = _appointments.watchChanges().listen(
      (_) => unawaited(_refresh()),
    );
  }

  final AppointmentsRepository _appointments;
  final Clock _clock;
  final String _id;
  late final StreamSubscription<void> _changes;

  bool _withinNotice(Appointment appointment) =>
      appointment.isWithinNotice(_clock.nowUtc());

  AppointmentDetailState _showing(Appointment appointment) =>
      AppointmentDetailState.success(
        appointment: appointment,
        withinNotice: _withinNotice(appointment),
        canReschedule: appointment.canReschedule(_clock.nowUtc()),
      );

  @override
  Future<void> close() async {
    await _changes.cancel();
    await super.close();
  }

  /// Loads the appointment, also to try again.
  Future<void> load() async {
    emit(const AppointmentDetailState.loading());
    final result = await _appointments.get(_id);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _showing(value),
      Failure(:final failure) => AppointmentDetailState.failure(failure),
    });
  }

  /// Tells the place she is coming.
  Future<void> confirmAttendance() async {
    final before = state;
    if (before is! AppointmentDetailSuccess || before.confirming) return;
    emit(before.copyWith(confirming: true, actionFailure: null));
    final result = await _appointments.confirmAttendance(_id);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _showing(value),
      Failure(:final failure) => before.copyWith(
        confirming: false,
        actionFailure: failure,
      ),
    });
  }

  /// After a change on another screen: the same appointment as it is now,
  /// without the loading state. A failure keeps what is on the screen.
  Future<void> _refresh() async {
    final before = state;
    if (before is! AppointmentDetailSuccess || before.confirming) return;
    final result = await _appointments.get(_id);
    if (isClosed) return;
    final current = state;
    if (current is! AppointmentDetailSuccess || current.confirming) return;
    if (result case Success(:final value)) {
      emit(
        current.copyWith(
          appointment: value,
          withinNotice: _withinNotice(value),
          canReschedule: value.canReschedule(_clock.nowUtc()),
        ),
      );
    }
  }
}

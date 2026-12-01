import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_state.dart';

/// NGW-04: the detail, the history and only the actions the server allows
/// now (`AppointmentActions`, rule 17), with "Concluir" and "Marcar falta".
/// Someone else of the salon acting first shows up through the agenda
/// signal: the detail is read again. The signal follows the topic the
/// viewer may listen to (policies.md): the whole salon for dona and
/// gerência, only her own agenda for a professional.
class SalonAppointmentViewModel extends Cubit<SalonAppointmentState> {
  SalonAppointmentViewModel(
    this._repository, {
    required this.establishmentId,
    required this.appointmentId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const SalonAppointmentState.loading());

  final SalonAgendaRepository _repository;
  final Analytics _analytics;
  final String establishmentId;
  final String appointmentId;

  StreamSubscription<void>? _signals;
  String? _watching;

  /// Reads the detail and, once [viewer] is known, follows the changes of
  /// the agenda (see [follow]).
  Future<void> load({AgendaViewer? viewer}) async {
    if (viewer != null) follow(viewer);
    emit(const SalonAppointmentState.loading());
    await _reload();
  }

  /// Follows the agenda topic [viewer] may listen to: `agenda:<salão>` for
  /// dona and gerência, `agenda:<salão>:<profissional>` for a professional.
  /// A professional without her record listens to nothing, since the
  /// salon topic would be refused. Calling again with the same viewer does
  /// nothing.
  void follow(AgendaViewer viewer) {
    if (isClosed) return;
    final staff = viewer.seesEveryone ? null : viewer.staffMemberId;
    final key = viewer.seesEveryone ? '*' : (staff ?? '');
    if (_watching == key) return;
    _watching = key;
    unawaited(_signals?.cancel());
    _signals = !viewer.seesEveryone && staff == null
        ? null
        : _repository
              .watchChanges(establishmentId, staffMemberId: staff)
              .listen((_) => unawaited(_reload()));
  }

  /// Shows [appointment], already read again by another action of this
  /// panel (a refused cancellation), without fetching it once more.
  void show(SalonAppointment appointment) {
    if (isClosed) return;
    if (state case SalonAppointmentSuccess(closing: _?)) return;
    if (appointment.establishmentId.isNotEmpty &&
        appointment.establishmentId != establishmentId) {
      return;
    }
    emit(SalonAppointmentState.success(appointment: appointment));
  }

  Future<void> _reload() async {
    if (state case SalonAppointmentSuccess(closing: _?)) return;
    final result = await _repository.appointment(appointmentId);
    if (isClosed) return;
    switch (result) {
      case Success(:final value)
          when value.establishmentId.isNotEmpty &&
              value.establishmentId != establishmentId:
        emit(const SalonAppointmentState.notFound());
      case Success(:final value):
        emit(SalonAppointmentState.success(appointment: value));
      case Failure(failure: NotFoundFailure() || PermissionFailure()):
        emit(const SalonAppointmentState.notFound());
      case Failure(:final failure):
        if (state is SalonAppointmentSuccess) return;
        emit(SalonAppointmentState.failure(failure));
    }
  }

  /// Completed or no-show, after the confirmation. A second tap does
  /// nothing; a refusal stays on the panel with the reason.
  Future<bool> finish(CloseOutcome outcome) async {
    final current = state;
    if (current is! SalonAppointmentSuccess || current.closing != null) {
      return false;
    }
    emit(current.copyWith(closing: outcome, closeFailure: null));
    final result = await _repository.close(appointmentId, outcome);
    if (isClosed) return false;
    final outcomeName = outcome == CloseOutcome.completed
        ? 'completed'
        : 'no_show';
    unawaited(switch (result) {
      Success() => _analytics.track(
        'appointment_closed',
        properties: {'outcome': outcomeName},
      ),
      Failure(:final failure) => _analytics.track(
        'appointment_close_failed',
        properties: {
          'outcome': outcomeName,
          'failure': failureEventName(failure),
        },
      ),
    });
    switch (result) {
      case Success():
        emit(current.copyWith(closing: null));
        await _reload();
        return true;
      case Failure(:final failure):
        emit(current.copyWith(closing: null, closeFailure: failure));
        return false;
    }
  }

  @override
  Future<void> close() async {
    await _signals?.cancel();
    await super.close();
  }
}

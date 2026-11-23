import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Agendamentos (CLI-40 and CLI-45): what is still to come, the waitlist and
/// what is over. Each list loads the first time its tab opens, and again
/// whenever an appointment changes somewhere else in the app.
class AppointmentsViewModel extends Cubit<AppointmentsState> {
  AppointmentsViewModel(
    this._appointments,
    AuthRepository auth, {
    AppointmentsTab tab = AppointmentsTab.upcoming,
  }) : super(AppointmentsState.initial(tab: tab)) {
    // The lists are of whoever is signed in: start over when that changes.
    _session = auth.watchSession().listen((_) {
      _generation++;
      _upcoming = null;
      _past = null;
      unawaited(load());
    });
    _changes = _appointments.watchChanges().listen(
      (_) => unawaited(_refresh()),
    );
  }

  final AppointmentsRepository _appointments;
  late final StreamSubscription<AuthSession> _session;
  late final StreamSubscription<void> _changes;

  UpcomingAppointments? _upcoming;
  List<Appointment>? _past;

  // Goes up when the session changes: an answer asked for before that is of
  // someone else's lists and is dropped.
  int _generation = 0;

  // Kept here, and not only in the state, so that changing tab or a refresh
  // while the confirmation is on its way does not lose it.
  String? _confirmingId;

  @override
  Future<void> close() async {
    await _session.cancel();
    await _changes.cancel();
    await super.close();
  }

  /// Loads the list of the current tab, also to try again.
  Future<void> load() => _load(state.tab);

  /// Shows the other list, loading it the first time.
  Future<void> selectTab(AppointmentsTab tab) async {
    if (tab == state.tab) return;
    if (state is AppointmentsSignedOut) {
      emit(AppointmentsState.signedOut(tab: tab));
      return;
    }
    if (_isLoaded(tab)) {
      emit(_showing(tab));
      return;
    }
    await _load(tab);
  }

  /// Tells the place she is coming to the appointment [id].
  Future<void> confirmAttendance(String id) async {
    final before = state;
    if (before is! AppointmentsSuccess || _confirmingId != null) return;
    _confirmingId = id;
    emit(before.copyWith(confirmingId: id, actionFailure: null));
    final result = await _appointments.confirmAttendance(id);
    _confirmingId = null;
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        _replace(value);
        emit(_showing(state.tab));
      case Failure(:final failure):
        final current = state;
        if (current is AppointmentsSuccess) {
          emit(current.copyWith(confirmingId: null, actionFailure: failure));
        }
    }
  }

  /// Takes her off the waitlist of [itemId]. Null when it worked.
  Future<AppFailure?> leaveWaitlist(String itemId) async {
    final result = await _appointments.leaveWaitlist(itemId);
    if (isClosed) return null;
    switch (result) {
      case Success():
        final upcoming = _upcoming;
        if (upcoming != null) {
          _upcoming = upcoming.copyWith(
            waitlist: [
              for (final item in upcoming.waitlist)
                if (item.id != itemId) item,
            ],
          );
          emit(_showing(state.tab));
        }
        return null;
      case Failure(:final failure):
        return failure;
    }
  }

  Future<void> _load(AppointmentsTab tab) async {
    final generation = _generation;
    emit(AppointmentsState.loading(tab: tab));
    final failure = await _fetch(tab);
    // Closed, the session changed (its own load is on the way), or she
    // moved to the other tab while this one loaded.
    if (isClosed ||
        generation != _generation ||
        state.tab != tab ||
        state is! AppointmentsLoading) {
      return;
    }
    emit(switch (failure) {
      null => _showing(tab),
      UnauthenticatedFailure() => AppointmentsState.signedOut(tab: tab),
      _ => AppointmentsState.failure(tab: tab, failure: failure),
    });
  }

  /// Fetches the list of [tab] into memory. Null when it worked. The answer
  /// of a session that is gone is not kept.
  Future<AppFailure?> _fetch(AppointmentsTab tab) async {
    final generation = _generation;
    switch (tab) {
      case AppointmentsTab.upcoming:
        final result = await _appointments.upcoming();
        if (generation != _generation) return null;
        if (result case Success(:final value)) _upcoming = value;
        return result.failureOrNull;
      case AppointmentsTab.past:
        final result = await _appointments.past();
        if (generation != _generation) return null;
        if (result case Success(:final value)) _past = value;
        return result.failureOrNull;
    }
  }

  /// After a change somewhere else: fetches again what was already loaded,
  /// without the loading state. A failure keeps what is on the screen.
  Future<void> _refresh() async {
    for (final tab in AppointmentsTab.values) {
      if (_isLoaded(tab)) await _fetch(tab);
    }
    if (isClosed) return;
    final current = state;
    final showsList =
        current is AppointmentsSuccess || current is AppointmentsEmpty;
    if (showsList && _isLoaded(current.tab)) emit(_showing(current.tab));
  }

  bool _isLoaded(AppointmentsTab tab) => switch (tab) {
    AppointmentsTab.upcoming => _upcoming != null,
    AppointmentsTab.past => _past != null,
  };

  AppointmentsState _showing(AppointmentsTab tab) {
    final upcoming = _upcoming ?? const UpcomingAppointments();
    final past = _past ?? const <Appointment>[];
    final isEmpty = switch (tab) {
      AppointmentsTab.upcoming => upcoming.isEmpty,
      AppointmentsTab.past => past.isEmpty,
    };
    return isEmpty
        ? AppointmentsState.empty(tab: tab)
        : AppointmentsState.success(
            tab: tab,
            upcoming: upcoming,
            past: past,
            confirmingId: _confirmingId,
          );
  }

  void _replace(Appointment appointment) {
    final upcoming = _upcoming;
    if (upcoming == null) return;
    _upcoming = upcoming.copyWith(
      appointments: [
        for (final item in upcoming.appointments)
          if (item.id == appointment.id) appointment else item,
      ],
    );
  }
}

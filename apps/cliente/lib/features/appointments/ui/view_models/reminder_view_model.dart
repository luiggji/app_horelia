import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_state.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';
import 'package:horelia_core/horelia_core.dart';

/// When the client is reminded of an appointment (CLI-46).
class ReminderViewModel extends Cubit<ReminderState> {
  ReminderViewModel(
    this._appointments,
    this._id, {
    Appointment? appointment,
    this._activeChannels,
  }) : _known = appointment,
       super(const ReminderState.initial());

  final AppointmentsRepository _appointments;

  /// The channels she really gets her notices by (`GetActiveChannels`,
  /// spec 006, FR-037); without it the sheet keeps the words of spec 002.
  final ActiveChannels? _activeChannels;
  final String _id;
  final Appointment? _known;

  static const ConflictFailure _notToCome = ConflictFailure(
    code: AppointmentConflicts.invalidStatus,
  );

  /// Shows the appointment the screen before already had, or loads it. One
  /// that is over or was cancelled (a link can name any) has no reminder
  /// (flow rule 15).
  Future<void> load() async {
    final known = _known;
    if (known != null) {
      emit(_choosing(known));
    } else {
      emit(const ReminderState.loading());
      final result = await _appointments.get(_id);
      if (isClosed) return;
      emit(switch (result) {
        Success(:final value) => _choosing(value),
        Failure(:final failure) => ReminderState.failure(failure),
      });
    }
    await _loadChannels();
  }

  /// The channels that are on, once the choices are on screen. When they
  /// do not load, only the list of the app, which is always on.
  Future<void> _loadChannels() async {
    final activeChannels = _activeChannels;
    if (activeChannels == null || state is! ReminderSuccess) return;
    final result = await activeChannels();
    if (isClosed) return;
    final current = state;
    if (current is! ReminderSuccess) return;
    emit(
      current.copyWith(
        channels: switch (result) {
          Success(:final value) => value,
          Failure() => const NotificationChannels(),
        },
      ),
    );
  }

  ReminderState _choosing(Appointment appointment) => appointment.isUpcoming
      ? ReminderState.success(
          appointment: appointment,
          lead: appointment.reminder,
        )
      : const ReminderState.failure(_notToCome);

  /// Picks when to be reminded.
  void select(ReminderLead lead) {
    final current = state;
    if (current is! ReminderSuccess || current.submitting) return;
    emit(current.copyWith(lead: lead));
  }

  /// Saves the choice.
  Future<void> save() async {
    final before = state;
    if (before is! ReminderSuccess || before.submitting) return;
    emit(before.copyWith(submitting: true, failure: null));
    final result = await _appointments.setReminder(_id, before.lead);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => ReminderState.done(appointment: value),
      // It started or was cancelled while she chose.
      Failure(:final ConflictFailure failure)
          when failure.code == AppointmentConflicts.invalidStatus =>
        ReminderState.failure(failure),
      Failure(:final failure) => before.copyWith(failure: failure),
    });
  }
}

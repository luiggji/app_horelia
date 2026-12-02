import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/content_skeleton.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/notifications/ui/widgets/reminder_sheet.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Lembrete (CLI-46), a sheet over the appointment: when she is reminded,
/// one choice among four.
class ReminderView extends StatelessWidget {
  const ReminderView({required this.id, this.appointment, super.key});

  final String id;

  /// The appointment, when the screen that opened the sheet already has it.
  final Appointment? appointment;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ReminderViewModel>(
        param1: id,
        param2: appointment,
      );
      unawaited(viewModel.load());
      return viewModel;
    },
    child: ReminderContent(id: id),
  );
}

class ReminderContent extends StatelessWidget {
  const ReminderContent({required this.id, super.key});

  final String id;

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : AppointmentRoute(id: id).go(context);

  /// The way out of a sheet opened by a link, with no screen below (flow
  /// rule 15): to the appointment, or to the list when it did not load.
  /// Null when there is a screen below: back, the scrim and the drag close
  /// it as before.
  VoidCallback? _exit(BuildContext context, {required bool loaded}) {
    // The navigator of the sheet: a sheet over any screen has one below.
    if (Navigator.canPop(context)) return null;
    return loaded
        ? () => AppointmentRoute(id: id).go(context)
        : () => const AppointmentsRoute().go(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ReminderViewModel, ReminderState>(
      listener: (context, state) {
        if (state is ReminderDone) _close(context);
      },
      // Saving: back, the scrim and dragging it down do not close the sheet
      // until it answers (flow rule 13). The sheet's own drag closes it
      // without asking PopScope, so a drag that starts on it is taken here.
      builder: (context, state) {
        final saving = state is ReminderSuccess && state.submitting;
        return PopScope(
          canPop: !saving,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: saving ? (_) {} : null,
            child: _sheet(context, l10n, state),
          ),
        );
      },
    );
  }

  Widget _sheet(
    BuildContext context,
    AppLocalizations l10n,
    ReminderState state,
  ) => switch (state) {
    ReminderInitial() || ReminderLoading() || ReminderDone() => HBottomSheet(
      children: [
        SizedBox(
          height: HoreliaSkeletonSizes.sheet,
          child: ContentSkeleton(
            label: l10n.loading,
            padding: const EdgeInsets.only(top: HoreliaSpacing.s12),
            blocks: const [
              SkeletonLine(
                widthFactor: 0.6,
                height: HoreliaSkeletonSizes.title,
              ),
              SizedBox(height: HoreliaSpacing.s12),
              SkeletonLine(widthFactor: 0.8),
              SizedBox(height: HoreliaSpacing.s20),
              HSkeleton(
                height: HoreliaSizes.listRow,
                borderRadius: HoreliaRadii.cardRadius,
              ),
              SizedBox(height: HoreliaSpacing.s8),
              HSkeleton(
                height: HoreliaSizes.listRow,
                borderRadius: HoreliaRadii.cardRadius,
              ),
            ],
          ),
        ),
      ],
    ),
    ReminderFailure(:final failure) => _failure(context, l10n, failure),
    ReminderSuccess() => _choices(context, l10n, state),
  };

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    // Over, cancelled or not hers: nothing to remind, and trying again would
    // not change it (flow rule 15).
    final gone = failure is NotFoundFailure;
    final notToCome =
        failure is ConflictFailure &&
        failure.code == AppointmentConflicts.invalidStatus;
    if (gone || notToCome) {
      return HBottomSheet(
        title: gone
            ? l10n.appointmentNotFoundTitle
            : l10n.reminderNotPossibleTitle,
        message: gone
            ? l10n.appointmentNotFoundMessage
            : l10n.reminderNotPossibleMessage,
        children: [
          const SizedBox(height: HoreliaSpacing.s24),
          HButton.primary(
            label: gone
                ? l10n.appointmentsSeeMine
                : l10n.rescheduleSeeAppointment,
            onPressed: gone
                ? () => const AppointmentsRoute().go(context)
                : () => _close(context),
          ),
        ],
      );
    }
    // Without an account no retry would work: the way on is to sign in.
    final guest = failure is UnauthenticatedFailure;
    final message = failureMessage(l10n, failure);
    return HBottomSheet(
      title: guest ? l10n.accountOnlyTitle : message.title,
      message: guest ? l10n.accountOnlyMessage : message.message,
      children: [
        const SizedBox(height: HoreliaSpacing.s24),
        HButton.primary(
          label: guest ? l10n.signInOrCreate : l10n.tryAgain,
          onPressed: guest
              ? () => openSignIn(
                  context,
                  onReturn: context.read<ReminderViewModel>().load,
                )
              : context.read<ReminderViewModel>().load,
        ),
        if (_exit(context, loaded: false) case final exit?)
          Center(
            child: HLink(label: l10n.close, onPressed: exit),
          ),
      ],
    );
  }

  Widget _choices(
    BuildContext context,
    AppLocalizations l10n,
    ReminderSuccess state,
  ) {
    final viewModel = context.read<ReminderViewModel>();
    final start = state.appointment.start;
    final failure = state.failure;
    return ReminderSheet(
      message: l10n.reminderFor(
        formatLongWeekdayDate(l10n, start),
        formatTime(start),
      ),
      lead: state.lead,
      onChanged: state.submitting ? null : viewModel.select,
      onSave: viewModel.save,
      saving: state.submitting,
      channels: state.channels,
      onClose: _exit(context, loaded: true),
      notice: failure == null
          ? null
          : actionFailureNotice(
              l10n,
              failure,
              lead: l10n.reminderFailedLead,
              message: l10n.appointmentTryAgainSoon,
            ),
    );
  }
}

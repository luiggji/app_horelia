import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/l10n/schedule_formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ReminderViewModel, ReminderState>(
      listener: (context, state) {
        if (state is ReminderDone) _close(context);
      },
      builder: (context, state) => switch (state) {
        ReminderInitial() ||
        ReminderLoading() ||
        ReminderDone() => HBottomSheet(
          children: [
            SizedBox(height: 200, child: HLoadingView(message: l10n.loading)),
          ],
        ),
        ReminderFailure(:final failure) => _failure(context, l10n, failure),
        ReminderSuccess() => _choices(context, l10n, state),
      },
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    final message = failureMessage(l10n, failure);
    return HBottomSheet(
      title: message.title,
      message: message.message,
      children: [
        const SizedBox(height: HoreliaSpacing.s24),
        HButton.primary(
          label: l10n.tryAgain,
          onPressed: context.read<ReminderViewModel>().load,
        ),
      ],
    );
  }

  Widget _choices(
    BuildContext context,
    AppLocalizations l10n,
    ReminderSuccess state,
  ) {
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<ReminderViewModel>();
    final start = state.appointment.start;
    final failure = state.failure;
    return HBottomSheet(
      title: l10n.reminderTitle,
      message: l10n.reminderFor(
        formatLongWeekdayDate(l10n, start),
        formatClock(start),
      ),
      children: [
        const SizedBox(height: HoreliaSpacing.s12),
        HOptionGroup<ReminderLead>(
          semanticLabel: l10n.reminderTitle,
          value: state.lead,
          onChanged: state.submitting ? null : viewModel.select,
          options: [
            for (final lead in ReminderLead.values)
              HOption(value: lead, label: l10n.reminderLead(lead.name)),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s8,
          children: [
            ExcludeSemantics(
              child: Icon(
                HoreliaIcons.notification,
                size: 18,
                color: colors.muted,
              ),
            ),
            Expanded(
              child: Text(
                l10n.reminderChannels,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
            ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          actionFailureNotice(
            l10n,
            failure,
            lead: l10n.reminderFailedLead,
            message: l10n.appointmentTryAgainSoon,
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s20),
        HButton.primary(
          label: state.submitting ? l10n.saving : l10n.save,
          loading: state.submitting,
          onPressed: viewModel.save,
        ),
      ],
    );
  }
}

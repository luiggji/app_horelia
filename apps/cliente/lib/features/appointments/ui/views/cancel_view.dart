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
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Cancelar (CLI-42), a sheet over the appointment, never a dry alert. The
/// main action is always the one that keeps the appointment; only the one
/// that cancels is red. After the notice the place asks for, the sheet warns
/// and offers to reschedule first.
class CancelView extends StatelessWidget {
  const CancelView({required this.id, this.appointment, super.key});

  final String id;

  /// The appointment, when the screen that opened the sheet already has it.
  final Appointment? appointment;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<CancelViewModel>(param1: id, param2: appointment);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: CancelContent(id: id, clock: getIt<Clock>()),
  );
}

class CancelContent extends StatelessWidget {
  const CancelContent({required this.id, required this.clock, super.key});

  final String id;

  /// "Now", for "hoje" and "amanhã" in the late version.
  final Clock clock;

  void _keep(BuildContext context) =>
      context.canPop() ? context.pop() : AppointmentRoute(id: id).go(context);

  /// Leaves the sheet for the reschedule screen.
  void _reschedule(BuildContext context) =>
      RescheduleRoute(id: id).pushReplacement(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<CancelViewModel, CancelState>(
      listener: (context, state) {
        // Cancelled: it is now among the past ones (CLI-40, Anteriores).
        // Horélia never deletes the event of the phone: she is reminded
        // (FR-071).
        if (state is CancelDone) {
          HToast.show(context, message: l10n.calendarAdjustAfterCancel);
          const AppointmentsRoute(past: true).go(context);
        }
        // A link to an appointment that is done or cancelled: its own
        // screen says what became of it.
        if (state is CancelSuccess && !state.appointment.isUpcoming) {
          AppointmentRoute(id: id).pushReplacement(context);
        }
      },
      // Cancelling: back, the scrim and dragging it down do not close the
      // sheet until it answers. The sheet's own drag closes it without
      // asking PopScope, so a drag that starts on it is taken here.
      builder: (context, state) {
        final submitting = state is CancelSuccess && state.submitting;
        final sheet = switch (state) {
          CancelInitial() ||
          CancelLoading() ||
          CancelDone() ||
          CancelSuccess(
            appointment: Appointment(isUpcoming: false),
          ) => HBottomSheet(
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
                    SkeletonLine(widthFactor: 0.9),
                    SizedBox(height: HoreliaSpacing.s8),
                    SkeletonLine(widthFactor: 0.7),
                    SizedBox(height: HoreliaSpacing.s24),
                    HSkeleton(
                      height: HoreliaSizes.control,
                      borderRadius: HoreliaRadii.pillRadius,
                    ),
                    SizedBox(height: HoreliaSpacing.s16),
                    SkeletonLine(
                      widthFactor: 0.4,
                      height: HoreliaSkeletonSizes.label,
                      centered: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          CancelFailure(:final failure) => _failure(context, l10n, failure),
          CancelSuccess(late: false) => _within(context, l10n, state),
          CancelSuccess() => _late(context, l10n, state),
        };
        return PopScope(
          canPop: !submitting,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: submitting ? (_) {} : null,
            child: sheet,
          ),
        );
      },
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    // Started, over or cancelled, or not hers: nothing to cancel, and
    // trying again would not change it (flow rule 15).
    final gone = failure is NotFoundFailure;
    final notCancellable =
        failure is ConflictFailure &&
        failure.code == AppointmentConflicts.invalidStatus;
    if (gone || notCancellable) {
      return HBottomSheet(
        title: gone
            ? l10n.appointmentNotFoundTitle
            : l10n.cancelNotPossibleTitle,
        message: gone
            ? l10n.appointmentNotFoundMessage
            : l10n.cancelNotPossibleMessage,
        children: [
          const SizedBox(height: HoreliaSpacing.s24),
          HButton.primary(
            label: gone
                ? l10n.appointmentsSeeMine
                : l10n.rescheduleSeeAppointment,
            onPressed: gone
                ? () => const AppointmentsRoute().go(context)
                : () => _keep(context),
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
                  onReturn: context.read<CancelViewModel>().load,
                )
              : context.read<CancelViewModel>().load,
        ),
        Center(
          child: HLink(label: l10n.cancelKeep, onPressed: () => _keep(context)),
        ),
      ],
    );
  }

  List<Widget> _failed(AppLocalizations l10n, AppFailure? failure) => [
    if (failure != null) ...[
      const SizedBox(height: HoreliaSpacing.s16),
      actionFailureNotice(
        l10n,
        failure,
        lead: l10n.cancelFailedLead,
        message: l10n.cancelFailedMessage,
      ),
    ],
  ];

  Widget _within(
    BuildContext context,
    AppLocalizations l10n,
    CancelSuccess state,
  ) {
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<CancelViewModel>();
    final appointment = state.appointment;
    return HBottomSheet(
      title: l10n.cancelTitle,
      message: l10n.cancelWhen(
        capitalize(formatLongWeekdayDate(l10n, appointment.start)),
        formatTime(appointment.start),
        appointment.place.name,
      ),
      children: [
        const SizedBox(height: HoreliaSpacing.s16),
        HAlert(
          tone: HAlertTone.success,
          lead: l10n.cancelWithinLead,
          message: l10n.cancelWithinMessage,
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        Text.rich(
          TextSpan(
            text: l10n.cancelReasonQuestion,
            children: [
              TextSpan(
                text: ' ${l10n.optionalSuffix}',
                style: TextStyle(
                  color: colors.muted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          style: HoreliaTextStyles.body.copyWith(
            color: colors.plum,
            fontWeight: FontWeight.w600,
          ),
        ),
        // Each chip brings 4 of touch margin above and below.
        const SizedBox(height: HoreliaSpacing.s6),
        Wrap(
          spacing: HoreliaSpacing.s8,
          children: [
            for (final reason in CancelReason.values)
              HChip(
                label: l10n.cancelReason(reason.name),
                selected: state.reason == reason,
                onPressed: state.submitting
                    ? null
                    : () => viewModel.selectReason(reason),
              ),
          ],
        ),
        ..._failed(l10n, state.failure),
        const SizedBox(height: HoreliaSpacing.s20),
        HButton.primary(
          label: l10n.cancelKeep,
          onPressed: state.submitting ? null : () => _keep(context),
        ),
        const SizedBox(height: HoreliaSpacing.s10),
        HButton.outline(
          label: state.submitting ? l10n.cancelConfirming : l10n.cancelConfirm,
          danger: true,
          loading: state.submitting,
          onPressed: viewModel.cancel,
        ),
        Center(
          child: HLink(
            label: l10n.cancelPreferReschedule,
            onPressed: state.submitting ? null : () => _reschedule(context),
          ),
        ),
      ],
    );
  }

  Widget _late(
    BuildContext context,
    AppLocalizations l10n,
    CancelSuccess state,
  ) {
    final viewModel = context.read<CancelViewModel>();
    final colors = HoreliaColors.of(context);
    final appointment = state.appointment;
    final hours = appointment.cancelNoticeHours;
    // Moved once after the notice already: keeping it is the main action,
    // and there is no "Remarcar" (decision of 23/11/2026).
    final canReschedule = state.canReschedule;
    return HBottomSheet(
      title: l10n.cancelLateTitle(hours),
      message: l10n.cancelLateWhen(
        formatRelativeDay(l10n, appointment.start, clock.nowUtc()),
        formatTime(appointment.start),
        appointment.place.name,
      ),
      children: [
        const SizedBox(height: HoreliaSpacing.s16),
        HAlert(
          tone: HAlertTone.warning,
          lead: l10n.cancelLateLead(hours),
          message: canReschedule
              ? l10n.cancelLateMessage
              : l10n.cancelLateRescheduledMessage,
        ),
        ..._failed(l10n, state.failure),
        if (canReschedule) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          Text(
            '${l10n.lateRescheduleLead(hours)} ${l10n.lateRescheduleMessage}',
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s24),
        if (canReschedule)
          HButton.primary(
            label: l10n.appointmentReschedule,
            onPressed: state.submitting ? null : () => _reschedule(context),
          )
        else
          HButton.primary(
            label: l10n.cancelKeep,
            onPressed: state.submitting ? null : () => _keep(context),
          ),
        const SizedBox(height: HoreliaSpacing.s10),
        HButton.outline(
          label: state.submitting ? l10n.cancelConfirming : l10n.cancelAnyway,
          danger: true,
          loading: state.submitting,
          onPressed: viewModel.cancel,
        ),
        if (canReschedule)
          Center(
            child: HLink(
              label: l10n.cancelKeep,
              onPressed: state.submitting ? null : () => _keep(context),
            ),
          ),
      ],
    );
  }
}

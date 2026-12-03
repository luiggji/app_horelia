import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/schedule_pieces.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/review_step.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Remarcar (CLI-43): the same calendar of booking, with the current time
/// remembered on top and "Mesmos serviços e equipe" in the footer.
class RescheduleView extends StatelessWidget {
  const RescheduleView({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<RescheduleViewModel>(param1: id);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _RefreshOnResume(child: RescheduleContent(id: id)),
  );
}

/// Asks the calendar and the times again when the app comes back to the
/// front (FR-031), as booking does: the agenda may have changed while she
/// was away.
class _RefreshOnResume extends StatefulWidget {
  const _RefreshOnResume({required this.child});

  final Widget child;

  @override
  State<_RefreshOnResume> createState() => _RefreshOnResumeState();
}

class _RefreshOnResumeState extends State<_RefreshOnResume> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _resume);
  }

  void _resume() => unawaited(context.read<RescheduleViewModel>().refresh());

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class RescheduleContent extends StatelessWidget {
  const RescheduleContent({required this.id, super.key});

  final String id;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : AppointmentRoute(id: id).go(context);

  /// The appointment is done or cancelled: there is nothing to move.
  static bool _finished(RescheduleState state) =>
      state is RescheduleFailure &&
      state.failure is ConflictFailure &&
      (state.failure as ConflictFailure).code ==
          AppointmentConflicts.invalidStatus;

  /// Moving the appointment: nothing closes the screen until it answers.
  static bool _busy(RescheduleState state) =>
      state is RescheduleSuccess && state.submitting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<RescheduleViewModel, RescheduleState>(
      listener: (context, state) {
        // Moved: back to the appointment, which shows the new time. Horélia
        // never changes the event of the phone, so she is reminded (FR-071).
        if (state is RescheduleDone) {
          HToast.show(context, message: l10n.calendarAdjustAfterReschedule);
          _back(context);
        }
        // A link to an appointment that is done or cancelled: its own
        // screen says what became of it.
        if (_finished(state)) AppointmentRoute(id: id).pushReplacement(context);
      },
      builder: (context, state) => PopScope(
        canPop: !_busy(state),
        child: Scaffold(
          appBar: HTopBar.inner(
            title: l10n.appointmentReschedule,
            onBack: () {
              if (!_busy(state)) _back(context);
            },
          ),
          body: switch (state) {
            RescheduleInitial() ||
            RescheduleLoading() ||
            RescheduleDone() => _Skeleton(label: l10n.loading),
            RescheduleFailure() when _finished(state) => _Skeleton(
              label: l10n.loading,
            ),
            RescheduleFailure(:final failure) => _failure(
              context,
              l10n,
              failure,
            ),
            RescheduleSuccess() => _Body(state: state),
          },
          bottomNavigationBar: state is RescheduleSuccess
              ? _Summary(state: state)
              : null,
        ),
      ),
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    // Moved once after the notice already: only cancelling is left, on the
    // appointment itself.
    if (failure case ConflictFailure(
      code: AppointmentConflicts.lateRescheduleUsed,
    )) {
      return Center(
        child: SingleChildScrollView(
          child: HStateView(
            icon: HoreliaIcons.calendar,
            title: l10n.rescheduleUsedTitle,
            message: l10n.rescheduleUsedMessage,
            actionLabel: l10n.rescheduleUsedAction,
            onAction: () => _back(context),
          ),
        ),
      );
    }
    if (failure case ConflictFailure(
      code: ConflictCodes.establishmentUnavailable,
    )) {
      return Center(
        child: SingleChildScrollView(
          child: HStateView(
            icon: HoreliaIcons.place,
            title: l10n.reschedulePlaceUnavailableTitle,
            message: l10n.reschedulePlaceUnavailableMessage,
            actionLabel: l10n.rescheduleSeeAppointment,
            onAction: () => _back(context),
          ),
        ),
      );
    }
    if (failure case ConflictFailure(:final code?)
        when code == ConflictCodes.professionalUnavailable ||
            code == ConflictCodes.serviceUnavailable) {
      return Center(
        child: SingleChildScrollView(
          child: HStateView(
            icon: HoreliaIcons.calendar,
            title: code == ConflictCodes.professionalUnavailable
                ? l10n.rescheduleProfessionalGoneTitle
                : l10n.rescheduleServiceGoneTitle,
            message: l10n.rescheduleChoiceGoneMessage,
            actionLabel: l10n.rescheduleSeeAppointment,
            onAction: () => _back(context),
          ),
        ),
      );
    }
    final found = failure is! NotFoundFailure && failure is! ConflictFailure;
    if (found) {
      return FailureView(
        failure: failure,
        onRetry: context.read<RescheduleViewModel>().load,
      );
    }
    // Gone, or not to come anymore: nothing to move.
    return Center(
      child: SingleChildScrollView(
        child: HStateView(
          icon: HoreliaIcons.calendar,
          title: l10n.appointmentNotFoundTitle,
          message: l10n.appointmentNotFoundMessage,
          actionLabel: l10n.appointmentsSeeMine,
          onAction: () => const AppointmentsRoute().go(context),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final RescheduleSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<RescheduleViewModel>();
    final appointment = state.appointment;
    final month = state.month;
    final failure = state.failure;

    // Only the calendar takes room from the margin on a narrow phone.
    return ListView(
      padding: const EdgeInsets.only(
        top: HoreliaSpacing.s4,
        bottom: HoreliaSpacing.s24,
      ),
      children: [
        ...[
          Semantics(
            header: true,
            child: Text(
              l10n.rescheduleHeading,
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s8,
            children: [
              // The same mark the calendar puts on the day it is on today.
              ExcludeSemantics(
                child: Container(
                  width: 14,
                  height: 14,
                  margin: EdgeInsets.only(
                    top: HoreliaSpacing.onFirstLine(14, HoreliaTextStyles.body),
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.babyPink,
                    border: Border.all(
                      color: colors.taupe,
                      width: HoreliaSizes.strokeEmphasis,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${l10n.rescheduleCurrent} ',
                    children: [
                      TextSpan(
                        text: l10n.dayCommaTime(
                          formatWeekdayDate(l10n, appointment.start),
                          formatTime(appointment.start),
                        ),
                        style: TextStyle(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ),
            ],
          ),
          if (state.late) ...[
            const SizedBox(height: HoreliaSpacing.s12),
            HAlert(
              tone: HAlertTone.warning,
              lead: l10n.lateRescheduleLead(appointment.cancelNoticeHours),
              message: l10n.lateRescheduleMessage,
            ),
          ],
          const SizedBox(height: HoreliaSpacing.s12),
        ].map(_inMargin),
        ScheduleCalendar(
          month: month,
          selected: state.day,
          marked: appointment.start,
          loading: state.monthLoading,
          onDaySelected: (day) => unawaited(viewModel.selectDay(day)),
          onPrevious: viewModel.showPreviousMonth,
          onNext: viewModel.showNextMonth,
        ),
        ...[
          // The notice passed while she chose: the notice of a late move
          // above says it, and the same time goes again.
          if (failure != null &&
              !(failure is ConflictFailure &&
                  failure.code ==
                      AppointmentConflicts.rescheduleNoticePassed)) ...[
            const SizedBox(height: HoreliaSpacing.s12),
            if (failure case ConflictFailure(
              code: ConflictCodes.slotUnavailable,
            ))
              HAlert(
                tone: HAlertTone.error,
                lead: l10n.slotTakenLead,
                message: l10n.slotTakenMessage,
                announce: true,
              )
            else if (failure case ConflictFailure(
              code: ConflictCodes.clientOverlap,
              :final cause,
            ))
              overlapNotice(context, l10n, cause)
            else
              actionFailureNotice(
                l10n,
                failure,
                lead: l10n.rescheduleFailedLead,
                message: l10n.rescheduleFailedMessage,
              ),
          ],
          const SizedBox(height: HoreliaSpacing.s16),
          ..._day(context, l10n, colors),
        ].map(_inMargin),
      ],
    );
  }

  static Widget _inMargin(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.listMargin),
    child: child,
  );

  /// What comes under the calendar: the free times of the chosen day.
  List<Widget> _day(
    BuildContext context,
    AppLocalizations l10n,
    HoreliaColors colors,
  ) {
    final viewModel = context.read<RescheduleViewModel>();
    final day = state.day;
    if (day == null) {
      return [
        Text(
          l10n.reschedulePickDay,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      ];
    }
    final slots = state.slots;
    final slotsFailure = state.slotsFailure;
    if (slots != null && slots.isEmpty && slotsFailure == null) {
      return [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            l10n.dayFullTitle(
              capitalize(l10n.weekdayName('d${day.weekday}')),
              day.day,
            ),
            style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        Text(
          l10n.dayFullMessage,
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
      ];
    }
    return [
      DaySlotsHeader(day: day, count: slots?.length),
      const SizedBox(height: HoreliaSpacing.s10),
      if (slotsFailure != null) ...[
        actionFailureNotice(
          l10n,
          slotsFailure,
          lead: l10n.slotsFailedLead,
          message: l10n.appointmentTryAgainSoon,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HLink(label: l10n.tryAgain, onPressed: viewModel.retrySlots),
        ),
      ] else if (slots == null)
        const DaySlotsSkeleton()
      else
        DaySlots(
          slots: slots,
          selected: state.slot,
          onSelected: viewModel.selectSlot,
        ),
    ];
  }
}

/// The footer: what was chosen so far and the button that moves the
/// appointment.
class _Summary extends StatelessWidget {
  const _Summary({required this.state});

  final RescheduleSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final day = state.day;
    final slot = state.slot;
    final (title, caption) = switch ((day, slot)) {
      (_, final slot?) => (
        l10n.summaryDayTime(
          capitalize(formatWeekdayDate(l10n, slot)),
          formatTime(slot),
        ),
        l10n.rescheduleSame,
      ),
      (final day?, _) => (
        capitalize(formatWeekdayDate(l10n, day)),
        l10n.reschedulePickSlot,
      ),
      _ => (l10n.reschedulePick, l10n.rescheduleSame),
    };
    final large = HoreliaTextScale.isLarge(context);
    final summary = Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: HoreliaTextStyles.bodyLg.copyWith(
              color: colors.plum,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            caption,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
    final confirm = HButton.primary(
      label: state.submitting
          ? l10n.rescheduleConfirming
          : l10n.rescheduleConfirm,
      expand: large,
      loading: state.submitting,
      onPressed: slot == null
          ? null
          : context.read<RescheduleViewModel>().confirm,
    );
    return HActionBar(
      children: large
          ? [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s8,
                  children: [summary, confirm],
                ),
              ),
            ]
          : [
              Expanded(child: summary),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: confirm,
              ),
            ],
    );
  }
}

/// Remarcar while it loads: the shape of the title and of the calendar.
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => HDelayedLoading(
    child: Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            HoreliaSpacing.listMargin,
            HoreliaSpacing.s8,
            HoreliaSpacing.listMargin,
            HoreliaSpacing.s24,
          ),
          children: const [
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.7,
              child: HSkeleton(height: HoreliaSkeletonSizes.title),
            ),
            SizedBox(height: HoreliaSpacing.s20),
            HSkeleton(
              height: HoreliaSkeletonSizes.calendar,
              borderRadius: HoreliaRadii.cardLgRadius,
            ),
          ],
        ),
      ),
    ),
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/l10n/schedule_formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// One appointment (CLI-41): the ticket, the question "Você vem?" when the
/// place asks, how to get there, the reminder and, at the bottom, cancel and
/// reschedule.
class AppointmentDetailView extends StatelessWidget {
  const AppointmentDetailView({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<AppointmentDetailViewModel>(param1: id);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: AppointmentDetailContent(clock: getIt<Clock>()),
  );
}

class AppointmentDetailContent extends StatelessWidget {
  const AppointmentDetailContent({required this.clock, super.key});

  /// "Now", to say whether the notice to cancel is over.
  final Clock clock;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : const AppointmentsRoute().go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AppointmentDetailViewModel, AppointmentDetailState>(
      builder: (context, state) {
        final appointment = switch (state) {
          AppointmentDetailSuccess(:final appointment) => appointment,
          _ => null,
        };
        final tag = appointment == null
            ? null
            : appointmentStatusTag(l10n, appointment.status);
        return Scaffold(
          appBar: HTopBar.inner(
            title: l10n.appointmentDetailTitle,
            onBack: () => _back(context),
            actions: [?tag],
          ),
          body: switch (state) {
            AppointmentDetailInitial() ||
            AppointmentDetailLoading() => _Skeleton(label: l10n.loading),
            AppointmentDetailFailure(:final failure) => _failure(
              context,
              l10n,
              failure,
            ),
            AppointmentDetailSuccess() => _Body(state: state, clock: clock),
          },
          bottomNavigationBar: appointment == null
              ? null
              : _actions(context, l10n, appointment),
        );
      },
    );
  }

  Widget _actions(
    BuildContext context,
    AppLocalizations l10n,
    Appointment appointment,
  ) {
    if (!appointment.isUpcoming) {
      final bookAgain = HButton.outline(
        label: l10n.appointmentBookAgain,
        onPressed: () => unawaited(
          PlaceRoute(slug: appointment.place.slug).push<void>(context),
        ),
      );
      // A visit that happened and was not rated yet: rating comes first.
      final review = appointment.canReview
          ? HButton.primary(
              label: l10n.appointmentReview,
              onPressed: () => unawaited(
                ReviewRoute(
                  id: appointment.id,
                  $extra: appointment,
                ).push<void>(context),
              ),
            )
          : null;
      return HActionBar(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s8,
              children: [?review, bookAgain],
            ),
          ),
        ],
      );
    }
    // Only the action that cancels is red (CLI-41).
    final cancel = HButton.text(
      label: l10n.appointmentCancel,
      danger: true,
      size: HButtonSize.regular,
      expand: true,
      onPressed: () => unawaited(
        CancelRoute(
          id: appointment.id,
          $extra: appointment,
        ).push<void>(context),
      ),
    );
    final reschedule = HButton.outline(
      label: l10n.appointmentReschedule,
      onPressed: () =>
          unawaited(RescheduleRoute(id: appointment.id).push<void>(context)),
    );
    return HActionBar(
      children: usesLargeText(context)
          ? [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [reschedule, cancel],
                ),
              ),
            ]
          : [
              Expanded(flex: 5, child: cancel),
              Expanded(flex: 7, child: reschedule),
            ],
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    final view = switch (failure) {
      NotFoundFailure() => HStateView(
        icon: HoreliaIcons.calendar,
        title: l10n.appointmentNotFoundTitle,
        message: l10n.appointmentNotFoundMessage,
        actionLabel: l10n.appointmentsSeeMine,
        onAction: () => const AppointmentsRoute().go(context),
      ),
      UnauthenticatedFailure() => HStateView(
        icon: HoreliaIcons.calendar,
        title: l10n.appointmentsGuestTitle,
        message: l10n.appointmentsGuestMessage,
        actionLabel: l10n.signInOrCreate,
        onAction: () => unawaited(const SignInRoute().push<void>(context)),
      ),
      _ => () {
        final message = failureMessage(l10n, failure);
        return HStateView(
          icon: message.icon,
          title: message.title,
          message: message.message,
          actionLabel: l10n.tryAgain,
          onAction: context.read<AppointmentDetailViewModel>().load,
        );
      }(),
    };
    return Center(child: SingleChildScrollView(child: view));
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.clock});

  final AppointmentDetailSuccess state;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final appointment = state.appointment;
    final place = appointment.place;
    final start = appointment.start;
    final actionFailure = state.actionFailure;

    void outsideApp() => HToast.show(context, message: l10n.demoOutsideApp);
    void openPlace() =>
        unawaited(PlaceRoute(slug: place.slug).push<void>(context));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s8,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        HAppointmentTicket(
          accentColor: Color(place.accentColor),
          placeLogo: appointmentPlaceLogo(place),
          placeName: place.name,
          placeAddress: place.addressLine,
          onPlacePressed: openPlace,
          placeSemanticLabel: l10n.appointmentOpenPlace(place.name),
          dayLabel: l10n.weekdayName('d${start.weekday}').toUpperCase(),
          day: formatLongDate(l10n, start),
          timeLabel: l10n.appointmentTimeLabel.toUpperCase(),
          time: formatClock(start),
          lines: [
            for (final service in appointment.services)
              HTicketLine(
                title: service.name,
                detail: service.professionalName,
                time: formatClock(service.start),
              ),
          ],
          totalLabel: l10n.appointmentTotalLabel,
          total: appointment.total.format(),
        ),
        if (appointment.asksAttendance) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          _AttendancePrompt(confirming: state.confirming),
        ] else if (appointment.status ==
            AppointmentStatus.attendanceConfirmed) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          HAlert(
            tone: HAlertTone.success,
            lead: l10n.appointmentAttendanceDoneLead,
            message: l10n.appointmentAttendanceDoneMessage,
            announce: true,
          ),
        ],
        if (actionFailure != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          actionFailureNotice(
            l10n,
            actionFailure,
            lead: l10n.appointmentAttendanceFailedLead,
            message: l10n.appointmentTryAgainSoon,
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s12),
        HListGroup(
          children: [
            _Row(
              icon: HoreliaIcons.place,
              label: l10n.appointmentDirections,
              trailing: _RowTrailing.external,
              onPressed: openPlace,
            ),
            if (appointment.isUpcoming) ...[
              _Row(
                icon: HoreliaIcons.notification,
                label: l10n.appointmentReminder,
                strong: l10n.reminderLeadShort(appointment.reminder.name),
                trailing: _RowTrailing.link,
                linkLabel: l10n.appointmentReminderChange,
                semanticLabel: l10n.appointmentReminderLabel(
                  l10n.reminderLeadShort(appointment.reminder.name),
                ),
                onPressed: () => unawaited(
                  ReminderRoute(
                    id: appointment.id,
                    $extra: appointment,
                  ).push<void>(context),
                ),
              ),
              _Row(
                icon: HoreliaIcons.calendarAdd,
                label: l10n.appointmentAddToCalendar,
                trailing: _RowTrailing.chevron,
                onPressed: outsideApp,
              ),
              // A discreet link, never a main button: booking is always in
              // the app (CLAUDE.md, section 8).
              if (place.whatsapp != null)
                _Row(
                  icon: HoreliaIcons.chat,
                  label: l10n.appointmentWhatsapp,
                  trailing: _RowTrailing.external,
                  onPressed: outsideApp,
                ),
            ],
          ],
        ),
        if (appointment.isUpcoming)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HoreliaSpacing.s4,
              HoreliaSpacing.s12,
              HoreliaSpacing.s4,
              0,
            ),
            child: Text(
              appointment.isWithinNotice(clock.nowUtc())
                  ? l10n.appointmentChangeUntil(
                      formatDeadlineDay(l10n, appointment.freeCancelUntil),
                      formatClock(appointment.freeCancelUntil),
                    )
                  : l10n.appointmentNoticePassed(appointment.cancelNoticeHours),
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          ),
      ],
    );
  }
}

/// The baby pink strip that asks whether she is coming (CLI-41).
class _AttendancePrompt extends StatelessWidget {
  const _AttendancePrompt({required this.confirming});

  final bool confirming;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Container(
      // The button is drawn 44 high in a touch height of 48.
      padding: const EdgeInsetsDirectional.fromSTEB(
        HoreliaSpacing.s16,
        HoreliaSpacing.s8,
        HoreliaSpacing.s10,
        HoreliaSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: colors.babyPink,
        borderRadius: HoreliaRadii.cardRadius,
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appointmentAttendanceQuestion,
                  style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                ),
                Text(
                  l10n.appointmentAttendanceHint,
                  style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: HButton.primary(
              label: confirming
                  ? l10n.appointmentConfirmingAttendance
                  : l10n.appointmentConfirmAttendance,
              size: HButtonSize.compact,
              expand: false,
              loading: confirming,
              onPressed: () => unawaited(
                context.read<AppointmentDetailViewModel>().confirmAttendance(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What a row of the detail shows on the right.
enum _RowTrailing {
  /// The arrow of "opens another screen".
  chevron,

  /// The tilted arrow of "leaves the app".
  external,

  /// A raspberry word, such as "Alterar".
  link,
}

/// A row of the detail (CLI-41): 52 high, a plum icon, the text and what it
/// does on the right. The whole row answers the tap.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.trailing,
    required this.onPressed,
    this.strong,
    this.linkLabel,
    this.semanticLabel,
  });

  final IconData icon;
  final String label;

  /// A part in 600 after the label: "24 h antes".
  final String? strong;
  final _RowTrailing trailing;
  final String? linkLabel;
  final String? semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel:
          semanticLabel ??
          (trailing == _RowTrailing.external
              ? l10n.opensOutside(label)
              : label),
      builder: (context, states) => Container(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.listRow),
        color: states.contains(WidgetState.pressed)
            ? colors.ink.withValues(alpha: 0.04)
            : null,
        padding: const EdgeInsetsDirectional.fromSTEB(
          HoreliaSpacing.s16,
          HoreliaSpacing.s8,
          HoreliaSpacing.s16,
          HoreliaSpacing.s8,
        ),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            Icon(icon, size: 22, color: colors.plum),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: label,
                  children: [
                    if (strong != null)
                      TextSpan(
                        text: ' $strong',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ),
            switch (trailing) {
              _RowTrailing.chevron => Icon(
                HoreliaIcons.open,
                size: HoreliaSizes.iconMd,
                color: colors.muted,
              ),
              _RowTrailing.external => Icon(
                HoreliaIcons.external,
                size: HoreliaSizes.iconSm,
                color: colors.muted,
              ),
              _RowTrailing.link => Text(
                linkLabel ?? '',
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.raspberry,
                  fontWeight: FontWeight.w600,
                ),
              ),
            },
          ],
        ),
      ),
    );
  }
}

/// The detail while it loads: the shape of the ticket and of the rows.
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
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
          HSkeleton(height: 264, borderRadius: HoreliaRadii.cardLgRadius),
          SizedBox(height: HoreliaSpacing.s12),
          HSkeleton(height: 208, borderRadius: HoreliaRadii.cardRadius),
        ],
      ),
    ),
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/external_links.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/calendar_action.dart';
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
    child: const AppointmentDetailContent(),
  );
}

class AppointmentDetailContent extends StatelessWidget {
  const AppointmentDetailContent({super.key});

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : const AppointmentsRoute().go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AppointmentDetailViewModel, AppointmentDetailState>(
      builder: (context, state) {
        final success = state is AppointmentDetailSuccess ? state : null;
        final appointment = success?.appointment;
        final tag = appointment == null
            ? null
            : appointmentStatusTag(l10n, appointment.status);
        // Confirming her presence: nothing closes the screen until it
        // answers (flow rule 13).
        final confirming = success?.confirming ?? false;
        return PopScope(
          canPop: !confirming,
          child: Scaffold(
            appBar: HTopBar.inner(
              title: l10n.appointmentDetailTitle,
              onBack: () {
                if (!confirming) _back(context);
              },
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
              AppointmentDetailSuccess() => _Body(state: state),
            },
            bottomNavigationBar: success == null
                ? null
                : _actions(context, l10n, success),
          ),
        );
      },
    );
  }

  Widget _actions(
    BuildContext context,
    AppLocalizations l10n,
    AppointmentDetailSuccess state,
  ) {
    final appointment = state.appointment;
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
      onPressed: state.confirming
          ? null
          : () => unawaited(
              CancelRoute(
                id: appointment.id,
                $extra: appointment,
              ).push<void>(context),
            ),
    );
    // Moved once after the notice already: only cancelling is left.
    if (!state.canReschedule) {
      return HActionBar(children: [Expanded(child: cancel)]);
    }
    final reschedule = HButton.outline(
      label: l10n.appointmentReschedule,
      onPressed: state.confirming
          ? null
          : () => unawaited(
              RescheduleRoute(id: appointment.id).push<void>(context),
            ),
    );
    return HActionBar(
      children: HoreliaTextScale.isLarge(context)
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
      UnauthenticatedFailure() => AccountOnlyView(
        icon: HoreliaIcons.calendar,
        title: l10n.appointmentsGuestTitle,
        message: l10n.appointmentsGuestMessage,
        onReturn: context.read<AppointmentDetailViewModel>().load,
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
  const _Body({required this.state});

  final AppointmentDetailSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final appointment = state.appointment;
    final place = appointment.place;
    final start = appointment.start;
    final actionFailure = state.actionFailure;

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
          time: formatTime(start),
          lines: [
            for (final service in appointment.services)
              HTicketLine(
                title: service.name,
                detail: appointmentServiceDetail(l10n, service),
                time: formatTime(service.start),
              ),
          ],
          totalLabel: l10n.appointmentTotalLabel,
          total: formatAppointmentTotal(l10n, appointment),
        ),
        if (appointmentBySalonTag(l10n, appointment) case final bySalon?) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [bySalon]),
        ],
        if (appointmentReviewNote(l10n, colors, appointment, compact: false)
            case final note?) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [note]),
        ],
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
            HSettingsRow(
              compact: true,
              icon: HoreliaIcons.place,
              title: l10n.appointmentDirections,
              // Opens the profile of the place, inside the app (spec 002).
              semanticLabel: l10n.appointmentDirectionsLabel(place.name),
              onPressed: openPlace,
            ),
            if (appointment.isUpcoming) ...[
              HSettingsRow(
                compact: true,
                icon: HoreliaIcons.notification,
                title: l10n.appointmentReminder,
                titleStrong: l10n.reminderLeadShort(appointment.reminder.name),
                trailingLink: l10n.appointmentReminderChange,
                semanticLabel: l10n.appointmentReminderLabel(
                  l10n.reminderLeadShort(appointment.reminder.name),
                ),
                onPressed: state.confirming
                    ? null
                    : () => unawaited(
                        ReminderRoute(
                          id: appointment.id,
                          $extra: appointment,
                        ).push<void>(context),
                      ),
              ),
              if (state.canAddToCalendar)
                HSettingsRow(
                  compact: true,
                  icon: HoreliaIcons.calendarAdd,
                  title: l10n.appointmentAddToCalendar,
                  onPressed: () =>
                      addAppointmentToCalendar(context, appointment),
                ),
              // A discreet link, never a main button: booking is always in
              // the app (CLAUDE.md, section 8).
              if (place.whatsapp != null)
                HSettingsRow(
                  compact: true,
                  icon: HoreliaIcons.chat,
                  title: l10n.appointmentWhatsapp,
                  external: true,
                  semanticLabel: l10n.opensOutside(l10n.appointmentWhatsapp),
                  onPressed: () => unawaited(
                    openPlaceLink(
                      context,
                      slug: place.slug,
                      url: ExternalLinks.whatsapp(place.whatsapp!),
                    ),
                  ),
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
              state.withinNotice
                  ? l10n.appointmentChangeUntil(
                      formatDeadlineDay(l10n, appointment.freeCancelUntil),
                      formatTime(appointment.freeCancelUntil),
                    )
                  : state.canReschedule
                  ? l10n.appointmentNoticePassed(appointment.cancelNoticeHours)
                  : l10n.appointmentNoticePassedRescheduled(
                      appointment.cancelNoticeHours,
                    ),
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

/// The detail while it loads: the shape of the ticket and of the rows.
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
            HSkeleton(
              height: HoreliaSkeletonSizes.ticket,
              borderRadius: HoreliaRadii.cardLgRadius,
            ),
            SizedBox(height: HoreliaSpacing.s12),
            HSkeleton(
              height: HoreliaSkeletonSizes.rowsGroup,
              borderRadius: HoreliaRadii.cardRadius,
            ),
          ],
        ),
      ),
    ),
  );
}

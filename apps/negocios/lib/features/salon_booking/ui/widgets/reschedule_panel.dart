import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/booking_texts.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_reschedule_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/booking_frame.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/time_step.dart';
import 'package:horelia_negocios/features/services/ui/service_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-26, "Remarcar horário" in the side panel of the agenda (question 2
/// of the boards): the professional of each service (the services stay),
/// the day and a free slot or a fit-in, "Antes" and "Agora", and
/// "Remarcar".
class ReschedulePanel extends StatelessWidget {
  const ReschedulePanel({
    required this.establishmentId,
    required this.appointmentId,
    required this.wide,
    required this.onClose,
    required this.onBack,
    required this.onDone,
    super.key,
  });

  final String establishmentId;
  final String appointmentId;
  final bool wide;
  final VoidCallback onClose;

  /// Back to the detail of the appointment.
  final VoidCallback onBack;

  /// Rescheduled: the agenda reads again and shows the detail.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<SalonRescheduleViewModel>(
        param1: establishmentId,
        param2: appointmentId,
      );
      unawaited(viewModel.open());
      return viewModel;
    },
    child: _RescheduleView(
      wide: wide,
      onClose: onClose,
      onBack: onBack,
      onDone: onDone,
    ),
  );
}

class _RescheduleView extends StatelessWidget {
  const _RescheduleView({
    required this.wide,
    required this.onClose,
    required this.onBack,
    required this.onDone,
  });

  final bool wide;
  final VoidCallback onClose;
  final VoidCallback onBack;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SalonRescheduleViewModel, SalonRescheduleState>(
      listenWhen: (_, now) => now is RescheduleDone,
      listener: (context, _) {
        HToast.show(context, message: l10n.rescheduleDone);
        onDone();
      },
      builder: (context, state) {
        final flow = switch (state) {
          RescheduleReady(:final flow) => flow,
          _ => null,
        };
        final sending = flow?.submitting ?? false;
        final Widget child = switch (state) {
          RescheduleLoading() || RescheduleDone() => HSidePanelSkeleton(
            semanticLabel: l10n.rescheduleLoading,
          ),
          RescheduleFailureState(:final failure) => () {
            final message = failureMessage(l10n, failure);
            return HStateView(
              icon: message.icon,
              title: message.title,
              message: message.message,
              actionLabel: l10n.retry,
              onAction: context.read<SalonRescheduleViewModel>().open,
            );
          }(),
          RescheduleUnavailable(:final block) => HStateView(
            icon: HoreliaIcons.info,
            title: switch (block) {
              RescheduleBlock.started => l10n.rescheduleStarted,
              RescheduleBlock.cancelled => l10n.rescheduleCancelled,
              RescheduleBlock.closed => l10n.rescheduleClosed,
              RescheduleBlock.notAllowed => l10n.rescheduleNotAllowed,
            },
            message: l10n.rescheduleUnavailableMessage,
            actionLabel: l10n.rescheduleSeeDetail,
            onAction: onBack,
          ),
          RescheduleReady(:final flow) => _Body(flow: flow),
        };
        return PopScope(
          canPop: !sending,
          child: HSidePanel(
            title: l10n.rescheduleTitle,
            closeLabel: l10n.detailClose,
            wide: wide,
            onClose: sending ? null : onClose,
            footer: flow == null ? null : _Footer(flow: flow),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HLink(
                    label: l10n.rescheduleBackToDetail,
                    icon: HoreliaIcons.back,
                    onPressed: sending ? null : onBack,
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                child,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.flow});

  final RescheduleFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonRescheduleViewModel>();
    final appointment = flow.appointment;
    final zone = appointment.zone;
    final fitIn = flow.mode == BookingTimeMode.fitIn;
    final date = flow.date;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ClientCard(appointment: appointment),
        for (final service in appointment.services) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          Row(
            children: [
              Expanded(
                child: Text(
                  [service.serviceName, ?service.variantName].join(' · '),
                  style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                ),
              ),
              Semantics(
                label: l10n.rescheduleServiceLocked,
                child: Icon(
                  HoreliaIcons.locked,
                  size: HoreliaSizes.iconSm,
                  color: colors.muted,
                ),
              ),
              const SizedBox(width: HoreliaSpacing.s4),
              Text(
                formatServiceDuration(
                  service.endsAt.difference(service.startsAt),
                ),
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            ],
          ),
          BookingOverline(l10n.bookWho),
          Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            children: [
              for (final person in flow.staffFor(service))
                HChip(
                  label: person.name,
                  selected: flow.staffByItem[service.itemId] == person.id,
                  onPressed: () =>
                      viewModel.chooseStaff(service.itemId, person.id),
                ),
            ],
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          l10n.rescheduleServicesFixed,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s8,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.rescheduleDayAndTime,
                style: HoreliaTextStyles.label.copyWith(color: colors.plum),
              ),
            ),
            Wrap(
              spacing: HoreliaSpacing.s8,
              children: [
                for (final (mode, label) in [
                  (BookingTimeMode.free, l10n.bookFreeSlots),
                  (BookingTimeMode.fitIn, l10n.bookFitIn),
                ])
                  HChip(
                    label: label,
                    selected: flow.mode == mode,
                    onPressed: () => viewModel.setMode(mode),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        // Nobody active does the service: no free day to mark, and "Tentar
        // de novo" would not help.
        if (!fitIn && flow.serviceUnavailable)
          HAlert(
            tone: HAlertTone.warning,
            message: l10n.rescheduleServiceUnavailable,
            announce: true,
          )
        else ...[
          BookingCalendar(
            year: flow.year,
            month: flow.month,
            today: flow.today,
            days: flow.monthDays,
            selected: date,
            anyDay: fitIn,
            onSelected: viewModel.chooseDate,
            onMonth: viewModel.showMonth,
          ),
          const SizedBox(height: HoreliaSpacing.s12),
        ],
        if (date != null && (fitIn || !flow.serviceUnavailable)) ...[
          Text(
            formatLongDay(l10n, date),
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          if (fitIn)
            FitInTimeField(
              initial: flow.fitInTime,
              date: date,
              duration: flow.duration,
              zone: zone,
              enabled: !flow.submitting,
              onChanged: viewModel.setFitInTime,
            )
          else
            _Slots(flow: flow),
        ],
        _Refusals(flow: flow),
      ],
    );
  }
}

class _ClientCard extends StatelessWidget {
  const _ClientCard({required this.appointment});

  final SalonAppointment appointment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final zone = appointment.zone;
    final name = appointment.client.name ?? l10n.clientDeleted;
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s12),
      decoration: BoxDecoration(
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(color: colors.line),
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  [
                    formatDayMonth(
                      l10n,
                      SalonDate.of(appointment.startsAt, zone),
                    ),
                    l10n.bookTimeRange(
                      formatInstant(appointment.startsAt, zone),
                      formatInstant(appointment.endsAt, zone),
                    ),
                  ].join(', '),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (appointment.client.name != null)
            HTag(
              label: appointment.client.hasApp
                  ? l10n.clientHasApp
                  : l10n.clientNoApp,
              tone: appointment.client.hasApp
                  ? HTagTone.highlight
                  : HTagTone.neutral,
            ),
        ],
      ),
    );
  }
}

class _Slots extends StatelessWidget {
  const _Slots({required this.flow});

  final RescheduleFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonRescheduleViewModel>();
    final slots = flow.slots;
    final failure = flow.slotsFailure ?? flow.monthFailure;
    if (failure != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          HAlert(
            tone: HAlertTone.error,
            message: failureLine(l10n, failure),
            announce: true,
          ),
          HButton.outline(
            label: l10n.retry,
            size: HButtonSize.compact,
            onPressed: viewModel.retryTime,
          ),
        ],
      );
    }
    if (flow.slotsLoading || slots == null) {
      return Semantics(
        label: l10n.bookSlotsLoading,
        child: const HSkeleton(height: 44),
      );
    }
    if (slots.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            l10n.bookNoSlots,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
          HButton.outline(
            label: l10n.bookUseFitIn,
            size: HButtonSize.compact,
            onPressed: () => viewModel.setMode(BookingTimeMode.fitIn),
          ),
        ],
      );
    }
    return BookingSlots(
      slots: slots,
      zone: flow.appointment.zone,
      selected: flow.slot,
      onSelected: viewModel.chooseSlot,
    );
  }
}

class _Refusals extends StatelessWidget {
  const _Refusals({required this.flow});

  final RescheduleFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonRescheduleViewModel>();
    final zone = flow.appointment.zone;
    final children = <Widget>[
      if (flow.refusal case final AppFailure failure)
        HAlert(
          tone: HAlertTone.error,
          message: bookingRefusalLine(
            l10n,
            failure,
            zone: zone,
            clientName: flow.appointment.client.name,
          ),
          announce: true,
        ),
      if (flow.confirmation case final BookingNeedsConfirmation asked) ...[
        HAlert(
          tone: HAlertTone.warning,
          message: asked.closedDay
              ? l10n.bookClosedDay
              : l10n.bookOutsideHours(
                  {for (final person in asked.staff) person.name}.join(', '),
                ),
          announce: true,
        ),
        HButton.primary(
          label: l10n.rescheduleConfirmYes,
          expand: true,
          loading: flow.submitting,
          onPressed: flow.submitting ? null : viewModel.confirm,
        ),
        HButton.text(
          label: l10n.bookConfirmNo,
          expand: true,
          onPressed: flow.submitting ? null : viewModel.dismissConfirmation,
        ),
      ],
      if (flow.conflict.isNotEmpty) ...[
        HAlert(
          tone: HAlertTone.error,
          message: l10n.bookConflict,
          announce: true,
        ),
        for (final item in flow.conflict)
          Text(
            l10n.bookConflictLine(
              formatInstant(item.startsAt, zone),
              formatInstant(item.endsAt, zone),
              conflictWhat(l10n, item),
            ),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
      ],
    ];
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: HoreliaSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: children,
      ),
    );
  }
}

/// "Antes" and "Agora", and "Remarcar".
class _Footer extends StatelessWidget {
  const _Footer({required this.flow});

  final RescheduleFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonRescheduleViewModel>();
    final appointment = flow.appointment;
    final zone = appointment.zone;
    String staffOf(Map<String, String> byItem) {
      final names = <String>{};
      for (final service in appointment.services) {
        final id = byItem[service.itemId] ?? service.staffMemberId;
        names.add(
          flow
                  .staffFor(service)
                  .where((person) => person.id == id)
                  .firstOrNull
                  ?.name ??
              service.staffName,
        );
      }
      return names.join(', ');
    }

    final before = l10n.rescheduleMoment(
      formatDayMonth(l10n, SalonDate.of(appointment.startsAt, zone)),
      formatInstant(appointment.startsAt, zone),
      staffOf({
        for (final service in appointment.services)
          service.itemId: service.staffMemberId,
      }),
    );
    DateTime? start;
    if (flow.mode == BookingTimeMode.free) {
      start = flow.slot;
    } else if (flow.date != null && flow.fitInTime != null) {
      final date = flow.date!;
      final time = flow.fitInTime!;
      final local = ZonedDateTime.local(
        zone,
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      start = local.utc;
    }
    final after = start == null
        ? null
        : l10n.rescheduleMoment(
            formatDayMonth(l10n, SalonDate.of(start, zone)),
            formatInstant(start, zone),
            staffOf(flow.staffByItem),
          );
    final style = HoreliaTextStyles.caption.copyWith(color: colors.muted);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s4,
      children: [
        Text('${l10n.rescheduleBefore}: $before', style: style),
        if (after != null)
          Text(
            '${l10n.rescheduleAfter}: $after',
            style: HoreliaTextStyles.body.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: HoreliaSpacing.s8),
        HButton.primary(
          label: l10n.detailReschedule,
          leadingIcon: HoreliaIcons.refresh,
          expand: true,
          loading: flow.submitting,
          onPressed: flow.canSubmit ? viewModel.submit : null,
        ),
        if (appointment.client.hasApp && appointment.client.name != null)
          Text(
            l10n.rescheduleNotice(appointment.client.name!),
            textAlign: TextAlign.center,
            style: style,
          ),
      ],
    );
  }
}

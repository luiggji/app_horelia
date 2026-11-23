import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/l10n/schedule_formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What a booking became (CLI-35): "Horário marcado!" when the agenda was
/// free, "Pedido enviado" at a place that confirms by hand. It shows the
/// appointment itself, so changing the reminder here changes it everywhere.
class BookingDoneView extends StatelessWidget {
  const BookingDoneView({required this.id, super.key});

  /// The appointment the booking created.
  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<AppointmentDetailViewModel>(param1: id);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const BookingDoneContent(),
  );
}

class BookingDoneContent extends StatelessWidget {
  const BookingDoneContent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AppointmentDetailViewModel, AppointmentDetailState>(
      builder: (context, state) => Scaffold(
        body: HGlowBackground(
          child: SafeArea(
            bottom: false,
            child: switch (state) {
              AppointmentDetailInitial() || AppointmentDetailLoading() =>
                Center(child: HBrandLoader(semanticLabel: l10n.loading)),
              AppointmentDetailFailure(:final failure) => Center(
                child: SingleChildScrollView(
                  child: _failure(context, l10n, failure),
                ),
              ),
              AppointmentDetailSuccess(:final appointment) => _Done(
                appointment: appointment,
              ),
            },
          ),
        ),
        bottomNavigationBar: state is AppointmentDetailSuccess
            ? const _Actions()
            : null,
      ),
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    if (failure is NotFoundFailure || failure is UnauthenticatedFailure) {
      return HStateView(
        icon: HoreliaIcons.calendar,
        title: l10n.appointmentNotFoundTitle,
        message: l10n.appointmentNotFoundMessage,
        actionLabel: l10n.appointmentsSeeMine,
        onAction: () => const AppointmentsRoute().go(context),
      );
    }
    final message = failureMessage(l10n, failure);
    return HStateView(
      icon: message.icon,
      title: message.title,
      message: message.message,
      actionLabel: l10n.tryAgain,
      onAction: context.read<AppointmentDetailViewModel>().load,
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final place = appointment.place;
    final start = appointment.start;
    final pending = appointment.status == AppointmentStatus.pending;
    final lead = l10n.reminderLeadShort(appointment.reminder.name);

    void changeReminder() => unawaited(
      ReminderRoute(
        id: appointment.id,
        $extra: appointment,
      ).push<void>(context),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        Center(
          child: ResultBadge(
            icon: pending ? HoreliaIcons.sent : HoreliaIcons.selected,
            filled: !pending,
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Semantics(
          liveRegion: true,
          child: BookingTitle(
            pending ? l10n.bookingPendingTitle : l10n.bookingDoneTitle,
            centered: true,
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          pending
              ? l10n.bookingPendingMessage
              : l10n.bookingDoneMessage(place.name),
          textAlign: TextAlign.center,
          style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        HAppointmentTicket(
          accentColor: Color(place.accentColor),
          placeLogo: appointmentPlaceLogo(place),
          placeName: place.name,
          placeAddress: place.addressLine,
          dayLabel: l10n.weekdayName('d${start.weekday}').toUpperCase(),
          day: formatLongDate(l10n, start),
          timeLabel: l10n.appointmentTimeLabel.toUpperCase(),
          time: formatClock(start),
          status: pending
              ? HTag(
                  label: l10n.bookingPendingStatus,
                  tone: HTagTone.warning,
                  icon: HoreliaIcons.time,
                )
              : null,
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
        const SizedBox(height: HoreliaSpacing.s12),
        if (pending)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s8,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  HoreliaIcons.info,
                  size: HoreliaSizes.iconSm,
                  color: colors.muted,
                ),
              ),
              Expanded(
                child: Text(
                  l10n.bookingPendingHold,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ),
            ],
          )
        else ...[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: HoreliaRadii.cardRadius,
              boxShadow: HoreliaShadows.soft,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                HoreliaSpacing.s16,
                HoreliaSpacing.s4,
                HoreliaSpacing.s16,
                HoreliaSpacing.s4,
              ),
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      HoreliaIcons.notification,
                      size: HoreliaSizes.iconMd,
                      color: colors.plum,
                    ),
                  ),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text.rich(
                        TextSpan(
                          text: '${l10n.appointmentReminder} ',
                          children: [
                            TextSpan(
                              text: lead,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    label: l10n.appointmentReminderLabel(lead),
                    button: true,
                    excludeSemantics: true,
                    onTap: changeReminder,
                    child: HLink(
                      label: l10n.appointmentReminderChange,
                      onPressed: changeReminder,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: HoreliaSpacing.s16,
            children: [
              HLink(
                label: l10n.bookingAddToCalendar,
                icon: HoreliaIcons.calendarAdd,
                onPressed: () =>
                    HToast.show(context, message: l10n.demoOutsideApp),
              ),
              HLink(
                label: l10n.appointmentDirections,
                icon: HoreliaIcons.place,
                onPressed: () =>
                    unawaited(PlaceRoute(slug: place.slug).push<void>(context)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// "Ver meus agendamentos" and "Voltar para o Início", clear of the edge of
/// the screen.
class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s8,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.bottomAction(context, min: HoreliaSpacing.s12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HButton.primary(
            label: l10n.appointmentsSeeMine,
            expand: true,
            onPressed: () => const AppointmentsRoute().go(context),
          ),
          Center(
            child: HButton(
              label: l10n.backToHome,
              variant: HButtonVariant.text,
              onPressed: () => const HomeRoute().go(context),
            ),
          ),
        ],
      ),
    );
  }
}

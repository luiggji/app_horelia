import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/content_skeleton.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/calendar_action.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/permissions/ui/widgets/notifications_ask.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What a booking became (CLI-35): "Horário marcado!", since a free time is
/// confirmed at once. It shows the appointment itself, so changing the
/// reminder here changes it everywhere.
class BookingDoneView extends StatelessWidget {
  const BookingDoneView({required this.id, super.key});

  /// The appointment the booking created.
  final String id;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) {
          final viewModel = getIt<AppointmentDetailViewModel>(param1: id);
          unawaited(viewModel.load());
          return viewModel;
        },
      ),
      // The offer of notifications, when it should show here (spec 006,
      // FR-013): she never answered it, or said "Agora não" once.
      BlocProvider(
        create: (_) {
          final viewModel = getIt<PermissionViewModel>(
            param1: PermissionKind.notifications,
            param2: OfferMoment.booked,
          );
          unawaited(viewModel.check());
          return viewModel;
        },
      ),
    ],
    child: const BookingDoneContent(asksNotifications: true),
  );
}

class BookingDoneContent extends StatelessWidget {
  const BookingDoneContent({this.asksNotifications = false, super.key});

  /// Offers notifications under the booking when she never answered them;
  /// it needs a [PermissionViewModel] above.
  final bool asksNotifications;

  /// Only a booked time still to come says "Horário marcado!". Any other
  /// appointment the address names (an old link, one already cancelled or
  /// done, one whose presence she confirmed) opens on its own screen.
  static bool _isBooked(AppointmentDetailState state) =>
      state is AppointmentDetailSuccess &&
      state.appointment.status == AppointmentStatus.confirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AppointmentDetailViewModel, AppointmentDetailState>(
      listenWhen: (_, now) =>
          now is AppointmentDetailSuccess && !_isBooked(now),
      listener: (context, state) {
        if (state is AppointmentDetailSuccess) {
          AppointmentRoute(id: state.appointment.id).pushReplacement(context);
        }
      },
      builder: (context, state) => Scaffold(
        body: HGlowBackground(
          child: SafeArea(
            bottom: false,
            child: switch (state) {
              AppointmentDetailSuccess(:final appointment)
                  when _isBooked(state) =>
                _Done(
                  appointment: appointment,
                  asksNotifications: asksNotifications,
                  canAddToCalendar: state.canAddToCalendar,
                ),
              AppointmentDetailInitial() ||
              AppointmentDetailLoading() ||
              AppointmentDetailSuccess() => _DoneSkeleton(label: l10n.loading),
              // A guest is invited to sign in, and it loads again after.
              AppointmentDetailFailure(:final failure) => FailureView(
                failure: failure,
                onRetry: context.read<AppointmentDetailViewModel>().load,
                notFound: NotFoundContent(
                  icon: HoreliaIcons.calendar,
                  title: l10n.appointmentNotFoundTitle,
                  message: l10n.appointmentNotFoundMessage,
                  actionLabel: l10n.appointmentsSeeMine,
                  onAction: () => const AppointmentsRoute().go(context),
                ),
              ),
            },
          ),
        ),
        bottomNavigationBar: _isBooked(state) ? const _Actions() : null,
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.appointment,
    required this.asksNotifications,
    this.canAddToCalendar = true,
  });

  final Appointment appointment;
  final bool asksNotifications;

  /// "Pôr no calendário" is offered (FR-071).
  final bool canAddToCalendar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final place = appointment.place;
    final start = appointment.start;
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
        const Center(
          child: HResultBadge(icon: HoreliaIcons.selected, filled: true),
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Semantics(
          liveRegion: true,
          child: BookingTitle(l10n.bookingDoneTitle, centered: true),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          l10n.bookingDoneMessage(place.name),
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
        const SizedBox(height: HoreliaSpacing.s12),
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
                            style: const TextStyle(fontWeight: FontWeight.w600),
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
            if (canAddToCalendar)
              HLink(
                label: l10n.bookingAddToCalendar,
                icon: HoreliaIcons.calendarAdd,
                onPressed: () => addAppointmentToCalendar(context, appointment),
              ),
            HLink(
              label: l10n.appointmentDirections,
              icon: HoreliaIcons.place,
              onPressed: () =>
                  unawaited(PlaceRoute(slug: place.slug).push<void>(context)),
            ),
          ],
        ),
        if (asksNotifications) const NotificationsAsk(),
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
        HoreliaSpacing.bottomAction(context),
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

/// "Horário marcado!" while the appointment loads: the badge, the title, the
/// message, the ticket and the reminder, where they will be.
class _DoneSkeleton extends StatelessWidget {
  const _DoneSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ContentSkeleton(
    label: label,
    padding: const EdgeInsets.fromLTRB(
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s24,
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s24,
    ),
    blocks: [
      SizedBox.fromSize(
        size: HResultBadge.size,
        child: const Center(
          child: HSkeleton(
            width: HResultBadge.circle,
            height: HResultBadge.circle,
            borderRadius: HoreliaRadii.pillRadius,
          ),
        ),
      ),
      const SizedBox(height: HoreliaSpacing.s12),
      const SkeletonLine(
        widthFactor: 0.6,
        height: HoreliaSkeletonSizes.title,
        centered: true,
      ),
      const SizedBox(height: HoreliaSpacing.s12),
      const SkeletonLine(widthFactor: 0.8, centered: true),
      const SizedBox(height: HoreliaSpacing.s8),
      const SkeletonLine(widthFactor: 0.5, centered: true),
      const SizedBox(height: HoreliaSpacing.s20),
      const HSkeleton(
        height: HoreliaSkeletonSizes.ticket,
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      const SizedBox(height: HoreliaSpacing.s12),
      const HSkeleton(
        height: HoreliaSizes.listRowTwoLines,
        borderRadius: HoreliaRadii.cardRadius,
      ),
    ],
  );
}

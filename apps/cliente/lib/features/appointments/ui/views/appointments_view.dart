import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Agendamentos (CLI-40, CLI-45): what is still to come and what is over.
/// The address says which list is open (`/appointments?past=true`), so
/// other screens can send her to "Anteriores", as after cancelling.
class AppointmentsView extends StatelessWidget {
  const AppointmentsView({this.tab = AppointmentsTab.upcoming, super.key});

  /// The list to show.
  final AppointmentsTab tab;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AppointmentsViewModel>(param1: tab),
    child: AppointmentsContent(
      tab: tab,
      onTabSelected: (tab) =>
          AppointmentsRoute(past: tab == AppointmentsTab.past).go(context),
    ),
  );
}

class AppointmentsContent extends StatefulWidget {
  const AppointmentsContent({
    required this.tab,
    required this.onTabSelected,
    this.loadOnOpen = true,
    super.key,
  });

  /// The list the address asks for.
  final AppointmentsTab tab;

  /// Called when she taps the other list.
  final ValueChanged<AppointmentsTab> onTabSelected;

  /// Loads as the screen opens. The page goldens turn it off to show a
  /// given state.
  final bool loadOnOpen;

  @override
  State<AppointmentsContent> createState() => _AppointmentsContentState();
}

class _AppointmentsContentState extends State<AppointmentsContent> {
  AppointmentsViewModel get _viewModel => context.read<AppointmentsViewModel>();

  @override
  void initState() {
    super.initState();
    if (widget.loadOnOpen) unawaited(_viewModel.load());
  }

  @override
  void didUpdateWidget(AppointmentsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tab != widget.tab) {
      unawaited(_viewModel.selectTab(widget.tab));
    }
  }

  void _discover() => const DiscoverRoute().go(context);

  void _openPlace(Appointment appointment) =>
      unawaited(PlaceRoute(slug: appointment.place.slug).push<void>(context));

  /// Leaving the waitlist asks first, saying what happens (DS-06, "Decisão
  /// com risco").
  Future<void> _leaveWaitlist(WaitlistItem item) async {
    final l10n = AppLocalizations.of(context);
    final leave = await HBottomSheet.show<bool>(
      context,
      useRootNavigator: true,
      title: l10n.waitlistLeaveTitle,
      message: l10n.waitlistLeaveMessage(
        item.serviceName,
        item.placeName,
        formatWeekdayDate(l10n, item.day),
      ),
      children: [
        const SizedBox(height: HoreliaSpacing.s24),
        Builder(
          builder: (context) => HButton.primary(
            label: l10n.waitlistStay,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Builder(
          builder: (context) => HButton.outline(
            label: l10n.waitlistLeaveConfirm,
            danger: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    );
    if (leave != true || !mounted) return;
    final failure = await _viewModel.leaveWaitlist(item.id);
    if (failure != null && mounted) {
      HToast.show(
        context,
        message:
            '${l10n.waitlistLeaveFailedLead} ${l10n.appointmentTryAgainSoon}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<AppointmentsViewModel, AppointmentsState>(
      // Leaving a waitlist: back does not leave the screen until it answers
      // (flow rule 13).
      builder: (context, state) => PopScope(
        canPop: !(state is AppointmentsSuccess && state.leavingId != null),
        child: ColoredBox(
          color: colors.offWhite,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HTopBar.tab(title: l10n.tabAppointments),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HoreliaSpacing.listMargin,
                  HoreliaSpacing.s4,
                  HoreliaSpacing.listMargin,
                  0,
                ),
                child: HSegmentedControl<AppointmentsTab>(
                  semanticLabel: l10n.appointmentsTabsLabel,
                  expand: true,
                  value: state.tab,
                  onChanged: widget.onTabSelected,
                  segments: [
                    HSegment(
                      value: AppointmentsTab.upcoming,
                      label: l10n.appointmentsUpcoming,
                    ),
                    HSegment(
                      value: AppointmentsTab.past,
                      label: l10n.appointmentsPast,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (state) {
                  AppointmentsInitial() ||
                  AppointmentsLoading() => _Skeleton(label: l10n.loading),
                  AppointmentsGuest() => _centered(
                    AccountOnlyView(
                      icon: HoreliaIcons.calendar,
                      title: l10n.appointmentsGuestTitle,
                      message: l10n.appointmentsGuestMessage,
                    ),
                  ),
                  AppointmentsFailure(:final failure) => _failure(
                    l10n,
                    failure,
                  ),
                  AppointmentsEmpty(:final tab) => _centered(
                    HStateView(
                      icon: HoreliaIcons.calendar,
                      title: tab == AppointmentsTab.upcoming
                          ? l10n.appointmentsEmptyTitle
                          : l10n.appointmentsPastEmptyTitle,
                      message: tab == AppointmentsTab.upcoming
                          ? l10n.appointmentsEmptyMessage
                          : l10n.appointmentsPastEmptyMessage,
                      actionLabel: l10n.appointmentsEmptyAction,
                      onAction: _discover,
                    ),
                  ),
                  AppointmentsSuccess() => _list(l10n, colors, state),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));

  Widget _failure(AppLocalizations l10n, AppFailure failure) {
    return FailureView(failure: failure, onRetry: _viewModel.load);
  }

  Widget _list(
    AppLocalizations l10n,
    HoreliaColors colors,
    AppointmentsSuccess state,
  ) {
    final actionFailure = state.actionFailure;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s16,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: switch (state.tab) {
        AppointmentsTab.upcoming => [
          if (actionFailure != null) ...[
            actionFailureNotice(
              l10n,
              actionFailure,
              lead: l10n.appointmentAttendanceFailedLead,
              message: l10n.appointmentTryAgainSoon,
            ),
            const SizedBox(height: HoreliaSpacing.s12),
          ],
          for (final (index, appointment)
              in state.upcoming.appointments.indexed) ...[
            if (index > 0) const SizedBox(height: HoreliaSpacing.s12),
            _upcomingCard(
              l10n,
              appointment,
              confirming: state.confirmingId == appointment.id,
            ),
          ],
          if (state.upcoming.waitlist.isNotEmpty) ...[
            if (state.upcoming.appointments.isNotEmpty)
              const SizedBox(height: HoreliaSpacing.s20),
            Semantics(
              header: true,
              child: Text(
                l10n.appointmentsWaitlistTitle,
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final item in state.upcoming.waitlist) ...[
              const SizedBox(height: HoreliaSpacing.s8),
              _waitlistCard(l10n, item, holds: state.leavingId != null),
            ],
          ],
        ],
        AppointmentsTab.past => [
          for (final (index, appointment) in state.past.indexed) ...[
            if (index > 0) const SizedBox(height: HoreliaSpacing.s12),
            _pastCard(l10n, colors, appointment),
          ],
        ],
      },
    );
  }

  Widget _upcomingCard(
    AppLocalizations l10n,
    Appointment appointment, {
    required bool confirming,
  }) {
    final start = appointment.start;
    final services = appointment.serviceNames;
    final time = formatTime(start);
    final status = appointmentStatusText(l10n, appointment.status) ?? '';
    return HAppointmentCard(
      weekday: l10n.weekdayShort('d${start.weekday}').toUpperCase(),
      day: '${start.day}',
      month: l10n.monthShort('m${start.month}'),
      time: time,
      duration: formatDuration(l10n, appointment.durationMinutes),
      placeName: appointment.place.name,
      placeLogo: appointmentPlaceLogo(appointment.place, size: 20),
      services: services.join(' · '),
      status:
          appointmentStatusTag(l10n, appointment.status) ??
          const SizedBox.shrink(),
      semanticLabel: l10n.appointmentCardLabel(
        capitalize(formatLongWeekdayDate(l10n, start)),
        time,
        appointment.place.name,
        formatList(services, l10n.listAnd),
        status,
      ),
      onPressed: () =>
          unawaited(AppointmentRoute(id: appointment.id).push<void>(context)),
      promptLabel: appointment.asksAttendance
          ? l10n.appointmentAttendanceQuestion
          : null,
      promptActionLabel: confirming
          ? l10n.appointmentConfirmingAttendance
          : l10n.appointmentConfirmAttendance,
      promptLoading: confirming,
      onPromptAction: () =>
          unawaited(_viewModel.confirmAttendance(appointment.id)),
    );
  }

  Widget _pastCard(
    AppLocalizations l10n,
    HoreliaColors colors,
    Appointment appointment,
  ) {
    final professionals = appointment.professionalNames;
    final total = formatAppointmentTotal(l10n, appointment);
    final rating = appointment.rating;
    final services = appointment.serviceNames.join(' · ');
    return HPastAppointmentCard(
      placeName: appointment.place.name,
      placeLogo: appointmentPlaceLogo(appointment.place, size: 24),
      date: formatShortDate(l10n, appointment.start),
      title: services,
      caption: professionals.isEmpty
          ? total
          : l10n.appointmentWithPrice(
              formatList(professionals, l10n.listAnd),
              total,
            ),
      linkLabel: l10n.appointmentBookAgain,
      onLink: () => _openPlace(appointment),
      // A visit that happened needs no tag; the rest says how it ended.
      tag: appointment.status == AppointmentStatus.completed
          ? null
          : appointmentStatusTag(l10n, appointment.status),
      actionLabel: appointment.canReview ? l10n.appointmentReview : null,
      onAction: () => unawaited(
        ReviewRoute(
          id: appointment.id,
          $extra: appointment,
        ).push<void>(context),
      ),
      note: rating == null
          ? null
          : Semantics(
              container: true,
              label: l10n.appointmentReviewedLabel(rating),
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: HoreliaSpacing.s6,
                children: [
                  Text(
                    l10n.appointmentReviewed,
                    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                  ),
                  Icon(
                    HoreliaIcons.rating,
                    size: HoreliaSizes.iconSm,
                    color: colors.raspberry,
                  ),
                  Text(
                    '$rating',
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _waitlistCard(
    AppLocalizations l10n,
    WaitlistItem item, {
    required bool holds,
  }) {
    final day = capitalize(formatWeekdayDate(l10n, item.day));
    final periods = formatList([
      for (final period in item.periods) l10n.periodName(period.name),
    ], l10n.listOr);
    final professional = item.professionalName;
    return HWaitlistCard(
      title: l10n.waitlistItemTitle(item.placeName, item.serviceName),
      // Who she waits for, when she chose someone.
      subtitle: professional == null
          ? l10n.waitlistItemWhen(day, periods)
          : l10n.waitlistItemWhenWith(day, periods, professional),
      actionLabel: l10n.waitlistLeave,
      actionSemanticLabel: l10n.waitlistLeaveLabel(item.placeName),
      onAction: holds ? null : () => unawaited(_leaveWaitlist(item)),
    );
  }
}

/// Agendamentos while it loads: the shape of two cards, in shimmering
/// blocks.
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
            HoreliaSpacing.s16,
            HoreliaSpacing.listMargin,
            HoreliaSpacing.s24,
          ),
          children: const [
            HSkeleton(
              height: HoreliaSkeletonSizes.appointmentCard,
              borderRadius: HoreliaRadii.cardRadius,
            ),
            SizedBox(height: HoreliaSpacing.s12),
            HSkeleton(
              height: HoreliaSkeletonSizes.pastAppointmentCard,
              borderRadius: HoreliaRadii.cardRadius,
            ),
          ],
        ),
      ),
    ),
  );
}

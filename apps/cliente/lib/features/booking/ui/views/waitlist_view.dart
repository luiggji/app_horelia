import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/content_skeleton.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/features/notifications/ui/channels_text.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Lista de espera (CLI-36): the days and parts of the day that work, for
/// the same services, when the day she wanted is full.
class WaitlistView extends StatelessWidget {
  const WaitlistView({
    required this.slug,
    required this.services,
    required this.dayUtc,
    this.professionalId,
    super.key,
  });

  final String slug;

  /// One `ServiceChoice.code` for each service she wants.
  final List<String> services;

  /// Any instant of the day she wanted.
  final DateTime dayUtc;

  /// Who she chose, when she chose.
  final String? professionalId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<WaitlistViewModel>(
        param1: (
          slug: slug,
          serviceCodes: services,
          dayUtc: dayUtc,
          professionalId: professionalId,
        ),
      );
      unawaited(viewModel.load());
      return viewModel;
    },
    child: WaitlistContent(slug: slug),
  );
}

class WaitlistContent extends StatelessWidget {
  const WaitlistContent({required this.slug, super.key});

  final String slug;

  void _back(BuildContext context) {
    // Nothing closes the screen while she is joining: the answer shows here.
    if (context.read<WaitlistViewModel>().state.isBusy) return;
    context.canPop() ? context.pop() : PlaceRoute(slug: slug).go(context);
  }

  Future<void> _join(BuildContext context) async {
    final outcome = await context.read<WaitlistViewModel>().join();
    if (!context.mounted) return;
    switch (outcome) {
      case WaitlistJoin.needsSignIn:
        // A guest signs in over this screen and comes back to it as she
        // left it.
        unawaited(const SignInRoute().push<void>(context));
      case WaitlistJoin.needsProfile:
        // The same for a sign-up still to finish.
        unawaited(const SignUpRoute().push<void>(context));
      case WaitlistJoin.done || WaitlistJoin.failed || WaitlistJoin.ignored:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<WaitlistViewModel, WaitlistState>(
      listenWhen: (before, now) => now is WaitlistDone,
      listener: (context, state) {
        // On the list: Agendamentos shows it under "Na lista de espera".
        HToast.show(context, message: l10n.waitlistJoined);
        const AppointmentsRoute().go(context);
      },
      builder: (context, state) => PopScope(
        canPop: !state.isBusy,
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: switch (state) {
              WaitlistInitial() || WaitlistLoading() || WaitlistDone() =>
                _plain(context, _WaitlistSkeleton(label: l10n.loading)),
              WaitlistFailure(:final failure) => _plain(
                context,
                _failure(context, l10n, failure),
              ),
              WaitlistNoServices() => _plain(
                context,
                Center(
                  child: SingleChildScrollView(
                    child: HStateView(
                      icon: HoreliaIcons.calendar,
                      title: l10n.bookingNoServicesTitle,
                      message: l10n.bookingNoServicesMessage,
                      actionLabel: l10n.bookingSeeServices,
                      onAction: () => PlaceRoute(slug: slug).go(context),
                    ),
                  ),
                ),
              ),
              WaitlistDayUnavailable(:final services, :final professionalId) =>
                _plain(
                  context,
                  Center(
                    child: SingleChildScrollView(
                      child: HStateView(
                        icon: HoreliaIcons.calendar,
                        title: l10n.waitlistDayUnavailableTitle,
                        message: l10n.waitlistDayUnavailableMessage,
                        actionLabel: l10n.bookingSeeAllTimes,
                        onAction: () => BookingRoute(
                          slug: slug,
                          services: services,
                          professional: professionalId,
                        ).pushReplacement(context),
                      ),
                    ),
                  ),
                ),
              WaitlistReady() => Column(
                children: [
                  BookingHeader(
                    place: state.draft.place,
                    onBack: () => _back(context),
                  ),
                  Expanded(child: _Form(state: state)),
                ],
              ),
            },
          ),
          bottomNavigationBar: state is WaitlistReady
              ? HActionBar(
                  children: [
                    Expanded(
                      child: HButton.primary(
                        label: state.submitting
                            ? l10n.waitlistJoining
                            : l10n.waitlistJoin,
                        expand: true,
                        loading: state.submitting,
                        onPressed: state.canJoin
                            ? () => unawaited(_join(context))
                            : null,
                      ),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }

  Widget _plain(BuildContext context, Widget child) => Column(
    children: [
      SizedBox(
        height: HoreliaSizes.topBar,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: HoreliaSpacing.s8),
            child: HIconButton(
              icon: HoreliaIcons.back,
              label: AppLocalizations.of(context).back,
              onPressed: () => _back(context),
            ),
          ),
        ),
      ),
      Expanded(child: child),
    ],
  );

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    return FailureView(
      failure: failure,
      onRetry: context.read<WaitlistViewModel>().load,
      notFound: NotFoundContent(
        icon: HoreliaIcons.place,
        title: l10n.bookingPlaceMissingTitle,
        message: l10n.bookingPlaceMissingMessage,
        actionLabel: l10n.bookingSeePlaces,
        onAction: () => const DiscoverRoute().go(context),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.state});

  final WaitlistReady state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<WaitlistViewModel>();
    final failure = state.failure;
    final label = HoreliaTextStyles.body.copyWith(
      color: colors.muted,
      fontWeight: FontWeight.w600,
    );
    final card = BoxDecoration(
      color: colors.surface,
      borderRadius: HoreliaRadii.cardRadius,
      boxShadow: HoreliaShadows.soft,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s12,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        BookingTitle(l10n.waitlistTitle),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          l10n.waitlistLead,
          style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        DecoratedBox(
          decoration: card,
          child: Padding(
            padding: const EdgeInsets.all(HoreliaSpacing.s16),
            child: Column(
              spacing: HoreliaSpacing.s12,
              children: [
                for (final (index, text) in [
                  l10n.waitlistStep1,
                  l10n.waitlistStep2,
                  l10n.waitlistStep3,
                ].indexed)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: HoreliaSpacing.s12,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.babyPink,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          textScaler: TextScaler.noScaling,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.plum,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          text,
                          style: HoreliaTextStyles.body.copyWith(
                            color: colors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        Semantics(header: true, child: Text(l10n.waitlistDays, style: label)),
        const SizedBox(height: HoreliaSpacing.s8),
        Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s4,
          children: [
            for (final day in state.dayOptions)
              HChip(
                label: l10n.waitlistDayChip(
                  capitalize(l10n.weekdayShort('d${day.weekday}')),
                  day.day,
                ),
                selected: state.days.contains(day),
                onPressed: state.submitting
                    ? null
                    : () => viewModel.toggleDay(day),
              ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        Semantics(
          header: true,
          child: Text(l10n.waitlistPeriods, style: label),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s4,
          children: [
            for (final period in DayPart.values)
              HChip(
                label: l10n.periodTitle(period.name),
                selected: state.periods.contains(period),
                onPressed: state.submitting
                    ? null
                    : () => viewModel.togglePeriod(period),
              ),
          ],
        ),
        if (!state.canJoin) ...[
          const SizedBox(height: HoreliaSpacing.s8),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.waitlistNeedsChoice,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s16),
        Semantics(
          header: true,
          child: Text(l10n.waitlistRequest, style: label),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        DecoratedBox(
          decoration: card,
          child: Column(
            children: [
              _RequestLine(
                icon: HoreliaIcons.list,
                text: formatList([
                  for (final line in state.draft.lines)
                    line.choice.service.name,
                ], l10n.listAnd),
                strong: true,
              ),
              Divider(height: 1, thickness: 1, color: colors.line),
              _RequestLine(
                icon: HoreliaIcons.notification,
                text: switch (state.channels) {
                  final channels? => l10n.waitlistChannelsOn(
                    channelsPhrase(l10n, channels),
                  ),
                  null => l10n.waitlistChannels,
                },
              ),
            ],
          ),
        ),
        if (failure != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          switch (failure) {
            ConflictFailure(code: ConflictCodes.waitlistDateInvalid) => HAlert(
              tone: HAlertTone.warning,
              lead: l10n.waitlistDayInvalidLead,
              message: l10n.waitlistDayInvalidMessage,
              announce: true,
            ),
            ConflictFailure(
              code: ConflictCodes.waitlistLimitReached,
              :final cause,
            ) =>
              HAlert(
                tone: HAlertTone.warning,
                lead: l10n.waitlistLimitLead,
                message: cause is BookingLimit
                    ? l10n.waitlistLimitMessage(cause.count)
                    : l10n.waitlistLimitNoCount,
                announce: true,
              ),
            ConflictFailure(code: ConflictCodes.establishmentUnavailable) =>
              HAlert(
                tone: HAlertTone.warning,
                lead: l10n.waitlistPlaceUnavailableLead,
                message: l10n.waitlistPlaceUnavailableMessage,
                announce: true,
              ),
            _ => actionFailureNotice(
              l10n,
              failure,
              lead: l10n.waitlistJoinFailedLead,
              message: l10n.appointmentTryAgainSoon,
            ),
          },
        ],
      ],
    );
  }
}

class _RequestLine extends StatelessWidget {
  const _RequestLine({
    required this.icon,
    required this.text,
    this.strong = false,
  });

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: HoreliaSpacing.s14,
      ),
      child: Row(
        spacing: HoreliaSpacing.s14,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
          ),
          Expanded(
            child: Text(
              text,
              style: HoreliaTextStyles.body.copyWith(
                color: strong ? colors.plum : colors.ink,
                fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lista de espera while the booking loads: the place, the title, and the
/// chips of the days and of the periods, where they will be.
class _WaitlistSkeleton extends StatelessWidget {
  const _WaitlistSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ContentSkeleton(
    label: label,
    blocks: const [
      HSkeleton(
        height: HoreliaSkeletonSizes.bookingHeader,
        borderRadius: HoreliaRadii.cardRadius,
      ),
      SizedBox(height: HoreliaSpacing.s20),
      SkeletonLine(widthFactor: 0.5, height: HoreliaSkeletonSizes.title),
      SizedBox(height: HoreliaSpacing.s12),
      SkeletonLine(widthFactor: 0.85),
      SizedBox(height: HoreliaSpacing.s24),
      SkeletonLine(widthFactor: 0.35, height: HoreliaSkeletonSizes.label),
      SizedBox(height: HoreliaSpacing.s12),
      SkeletonLine(
        widthFactor: 0.9,
        height: HoreliaSizes.chipFilter,
        borderRadius: HoreliaRadii.pillRadius,
      ),
      SizedBox(height: HoreliaSpacing.s24),
      SkeletonLine(widthFactor: 0.35, height: HoreliaSkeletonSizes.label),
      SizedBox(height: HoreliaSpacing.s12),
      SkeletonLine(
        widthFactor: 0.7,
        height: HoreliaSizes.chipFilter,
        borderRadius: HoreliaRadii.pillRadius,
      ),
    ],
  );
}

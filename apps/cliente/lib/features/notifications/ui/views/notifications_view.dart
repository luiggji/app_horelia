import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/rows_skeleton.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/ui/notification_time.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Notificações (CLI-51): what the places and the app told the client,
/// grouped by when it came.
class NotificationsView extends StatelessWidget {
  const NotificationsView({this.offerId, super.key});

  /// The notice of a time that opened, whose "Quero a vaga" runs as the
  /// list opens (a tap on its notification, spec 006).
  final String? offerId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<NotificationsViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: NotificationsContent(clock: getIt<Clock>(), offerId: offerId),
  );
}

class NotificationsContent extends StatefulWidget {
  const NotificationsContent({required this.clock, this.offerId, super.key});

  /// "Now", for "Há 10 min" and for the groups by day.
  final Clock clock;

  /// The notice whose "Quero a vaga" runs once the list is on screen.
  final String? offerId;

  @override
  State<NotificationsContent> createState() => _NotificationsContentState();
}

class _NotificationsContentState extends State<NotificationsContent> {
  bool _offerTaken = false;

  Clock get clock => widget.clock;

  /// The time of the notification that opened the list: the booking on its
  /// day, over the list; a time no longer hers says so on the list (CLI-37,
  /// FR-026).
  Future<void> _takeOffer(BuildContext context, String id) async {
    _offerTaken = true;
    final offer = await context.read<NotificationsViewModel>().takeOfferById(
      id,
    );
    if (offer == null || !context.mounted) return;
    unawaited(
      BookingRoute(
        slug: offer.slug,
        services: offer.serviceCodes,
        professional: offer.professionalId,
        day: offer.day.utc.toIso8601String(),
      ).push<void>(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<NotificationsViewModel, NotificationsState>(
      listenWhen: (_, state) =>
          !_offerTaken &&
          widget.offerId != null &&
          (state is NotificationsSuccess || state is NotificationsEmpty),
      listener: (context, _) => unawaited(_takeOffer(context, widget.offerId!)),
      builder: (context, state) {
        final viewModel = context.read<NotificationsViewModel>();
        // Reading the time of "Quero a vaga": nothing closes the screen
        // until it answers (flow rule 13).
        final opening =
            state is NotificationsSuccess && state.openingId != null;
        return PopScope(
          canPop: !opening,
          child: Scaffold(
            appBar: HTopBar.inner(
              title: l10n.notificationsLabel,
              onBack: () {
                if (opening) return;
                context.canPop()
                    ? context.pop()
                    : const HomeRoute().go(context);
              },
              actions: [
                if (state.hasUnread)
                  HLink(
                    label: l10n.notificationsMarkAllRead,
                    onPressed: () => unawaited(viewModel.markAllRead()),
                  ),
              ],
            ),
            body: switch (state) {
              NotificationsInitial() || NotificationsLoading() => RowsSkeleton(
                label: l10n.loading,
                groups: const [2, 3],
                withIcon: true,
              ),
              NotificationsSuccess(:final items) => _list(
                context,
                l10n,
                items,
                notice: _offerNotice(l10n, state),
                holds: opening,
              ),
              NotificationsEmpty() => _state(
                HStateView(
                  icon: HoreliaIcons.notification,
                  title: l10n.notificationsEmptyTitle,
                  message: l10n.notificationsEmptyMessage,
                  secondaryLabel: l10n.notificationsEmptyAction,
                  onSecondary: () => unawaited(
                    const NotificationPreferencesRoute().push<void>(context),
                  ),
                ),
              ),
              NotificationsGuest() => _state(
                AccountOnlyView(
                  icon: HoreliaIcons.notification,
                  title: l10n.notificationsGuestTitle,
                  message: l10n.notificationsGuestMessage,
                  // Back signed in, the list loads (flow rule 16).
                  onReturn: viewModel.load,
                ),
              ),
              NotificationsFailure(:final failure) => _failure(
                l10n,
                failure,
                viewModel,
              ),
            },
          ),
        );
      },
    );
  }

  Widget _state(Widget view) =>
      Center(child: SingleChildScrollView(child: view));

  Widget _failure(
    AppLocalizations l10n,
    AppFailure failure,
    NotificationsViewModel viewModel,
  ) {
    return FailureView(failure: failure, onRetry: viewModel.load);
  }

  /// Why the last "Quero a vaga" did not open the booking.
  Widget? _offerNotice(AppLocalizations l10n, NotificationsSuccess state) {
    final failure = state.offerFailure;
    if (state.offerExpired) {
      return HAlert(
        tone: HAlertTone.warning,
        lead: l10n.notificationOfferExpiredLead,
        message: l10n.notificationOfferExpiredMessage,
        announce: true,
      );
    }
    if (failure == null) return null;
    return actionFailureNotice(
      l10n,
      failure,
      lead: l10n.notificationOfferFailedLead,
      message: l10n.appointmentTryAgainSoon,
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    List<NotificationItem> items, {
    Widget? notice,
    bool holds = false,
  }) {
    final colors = HoreliaColors.of(context);
    final nowUtc = clock.nowUtc();
    final groups = <NotificationPeriod, List<NotificationItem>>{};
    for (final item in items) {
      groups
          .putIfAbsent(notificationPeriod(item.sentAt, nowUtc), () => [])
          .add(item);
    }
    final first = NotificationPeriod.values.firstWhere(groups.containsKey);
    return ListView(
      // The last row stays clear of the gesture area of the phone.
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        0,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (notice != null) ...[
          const SizedBox(height: HoreliaSpacing.s8),
          notice,
        ],
        for (final period in NotificationPeriod.values)
          if (groups[period] case final group?) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                HoreliaSpacing.s4,
                period == first ? HoreliaSpacing.s8 : HoreliaSpacing.s20,
                HoreliaSpacing.s4,
                HoreliaSpacing.s8,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  switch (period) {
                    NotificationPeriod.today => l10n.notificationsToday,
                    NotificationPeriod.thisWeek => l10n.notificationsThisWeek,
                    NotificationPeriod.earlier => l10n.notificationsEarlier,
                  },
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            HListGroup(
              children: [
                for (final item in group)
                  _row(context, l10n, item, nowUtc, holds: holds),
              ],
            ),
          ],
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    NotificationItem item,
    DateTime nowUtc, {
    required bool holds,
  }) {
    final viewModel = context.read<NotificationsViewModel>();
    void open() {
      unawaited(viewModel.markRead(item.id));
      unawaited(_open(context, item));
    }

    final answers = item.kind == NotificationKind.waitlistOpening;
    return HNotificationRow(
      key: ValueKey(item.id),
      icon: switch (item.kind) {
        NotificationKind.appointmentConfirmed => HoreliaIcons.success,
        NotificationKind.waitlistOpening => HoreliaIcons.waitlist,
        NotificationKind.appointmentReminder => HoreliaIcons.notification,
        NotificationKind.reviewInvitation => HoreliaIcons.review,
        NotificationKind.reviewReply => HoreliaIcons.chat,
        NotificationKind.careReminder => HoreliaIcons.time,
        NotificationKind.appointmentCancelledByEstablishment =>
          HoreliaIcons.calendar,
        NotificationKind.appointmentBookedByEstablishment =>
          HoreliaIcons.calendarAdd,
        NotificationKind.appointmentRescheduledByEstablishment =>
          HoreliaIcons.refresh,
        NotificationKind.clientMergeRequest => HoreliaIcons.document,
      },
      title: item.title,
      message: item.body,
      time: formatNotificationTime(l10n, item.sentAt, nowUtc),
      unread: !item.read,
      unreadLabel: l10n.notificationUnread,
      actionLabel: answers ? l10n.notificationWaitlistAction : null,
      // While a time is read, no row opens anything else.
      onAction: answers && !holds ? open : null,
      onPressed: holds ? null : open,
    );
  }

  /// Where a notification leads. One about an appointment opens that
  /// appointment (the one the place cancelled, booked or moved too), the
  /// request of a salon to join her history opens CLI-47, the invitation to
  /// rate a visit opens its review and the reply of the salon the reviews of
  /// the place; without the appointment, the list where it is. A time that
  /// opened opens the booking already on its day ("Quero a vaga", spec
  /// 005); without the request to read, the place.
  Future<void> _open(BuildContext context, NotificationItem item) async {
    final placeSlug = item.placeSlug;
    final appointmentId = item.appointmentId;
    switch (item.kind) {
      case NotificationKind.appointmentConfirmed ||
          NotificationKind.appointmentReminder ||
          NotificationKind.appointmentCancelledByEstablishment ||
          NotificationKind.appointmentBookedByEstablishment ||
          NotificationKind.appointmentRescheduledByEstablishment:
        if (appointmentId == null) {
          AppointmentsRoute(
            past:
                item.kind ==
                NotificationKind.appointmentCancelledByEstablishment,
          ).go(context);
        } else {
          unawaited(AppointmentRoute(id: appointmentId).push<void>(context));
        }
      // The request of a salon opens over the list (CLI-47); without its
      // id there is nothing to open.
      case NotificationKind.clientMergeRequest:
        final requestId = item.mergeRequestId;
        if (requestId != null) {
          unawaited(
            MergeRequestRoute(
              requestId: requestId,
              from: MergeRequestRoute.fromNotifications,
            ).push<void>(context),
          );
        }
      case NotificationKind.reviewInvitation:
        if (appointmentId == null) {
          const AppointmentsRoute(past: true).go(context);
        } else {
          unawaited(
            ReviewRoute(
              id: appointmentId,
              from: ReviewOrigin.notification.name,
            ).push<void>(context),
          );
        }
      case NotificationKind.reviewReply:
        // The tab is public: it opens for anyone (spec 007, avisos.md).
        if (placeSlug != null) {
          unawaited(
            PlaceRoute(
              slug: placeSlug,
              tab: PlaceTab.reviews,
            ).push<void>(context),
          );
        }
      case NotificationKind.waitlistOpening when item.hasOffer:
        final offer = await context.read<NotificationsViewModel>().takeOffer(
          item,
        );
        if (offer == null || !context.mounted) return;
        unawaited(
          BookingRoute(
            slug: offer.slug,
            services: offer.serviceCodes,
            professional: offer.professionalId,
            day: offer.day.utc.toIso8601String(),
          ).push<void>(context),
        );
      case NotificationKind.waitlistOpening || NotificationKind.careReminder:
        if (placeSlug != null) {
          unawaited(PlaceRoute(slug: placeSlug).push<void>(context));
        }
    }
  }
}

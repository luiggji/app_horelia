import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/content_skeleton.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_state.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Juntar histórico (CLI-47; spec 008, US7): the request of a salon to join
/// to her account the history it typed for her. Over the notifications it
/// is a sheet ([asSheet]); opened by a link, a notification or an e-mail it
/// is a screen of its own, with its way out (rule 15).
class MergeRequestView extends StatelessWidget {
  const MergeRequestView({
    required this.requestId,
    this.asSheet = false,
    super.key,
  });

  /// The request (`merge_request_id`).
  final String requestId;

  /// A sheet over the screen that opened it, instead of a screen.
  final bool asSheet;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<MergeRequestViewModel>(param1: requestId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: MergeRequestContent(asSheet: asSheet),
  );
}

class MergeRequestContent extends StatelessWidget {
  const MergeRequestContent({this.asSheet = false, super.key});

  /// A sheet over the screen that opened it, instead of a screen.
  final bool asSheet;

  /// Back to where she came from or, with nothing below, to Início.
  static void close(BuildContext context) =>
      context.canPop() ? context.pop() : const HomeRoute().go(context);

  void _onState(BuildContext context, MergeRequestState state) {
    // "Agora não": a short notice, and the request closes.
    if (state is MergeRequestDeclined && state.justNow) {
      HToast.show(
        context,
        message: AppLocalizations.of(context).mergeRequestDeclined,
      );
      close(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<MergeRequestViewModel, MergeRequestState>(
      listener: _onState,
      builder: (context, state) {
        // Sending: back, the gesture, the scrim and the close button do
        // not leave until it answers (rule 13).
        final locked = state is MergeRequestPending && state.sending != null;
        final body = _body(context, l10n, state);
        return PopScope(
          canPop: !locked,
          child: asSheet
              ? GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: locked ? (_) {} : null,
                  child: HBottomSheet(
                    title: body.title,
                    message: body.message,
                    children: body.children,
                  ),
                )
              : Scaffold(
                  appBar: HTopBar.inner(
                    title: l10n.mergeRequestTitle,
                    onBack: locked ? null : () => close(context),
                  ),
                  body: SafeArea(
                    top: false,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          HoreliaSpacing.s24,
                          HoreliaSpacing.s8,
                          HoreliaSpacing.s24,
                          HoreliaSpacing.s24,
                        ),
                        // The title of the request is on the bar.
                        child: _page(
                          body.title == l10n.mergeRequestTitle
                              ? body.withoutTitle()
                              : body,
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  /// The parts of the sheet laid out on a screen: the title in Playfair,
  /// the text, and the rest.
  Widget _page(_Parts body) => Builder(
    builder: (context) {
      final colors = HoreliaColors.of(context);
      final title = body.title;
      final message = body.message;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(
                title,
                style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
              ),
            ),
          if (message != null) ...[
            const SizedBox(height: HoreliaSpacing.s8),
            Text(
              message,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          ],
          ...body.children,
        ],
      );
    },
  );

  _Parts _body(
    BuildContext context,
    AppLocalizations l10n,
    MergeRequestState state,
  ) {
    final viewModel = context.read<MergeRequestViewModel>();
    return switch (state) {
      MergeRequestInitial() || MergeRequestLoading() => _Parts(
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
                SkeletonLine(widthFactor: 1),
                SizedBox(height: HoreliaSpacing.s8),
                SkeletonLine(widthFactor: 0.8),
              ],
            ),
          ),
        ],
      ),
      MergeRequestGuest() => _state(
        context,
        title: l10n.mergeRequestGuestTitle,
        message: l10n.mergeRequestGuest,
        actionLabel: l10n.signInOrCreate,
        onAction: () => openSignIn(context, onReturn: viewModel.load),
      ),
      MergeRequestFailure(:final failure) => _Parts(
        children: [
          FailureView(
            failure: failure,
            onRetry: viewModel.load,
            centered: false,
          ),
        ],
      ),
      MergeRequestPending() => _pending(context, l10n, state),
      MergeRequestAccepted(:final request, justNow: true) => _state(
        context,
        title: l10n.mergeRequestAcceptedTitle,
        message: l10n.mergeRequestAccepted(
          request.establishmentName,
          request.upcomingCount,
        ),
        actionLabel: l10n.mergeRequestSeeAppointments,
        onAction: () => const AppointmentsRoute().go(context),
        secondaryLabel: l10n.mergeRequestClose,
        onSecondary: () => close(context),
      ),
      // Answered before, here or on another phone: with the day of the
      // answer when the database says it.
      MergeRequestAccepted(:final request) => _state(
        context,
        title: l10n.mergeRequestAnsweredTitle,
        message: switch (request.answeredAt) {
          final day? => l10n.mergeRequestAnsweredAcceptedOn(
            formatLongDate(l10n, day),
            request.establishmentName,
          ),
          null => l10n.mergeRequestAnsweredAccepted(request.establishmentName),
        },
        actionLabel: l10n.mergeRequestSeeAppointments,
        onAction: () => const AppointmentsRoute().go(context),
      ),
      // Declined here, the sheet is closing with its notice.
      MergeRequestDeclined(:final request) => _state(
        context,
        title: l10n.mergeRequestAnsweredTitle,
        message: switch (request.answeredAt) {
          final day? => l10n.mergeRequestAnsweredDeclinedOn(
            formatLongDate(l10n, day),
          ),
          null => l10n.mergeRequestAnsweredDeclined,
        },
        actionLabel: l10n.mergeRequestSeeNotifications,
        onAction: () => _toNotifications(context),
      ),
      MergeRequestClosed(:final reason) => _closed(context, l10n, reason),
    };
  }

  /// Nothing to answer: says why, with the way to the notifications.
  _Parts _closed(
    BuildContext context,
    AppLocalizations l10n,
    MergeRequestClosedReason reason,
  ) {
    final (title, message) = switch (reason) {
      MergeRequestClosedReason.expired => (
        l10n.mergeRequestExpiredTitle,
        l10n.mergeRequestExpired,
      ),
      MergeRequestClosedReason.notFound => (
        l10n.mergeRequestNotFoundTitle,
        l10n.mergeRequestNotFound,
      ),
      MergeRequestClosedReason.noLongerValid => (
        l10n.mergeRequestNoLongerValidTitle,
        l10n.mergeRequestNoLongerValid,
      ),
    };
    return _state(
      context,
      title: title,
      message: message,
      actionLabel: l10n.mergeRequestSeeNotifications,
      onAction: () => _toNotifications(context),
    );
  }

  /// The notifications: back to them when they are below, otherwise opened.
  void _toNotifications(BuildContext context) => asSheet && context.canPop()
      ? context.pop()
      : const NotificationsRoute().go(context);

  /// A state with its title, its text and its way on.
  _Parts _state(
    BuildContext context, {
    required String title,
    required String message,
    required String actionLabel,
    required VoidCallback onAction,
    String? secondaryLabel,
    VoidCallback? onSecondary,
  }) => _Parts(
    title: title,
    message: message,
    children: [
      const SizedBox(height: HoreliaSpacing.s24),
      HButton.primary(label: actionLabel, onPressed: onAction),
      if (secondaryLabel != null && onSecondary != null) ...[
        const SizedBox(height: HoreliaSpacing.s8),
        HButton.text(label: secondaryLabel, onPressed: onSecondary),
      ],
    ],
  );

  /// The request: the salon, the numbers, what happens after, the deadline
  /// in the time zone of the salon, "Aceitar" and "Agora não".
  _Parts _pending(
    BuildContext context,
    AppLocalizations l10n,
    MergeRequestPending state,
  ) {
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<MergeRequestViewModel>();
    final request = state.request;
    final sending = state.sending;
    final failure = state.failure;
    final text = HoreliaTextStyles.body.copyWith(color: colors.ink);
    return _Parts(
      title: l10n.mergeRequestTitle,
      children: [
        const SizedBox(height: HoreliaSpacing.s16),
        _salon(context, l10n, request),
        const SizedBox(height: HoreliaSpacing.s16),
        Text(l10n.mergeRequestBody(request.establishmentName), style: text),
        const SizedBox(height: HoreliaSpacing.s4),
        Text(
          l10n.mergeRequestCounts(_counts(l10n, request)),
          style: HoreliaTextStyles.label.copyWith(color: colors.plum),
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        for (final line in [
          l10n.mergeRequestAfterAppointments(request.upcomingCount),
          l10n.mergeRequestAfterNote,
          l10n.mergeRequestAfterDecline,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: HoreliaSpacing.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s10,
              children: [
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      HoreliaIcons.selected,
                      size: HoreliaSizes.iconSm,
                      color: colors.raspberry,
                    ),
                  ),
                ),
                Expanded(child: Text(line, style: text)),
              ],
            ),
          ),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          l10n.mergeRequestDeadline(formatLongDate(l10n, request.expiresAt)),
          style: HoreliaTextStyles.body.copyWith(
            color: colors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (failure != null) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          actionFailureNotice(
            l10n,
            failure,
            lead: l10n.mergeRequestFailedLead,
            message: l10n.mergeRequestFailedMessage,
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s24),
        HButton.primary(
          label: sending ?? false
              ? l10n.mergeRequestAccepting
              : l10n.mergeRequestAccept,
          loading: sending ?? false,
          onPressed: sending == null
              ? () => unawaited(viewModel.accept())
              : null,
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        HButton.text(
          label: sending == false
              ? l10n.mergeRequestDeclining
              : l10n.mergeRequestDecline,
          loading: sending == false,
          onPressed: sending == null
              ? () => unawaited(viewModel.decline())
              : null,
        ),
      ],
    );
  }

  /// The salon: its logo (or its letters), its name and where it is.
  static Widget _salon(
    BuildContext context,
    AppLocalizations l10n,
    MergeRequest request,
  ) {
    final colors = HoreliaColors.of(context);
    final logo = request.logoRef;
    final address = request.addressLine;
    return Row(
      spacing: HoreliaSpacing.s12,
      children: [
        Semantics(
          image: true,
          label: l10n.mergeRequestSalonLogo(request.establishmentName),
          child: HSalonLogo(
            initials: request.initials,
            accent: Color(request.accentColor),
            size: _logoSize,
            image: logo == null ? null : imageFromRef(logo),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.establishmentName,
                style: HoreliaTextStyles.label.copyWith(color: colors.ink),
              ),
              if (address != null)
                Text(
                  address,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// The logo next to the name, as on the appointment ticket.
  static const double _logoSize = 44;

  /// "6 atendimentos e 1 horário marcado", leaving out a number that is 0.
  static String _counts(AppLocalizations l10n, MergeRequest request) =>
      formatList([
        if (request.completedCount > 0)
          l10n.mergeRequestVisits(request.completedCount),
        if (request.upcomingCount > 0)
          l10n.mergeRequestUpcoming(request.upcomingCount),
      ], l10n.listAnd);
}

/// What the request shows, laid out as a sheet or as a screen.
class _Parts {
  const _Parts({this.title, this.message, this.children = const []});

  final String? title;
  final String? message;
  final List<Widget> children;

  /// The same, with no title.
  _Parts withoutTitle() => _Parts(message: message, children: children);
}

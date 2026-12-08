import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/ui/view_models/invitation_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/invitation_view_model.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-30: the invitation of [invitationId] (by e-mail) or of [token] (by
/// link). Without a session the router takes her to the sign-in and back
/// here (rule 16); the token never goes to a log.
class InvitationPage extends StatelessWidget {
  const InvitationPage({this.invitationId, this.token, super.key});

  final String? invitationId;
  final String? token;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<InvitationViewModel>(
        param1: invitationId,
        param2: token,
      );
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const _InvitationScreen(),
  );
}

class _InvitationScreen extends StatelessWidget {
  const _InvitationScreen();

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return BlocConsumer<InvitationViewModel, InvitationState>(
      listener: (context, state) {
        if (state case InvitationJoined(:final establishmentId)) {
          if (establishmentId != null) {
            SalonHomeRoute(establishmentId: establishmentId).go(context);
          } else {
            const EstablishmentsRoute(list: true).go(context);
          }
        }
      },
      builder: (context, state) => PopScope(
        canPop: state is! InvitationAccepting,
        child: Scaffold(
          backgroundColor: colors.offWhite,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(HoreliaSpacing.s20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _content(context, state),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, InvitationState state) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<InvitationViewModel>();
    void choose() => const EstablishmentsRoute(list: true).go(context);
    return switch (state) {
      InvitationLoading() || InvitationJoined() => Semantics(
        label: l10n.inviteLoading,
        liveRegion: true,
        excludeSemantics: true,
        child: const HCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s12,
            children: [
              HSkeleton(width: 200, height: 24),
              HSkeleton(),
              HSkeleton(height: 44, borderRadius: HoreliaRadii.pillRadius),
            ],
          ),
        ),
      ),
      InvitationNotFound() => InvitationNotice(
        icon: HoreliaIcons.search,
        title: l10n.inviteNotFoundTitle,
        message: l10n.inviteNotFoundMessage,
        actionLabel: l10n.inviteChooseSalon,
        onAction: choose,
      ),
      InvitationFailure(failure: NetworkFailure()) => InvitationNotice(
        icon: HoreliaIcons.offline,
        title: l10n.inviteOfflineTitle,
        message: l10n.inviteOfflineMessage,
        actionLabel: l10n.bannerRetry,
        onAction: () => unawaited(viewModel.load()),
      ),
      InvitationFailure(:final failure) => InvitationNotice(
        icon: HoreliaIcons.error,
        title: failureMessage(l10n, failure).title,
        message: failureMessage(l10n, failure).message,
        actionLabel: l10n.bannerRetry,
        onAction: () => unawaited(viewModel.load()),
      ),
      InvitationAwaiting(:final view) => InvitationNotice(
        icon: HoreliaIcons.time,
        title: l10n.inviteWaitingTitle,
        message: l10n.inviteWaitingMessage(view.establishmentName),
        actionLabel: l10n.inviteChooseSalon,
        onAction: choose,
        primary: false,
      ),
      InvitationAccepting(:final view) => InvitationCard(
        view: view,
        accepting: true,
      ),
      InvitationShown(:final view, :final acceptFailure) =>
        switch (view.state) {
          InvitationStatus.pending => InvitationCard(
            view: view,
            failure: acceptFailure,
            onAccept: () => unawaited(viewModel.accept()),
            onNotNow: choose,
          ),
          InvitationStatus.expired => InvitationNotice(
            icon: HoreliaIcons.time,
            title: l10n.inviteExpiredTitle,
            message: l10n.inviteExpiredMessage(view.establishmentName),
            actionLabel: l10n.inviteChooseSalon,
            onAction: choose,
            primary: false,
          ),
          InvitationStatus.cancelled => InvitationNotice(
            icon: HoreliaIcons.close,
            title: l10n.inviteCancelledTitle,
            message: l10n.inviteCancelledMessage,
            actionLabel: l10n.inviteChooseSalon,
            onAction: choose,
            primary: false,
          ),
          InvitationStatus.used => InvitationNotice(
            icon: HoreliaIcons.success,
            title: l10n.inviteUsedTitle,
            message: view.alreadyMember
                ? l10n.inviteUsedMemberMessage(view.establishmentName)
                : l10n.inviteUsedMessage(view.establishmentName),
            actionLabel: view.alreadyMember && view.establishmentId != null
                ? l10n.inviteGoToSalon
                : l10n.inviteChooseSalon,
            onAction: view.alreadyMember && view.establishmentId != null
                ? () =>
                      SalonHomeRoute(establishmentId: view.establishmentId!)
                          .go(context)
                : choose,
          ),
          InvitationStatus.otherEmail => InvitationNotice(
            icon: HoreliaIcons.email,
            title: l10n.inviteOtherEmailTitle,
            message: l10n.inviteOtherEmailMessage(view.emailMasked ?? '•••'),
            actionLabel: l10n.inviteSwitchEmailButton,
            onAction: () => unawaited(getIt<AuthRepository>().signOut()),
          ),
          InvitationStatus.establishmentClosed => InvitationNotice(
            icon: HoreliaIcons.locked,
            title: l10n.inviteClosedTitle,
            message: l10n.inviteClosedMessage(view.establishmentName),
            actionLabel: l10n.inviteChooseSalon,
            onAction: choose,
            primary: false,
          ),
        },
    };
  }
}

/// A state of the invitation that cannot be accepted: only the name of
/// the salon, never another detail (FR-005).
class InvitationNotice extends StatelessWidget {
  const InvitationNotice({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.primary = true,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Icon(icon, color: colors.plum, size: HoreliaSizes.iconLg),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    title,
                    style: HoreliaTextStyles.titleMd.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          Text(
            message,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          if (primary)
            HButton.primary(
              label: actionLabel,
              size: HButtonSize.compact,
              onPressed: onAction,
            )
          else
            HButton.outline(
              label: actionLabel,
              size: HButtonSize.compact,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}

/// The valid invitation: the salon, who invited, the role in simple words,
/// the validity in the salon's zone and the e-mail it is for.
class InvitationCard extends StatelessWidget {
  const InvitationCard({
    required this.view,
    this.accepting = false,
    this.failure,
    this.onAccept,
    this.onNotNow,
    super.key,
  });

  final InvitationView view;
  final bool accepting;
  final AppFailure? failure;
  final VoidCallback? onAccept;
  final VoidCallback? onNotNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final role = view.role ?? MembershipRole.professional;
    final roleWord = switch (role) {
      MembershipRole.owner => l10n.roleWordOwner,
      MembershipRole.manager => l10n.roleWordManager,
      MembershipRole.professional => l10n.roleWordProfessional,
    };
    final salon = view.establishmentName;
    final lead = switch (role) {
      MembershipRole.owner => l10n.inviteOwnerLead(salon),
      _ when view.invitedByName != null => l10n.inviteTeamLead(
        view.invitedByName!,
        salon,
        roleWord,
      ),
      _ => l10n.inviteTeamLeadAnonymous(salon, roleWord),
    };
    final does = switch (role) {
      MembershipRole.owner => [
        (HoreliaIcons.place, l10n.inviteOwnerDoes1),
        (HoreliaIcons.team, l10n.inviteOwnerDoes2),
        (HoreliaIcons.privacy, l10n.inviteOwnerDoes3),
      ],
      MembershipRole.manager => [
        (HoreliaIcons.calendar, l10n.inviteManagerDoes1),
        (HoreliaIcons.team, l10n.inviteManagerDoes2),
      ],
      MembershipRole.professional => [
        (HoreliaIcons.calendar, l10n.inviteProDoes1),
        (HoreliaIcons.profile, l10n.inviteProDoes2),
      ],
    };
    final day = view.expiresOnLocal;
    final failure = this.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.inviteOverline.toUpperCase(),
          style: HoreliaTextStyles.overline.copyWith(color: colors.muted),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        HCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  salon,
                  style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              Text(
                lead,
                style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              for (final (icon, text) in does)
                Padding(
                  padding: const EdgeInsets.only(bottom: HoreliaSpacing.s8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: HoreliaSpacing.s8,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          icon,
                          size: HoreliaSizes.iconMd,
                          color: colors.plum,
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
                ),
              const SizedBox(height: HoreliaSpacing.s4),
              Wrap(
                spacing: HoreliaSpacing.s8,
                runSpacing: HoreliaSpacing.s8,
                children: [
                  if (day != null)
                    HTag(
                      label: l10n.inviteValidUntil(
                        formatDayMonth(
                          l10n,
                          SalonDate(day.year, day.month, day.day),
                        ),
                      ),
                      icon: HoreliaIcons.time,
                    ),
                  if (view.emailMasked != null)
                    HTag(
                      label: l10n.inviteOnlyFor(view.emailMasked!),
                      tone: HTagTone.neutral,
                      icon: HoreliaIcons.email,
                    ),
                ],
              ),
              if (failure != null) ...[
                const SizedBox(height: HoreliaSpacing.s16),
                HAlert(
                  tone: HAlertTone.error,
                  message: invitationFailureLine(l10n, failure),
                  announce: true,
                ),
              ],
              const SizedBox(height: HoreliaSpacing.s20),
              HButton.primary(
                label: accepting ? l10n.inviteAccepting : l10n.inviteAccept,
                loading: accepting,
                expand: true,
                onPressed: accepting ? null : onAccept,
              ),
              HButton.text(
                label: l10n.inviteNotNow,
                expand: true,
                onPressed: accepting ? null : onNotNow,
              ),
            ],
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.inviteNotYou,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
            HButton.text(
              label: l10n.inviteSwitchEmail,
              size: HButtonSize.compact,
              onPressed: accepting
                  ? null
                  : () => unawaited(getIt<AuthRepository>().signOut()),
            ),
          ],
        ),
      ],
    );
  }
}

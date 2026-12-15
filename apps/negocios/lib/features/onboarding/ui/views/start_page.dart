import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/approval_seen.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/onboarding_view_model.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/onboarding_view_state.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// One line of the list: the keys of `missing_requirements` it covers,
/// what it is called and where it is solved.
@immutable
class StartRow {
  const StartRow({
    required this.keys,
    required this.title,
    this.hint,
    this.open,
  });

  final List<String> keys;
  final String title;
  final String? hint;

  /// Opens the screen that solves it; null when the screen is not on yet
  /// ("A Horélia preenche para você").
  final VoidCallback? open;
}

/// The lines of the required items, in the order of NGW-33.
List<StartRow> startRows(
  BuildContext context,
  AppLocalizations l10n,
  String establishmentId,
) {
  final settings = salonSettingsEnabled();
  VoidCallback? go(String location) =>
      () => context.go(location);
  return [
    StartRow(
      keys: const ['name', 'document', 'whatsapp', 'contact_email', 'timezone'],
      title: l10n.startItemRegistration,
      open: go(salonAreaPath(establishmentId, SalonArea.registration)),
    ),
    StartRow(
      keys: const ['address'],
      title: l10n.startItemAddress,
      open: go(salonAreaPath(establishmentId, SalonArea.registration)),
    ),
    StartRow(
      keys: const ['service'],
      title: l10n.startItemService,
      hint: l10n.startItemServiceHint,
      open: settings
          ? go(ServicesRoute(establishmentId: establishmentId).location)
          : null,
    ),
    StartRow(
      keys: const ['business_hours'],
      title: l10n.startItemHours,
      open: settings
          ? go(HoursRoute(establishmentId: establishmentId).location)
          : null,
    ),
    StartRow(
      keys: const ['cover'],
      title: l10n.startItemCover,
      hint: l10n.startItemCoverHint,
      open: settings
          ? go(IdentityRoute(establishmentId: establishmentId).location)
          : null,
    ),
    StartRow(
      keys: const ['accent_color'],
      title: l10n.startItemAccent,
      hint: l10n.startItemAccentHint,
      open: settings
          ? go(IdentityRoute(establishmentId: establishmentId).location)
          : null,
    ),
  ];
}

/// The word for a missing key in "O banco disse que ainda falta: …".
String missingWord(AppLocalizations l10n, String key) => switch (key) {
  'name' => l10n.missingName,
  'document' => l10n.missingDocument,
  'address' => l10n.missingAddress,
  'location' => l10n.missingLocation,
  'whatsapp' => l10n.missingWhatsapp,
  'contact_email' => l10n.missingContactEmail,
  'timezone' => l10n.missingTimezone,
  'service' => l10n.missingService,
  'business_hours' => l10n.missingBusinessHours,
  'cover' => l10n.missingCover,
  'accent_color' => l10n.missingAccentColor,
  _ => key,
};

/// NGW-33, the first steps (`/e/:id/start`): the first screen of the
/// owner while the salon is not on the air (FR-008 to FR-013).
class StartPage extends StatelessWidget {
  const StartPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<OnboardingViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _Start(establishmentId: establishmentId),
  );
}

class _Start extends StatelessWidget {
  const _Start({required this.establishmentId});

  final String establishmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<OnboardingViewModel, OnboardingViewState>(
      builder: (context, state) {
        final viewModel = context.read<OnboardingViewModel>();
        final submitting = state is OnboardingReady && state.submitting;
        return SalonShell(
          establishmentId: establishmentId,
          area: SalonArea.start,
          locked: submitting,
          child: PopScope(
            canPop: !submitting,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(HoreliaSpacing.s20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: HoreliaSpacing.s16,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.startTitle,
                          style: HoreliaTextStyles.titleLg.copyWith(
                            color: colors.plum,
                          ),
                        ),
                      ),
                      ...switch (state) {
                        OnboardingLoading() => [
                          Semantics(
                            label: l10n.loading,
                            liveRegion: true,
                            excludeSemantics: true,
                            child: const Column(
                              spacing: HoreliaSpacing.s12,
                              children: [
                                HSkeleton(height: 24),
                                HSkeleton(
                                  height: 320,
                                  borderRadius: HoreliaRadii.cardRadius,
                                ),
                              ],
                            ),
                          ),
                        ],
                        OnboardingFailure(:final failure) => [
                          HStateView(
                            icon: failureMessage(l10n, failure).icon,
                            title: failureMessage(l10n, failure).title,
                            message: failure is NetworkFailure
                                ? failureMessage(l10n, failure).message
                                : l10n.startLoadFailed,
                            actionLabel: l10n.bannerRetry,
                            onAction: () => unawaited(viewModel.load()),
                          ),
                        ],
                        OnboardingReady(state: final steps) when !steps.full =>
                          [
                            HStateView(
                              icon: HoreliaIcons.edit,
                              title: l10n.startTeamTitle,
                              message: l10n.startTeamMessage,
                            ),
                          ],
                        OnboardingReady(state: final steps)
                            when steps.status ==
                                EstablishmentStatus.pendingReview =>
                          [_Review(steps: steps)],
                        OnboardingReady(state: final steps)
                            when steps.status == EstablishmentStatus.approved =>
                          [
                            _Live(
                              steps: steps,
                              establishmentId: establishmentId,
                              onListed: (listed) => unawaited(
                                viewModel.setListed(listed: listed),
                              ),
                            ),
                          ],
                        OnboardingReady() => _draft(context, state),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _draft(BuildContext context, OnboardingReady state) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<OnboardingViewModel>();
    final steps = state.state;
    final rows = startRows(context, l10n, establishmentId);
    final done = rows.where((row) => row.keys.every(steps.isDone)).length;
    final missing = steps.missing.length;
    final refusal = state.refusal;
    return [
      if (steps.returnReason case final String reason)
        HAlert(
          tone: HAlertTone.warning,
          lead: l10n.startReturnedLead,
          message: l10n.startReturnedReason(reason),
        ),
      Semantics(
        label: l10n.startProgressLabel,
        value: l10n.startProgress(done, rows.length),
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s8,
          children: [
            Text(
              l10n.startProgress(done, rows.length),
              style: HoreliaTextStyles.label.copyWith(color: colors.plum),
            ),
            ClipRRect(
              borderRadius: HoreliaRadii.pillRadius,
              child: LinearProgressIndicator(
                value: rows.isEmpty ? 0 : done / rows.length,
                minHeight: HoreliaSpacing.s8,
                color: colors.raspberry,
                backgroundColor: colors.babyPink,
              ),
            ),
          ],
        ),
      ),
      HCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(HoreliaSpacing.s16),
              child: Text(
                l10n.startRequiredTitleNoName,
                style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
              ),
            ),
            for (final row in rows)
              _StepLine(
                title: row.title,
                hint: row.keys.every(steps.isDone)
                    ? null
                    : row.open == null
                    ? l10n.startHoreliaFills
                    : row.hint,
                done: row.keys.every(steps.isDone),
                onPressed: state.submitting ? null : row.open,
              ),
          ],
        ),
      ),
      // The point on the map is Horélia's, during the review (P1-A): a
      // notice, never an item that holds "Enviar".
      if (!steps.hasLocation)
        HAlert(icon: HoreliaIcons.place, message: l10n.startItemAddressPoint),
      if (refusal != null)
        HAlert(
          tone: HAlertTone.error,
          message: state.stillMissing.isNotEmpty
              ? l10n.startRefusedMissing(
                  state.stillMissing
                      .map((key) => missingWord(l10n, key))
                      .join(', '),
                )
              : refusal is NetworkFailure
              ? failureLine(l10n, refusal)
              : l10n.startRefused,
          announce: true,
        ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          HButton.primary(
            label: state.submitting ? l10n.startSubmitting : l10n.startSubmit,
            loading: state.submitting,
            onPressed: steps.ready && !state.submitting
                ? () => unawaited(viewModel.submit())
                : null,
          ),
          Text(
            steps.ready
                ? l10n.startSubmitHint
                : l10n.startSubmitBlocked(missing),
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ],
      ),
      if (steps.recommended.isNotEmpty)
        HCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(HoreliaSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.startRecommendedTitle,
                      style: HoreliaTextStyles.titleMd.copyWith(
                        color: colors.plum,
                      ),
                    ),
                    Text(
                      l10n.startRecommendedHint,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              for (final item in steps.recommended)
                _Recommended(
                  item: item,
                  establishmentId: establishmentId,
                  enabled: !state.submitting,
                  onSkip: (skip) =>
                      unawaited(viewModel.skip(item.item, skip: skip)),
                ),
            ],
          ),
        ),
    ];
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({
    required this.title,
    required this.done,
    this.hint,
    this.onPressed,
  });

  final String title;
  final String? hint;
  final bool done;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Semantics(
      button: onPressed != null,
      label: '$title. ${done ? l10n.startDone : l10n.startMissing}',
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(
            horizontal: HoreliaSpacing.s16,
            vertical: HoreliaSpacing.s12,
          ),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.line)),
          ),
          child: Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Icon(
                done ? HoreliaIcons.success : HoreliaIcons.time,
                color: done ? colors.success : colors.muted,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.ink,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint!,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              HTag(
                label: done ? l10n.startDone : l10n.startMissing,
                tone: done ? HTagTone.success : HTagTone.neutral,
              ),
              if (onPressed != null)
                Icon(HoreliaIcons.forward, color: colors.plum),
            ],
          ),
        ),
      ),
    );
  }
}

class _Recommended extends StatelessWidget {
  const _Recommended({
    required this.item,
    required this.establishmentId,
    required this.enabled,
    required this.onSkip,
  });

  final Recommendation item;
  final String establishmentId;
  final bool enabled;
  final ValueChanged<bool> onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final config = getIt.isRegistered<NegociosConfig>()
        ? getIt<NegociosConfig>()
        : const NegociosConfig();
    final (title, hint, String? location) = switch (item.item) {
      RecommendedItem.inviteTeam => (
        l10n.startRecInviteTeam,
        l10n.startRecInviteTeamHint,
        salonAreaPath(establishmentId, SalonArea.teamAccess),
      ),
      RecommendedItem.webNotifications => (
        l10n.startRecNotifications,
        l10n.startRecNotificationsHint,
        config.webPushVapidPublicKey == null
            ? null
            : '/e/$establishmentId/notifications',
      ),
      RecommendedItem.install => (
        l10n.startRecInstall,
        l10n.startRecInstallHint,
        null,
      ),
      RecommendedItem.agendaRules => (
        l10n.startRecRules,
        l10n.startRecRulesHint,
        salonSettingsEnabled()
            ? RulesRoute(establishmentId: establishmentId).location
            : null,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: HoreliaSpacing.s12,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.line)),
      ),
      // The actions go under the text: on a phone or at a zoom of 200%
      // a row with both pushed them out of the screen (T114).
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          Icon(
            item.done ? HoreliaIcons.success : HoreliaIcons.rating,
            color: item.done ? colors.success : colors.plum,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                Text(
                  item.skipped ? l10n.startSkipped : hint,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
                if (!item.done) ...[
                  const SizedBox(height: HoreliaSpacing.s8),
                  Wrap(
                    spacing: HoreliaSpacing.s8,
                    runSpacing: HoreliaSpacing.s8,
                    children: [
                      if (location != null && !item.skipped)
                        HButton.outline(
                          label: title,
                          size: HButtonSize.compact,
                          onPressed: enabled
                              ? () => context.go(location)
                              : null,
                        ),
                      HButton.text(
                        label: item.skipped ? l10n.startUnskip : l10n.startSkip,
                        size: HButtonSize.compact,
                        onPressed: enabled ? () => onSkip(!item.skipped) : null,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (item.done) HTag(label: l10n.startDone, tone: HTagTone.success),
        ],
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.steps});

  final OnboardingState steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final since = steps.submittedAt;
    return HStateView(
      icon: HoreliaIcons.time,
      title: l10n.startReviewTitle,
      message: [
        l10n.startReviewMessage,
        if (since != null)
          l10n.startReviewSince(
            formatInstantDay(l10n, since, EstablishmentTimeZone.saoPaulo),
          ),
      ].join(' '),
    );
  }
}

class _Live extends StatelessWidget {
  const _Live({
    required this.steps,
    required this.establishmentId,
    required this.onListed,
  });

  final OnboardingState steps;
  final String establishmentId;
  final ValueChanged<bool> onListed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    // Seen once: the next entry opens the agenda (EST-10).
    if (getIt.isRegistered<ApprovalSeenStore>()) {
      getIt<ApprovalSeenStore>().markSeen(establishmentId);
    }
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          Icon(HoreliaIcons.success, color: colors.success, size: 32),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.startLiveTitleNoName,
              style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
            ),
          ),
          Text(
            l10n.startLiveMessage,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          HSwitchRow(
            label: l10n.startListed,
            value: steps.listed,
            onChanged: onListed,
          ),
          Text(
            l10n.startListedHint,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          HButton.primary(
            label: l10n.startGoToAgenda,
            onPressed: () =>
                AgendaRoute(establishmentId: establishmentId).go(context),
          ),
        ],
      ),
    );
  }
}

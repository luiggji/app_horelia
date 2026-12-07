import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/widgets/install_suggestion.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/trial_feed.dart';
import 'package:horelia_negocios/features/web_notifications/ui/widgets/web_push_invite.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The trial of the salon, for its banner (spec 010, FR-033); the owner's
/// summary gives it.
@immutable
class TrialNotice {
  const TrialNotice({
    required this.daysLeft,
    required this.endsOn,
    this.onOpen,
    this.onDismiss,
  });

  /// Days left; 0 or less when it ended.
  final int daysLeft;

  /// The last day, as the salon's calendar shows it ("31/12").
  final String endsOn;

  /// Opens the summary ("Ver o resumo").
  final VoidCallback? onOpen;

  /// "Fechar por hoje".
  final VoidCallback? onDismiss;

  bool get ended => daysLeft <= 0;
}

/// The kinds of banner, in the order they win the room (NGW-38): no
/// connection, the build, the situation of the salon, the trial and the
/// salon computer. At most two show at a time.
enum PanelBannerKind {
  offline,
  updating,
  newVersion,
  suspended,
  closed,
  trialEnding,
  trialEnded,
  sharedDevice,
}

/// The banners of the panel under the top bar (NGW-38): what the database
/// and the browser say, never decided here.
class PanelBanners extends StatelessWidget {
  const PanelBanners({
    required this.establishmentId,
    this.showSituation = true,
    this.trial,
    super.key,
  });

  final String establishmentId;

  /// False where the screen already tells the situation of the salon (the
  /// shell of spec 009).
  final bool showSituation;
  final TrialNotice? trial;

  /// The kinds to show, at most two, in their order.
  static List<PanelBannerKind> kindsFor({
    required bool online,
    required VersionState version,
    EstablishmentStatus? status,
    TrialNotice? trial,
    bool sharedDevice = false,
  }) => [
    if (!online) PanelBannerKind.offline,
    if (version.updating)
      PanelBannerKind.updating
    else if (version.newVersion)
      PanelBannerKind.newVersion,
    if (status == EstablishmentStatus.suspended) PanelBannerKind.suspended,
    if (status == EstablishmentStatus.closed) PanelBannerKind.closed,
    if (trial != null && !trial.ended) PanelBannerKind.trialEnding,
    if (trial != null && trial.ended) PanelBannerKind.trialEnded,
    if (sharedDevice) PanelBannerKind.sharedDevice,
  ].take(2).toList();

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<ConnectivityWatch>() ||
        !getIt.isRegistered<VersionWatch>()) {
      return const SizedBox.shrink();
    }
    final gate = getIt.isRegistered<AccessGate>() ? getIt<AccessGate>() : null;
    final feed = getIt.isRegistered<TrialFeed>() ? getIt<TrialFeed>() : null;
    return BlocBuilder<ConnectivityWatch, bool>(
      bloc: getIt<ConnectivityWatch>(),
      builder: (context, online) => BlocBuilder<VersionWatch, VersionState>(
        bloc: getIt<VersionWatch>(),
        builder: (context, version) => ListenableBuilder(
          listenable: Listenable.merge([
            gate ?? const _Never(),
            feed ?? const _Never(),
          ]),
          builder: (context, _) {
            final access = gate?.current(establishmentId);
            final notice =
                trial ??
                _fromFeed(
                  context,
                  feed,
                  owner:
                      (access?.isOwner ?? false) &&
                      access?.establishmentStatus ==
                          EstablishmentStatus.approved,
                );
            final kinds = kindsFor(
              online: online,
              version: version,
              status: showSituation ? access?.establishmentStatus : null,
              trial: notice,
              sharedDevice:
                  getIt.isRegistered<SessionRepository>() &&
                  getIt<SessionRepository>().sharedDevice,
            );
            // The suggestion to install only when nothing else shows
            // (FR-039).
            // (FR-039), after the invitation to the notices (FR-043).
            if (kinds.isEmpty) {
              return WebPushInvite(
                orElse: InstallSuggestion(
                  establishmentId: establishmentId,
                  owner: access?.isOwner ?? false,
                ),
              );
            }
            return Semantics(
              container: true,
              label: AppLocalizations.of(context).bannersLabel,
              explicitChildNodes: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final kind in kinds)
                    _bannerFor(
                      context,
                      kind,
                      reason: access?.isOwner ?? false
                          ? access?.suspensionReason
                          : null,
                      notice: notice,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// The owner's trial from [feed] (FR-033): only the owner of an approved
  /// salon, and never on the summary itself.
  TrialNotice? _fromFeed(
    BuildContext context,
    TrialFeed? feed, {
    required bool owner,
  }) {
    if (feed == null || !owner) return null;
    final router = GoRouter.maybeOf(context);
    final path = router?.routeInformationProvider.value.uri.path ?? '';
    if (path.endsWith('/summary')) return null;
    final trial = feed.trialOf(establishmentId);
    if (trial == null) return null;
    return TrialNotice(
      daysLeft: trial.ended ? 0 : trial.daysLeft,
      endsOn: formatShortDay(
        SalonDate(trial.endsOn.year, trial.endsOn.month, trial.endsOn.day),
      ),
      onOpen: router == null
          ? null
          : () => router.go('/e/$establishmentId/summary'),
      onDismiss: () => feed.dismiss(establishmentId),
    );
  }

  Widget _bannerFor(
    BuildContext context,
    PanelBannerKind kind, {
    required String? reason,
    required TrialNotice? notice,
  }) {
    final l10n = AppLocalizations.of(context);
    return switch (kind) {
      PanelBannerKind.offline => PanelBanner(
        icon: HoreliaIcons.offline,
        lead: l10n.bannerOfflineLead,
        message: l10n.bannerOfflineMessage,
        actionLabel: l10n.bannerRetry,
        onAction: () => getIt<ConnectivityWatch>().retry(),
      ),
      PanelBannerKind.updating => PanelBanner(
        icon: HoreliaIcons.refresh,
        tone: PanelBannerTone.info,
        lead: l10n.bannerUpdatingLead,
        message: l10n.bannerUpdatingMessage,
      ),
      PanelBannerKind.newVersion => PanelBanner(
        icon: HoreliaIcons.refresh,
        tone: PanelBannerTone.info,
        lead: l10n.bannerVersionLead,
        message: l10n.bannerVersionMessage,
        actionLabel: l10n.bannerVersionAction,
        primaryAction: true,
        onAction: () => getIt<VersionWatch>().update(
          GoRouter.of(context).routeInformationProvider.value.uri.toString(),
        ),
      ),
      PanelBannerKind.suspended => PanelBanner(
        icon: HoreliaIcons.warning,
        tone: PanelBannerTone.warning,
        lead: l10n.bannerSuspendedLead,
        message: [
          if (reason != null) l10n.bannerSuspendedReason(reason),
          l10n.bannerSuspendedMessage,
        ].join(' '),
      ),
      PanelBannerKind.closed => PanelBanner(
        icon: HoreliaIcons.locked,
        lead: l10n.bannerClosedLead,
        message: l10n.bannerClosedMessage,
      ),
      PanelBannerKind.trialEnding => PanelBanner(
        icon: HoreliaIcons.time,
        tone: PanelBannerTone.info,
        lead: l10n.bannerTrialEndingLead(notice!.daysLeft),
        message: l10n.bannerTrialEndingMessage(notice.endsOn),
        actionLabel: notice.onOpen == null ? null : l10n.bannerTrialSummary,
        onAction: notice.onOpen,
        dismissLabel: notice.onDismiss == null ? null : l10n.bannerTrialDismiss,
        onDismiss: notice.onDismiss,
      ),
      PanelBannerKind.trialEnded => PanelBanner(
        icon: HoreliaIcons.time,
        tone: PanelBannerTone.warning,
        lead: l10n.bannerTrialEndedLead,
        message: l10n.bannerTrialEndedMessage,
        actionLabel: notice!.onOpen == null ? null : l10n.bannerTrialSummary,
        onAction: notice.onOpen,
        dismissLabel: notice.onDismiss == null ? null : l10n.bannerTrialDismiss,
        onDismiss: notice.onDismiss,
      ),
      PanelBannerKind.sharedDevice => PanelBanner(
        icon: HoreliaIcons.locked,
        lead: l10n.bannerSharedLead,
        message: l10n.bannerSharedMessage,
        actionLabel: l10n.bannerSwitchPerson,
        onAction: () => unawaited(getIt<SessionRepository>().switchPerson()),
      ),
    };
  }
}

class _Never implements Listenable {
  const _Never();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// The tone of a [PanelBanner]: neutral, information or care.
enum PanelBannerTone { neutral, info, warning }

/// One banner across the panel: an icon, the strong sentence, the rest and,
/// when there is one, its action.
class PanelBanner extends StatelessWidget {
  const PanelBanner({
    required this.icon,
    required this.lead,
    required this.message,
    this.tone = PanelBannerTone.neutral,
    this.actionLabel,
    this.onAction,
    this.primaryAction = false,
    this.dismissLabel,
    this.onDismiss,
    super.key,
  });

  final IconData icon;
  final String lead;
  final String message;
  final PanelBannerTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool primaryAction;
  final String? dismissLabel;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final (background, accent) = switch (tone) {
      PanelBannerTone.neutral => (colors.surface, colors.plum),
      PanelBannerTone.info => (colors.babyPink, colors.plum),
      PanelBannerTone.warning => (colors.warningBg, colors.warning),
    };
    final label = actionLabel;
    final text = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: lead,
            style: TextStyle(color: accent, fontWeight: FontWeight.w600),
          ),
          TextSpan(text: ' $message'),
        ],
      ),
      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
    );
    final action = label == null
        ? null
        : primaryAction
        ? HButton.primary(
            label: label,
            size: HButtonSize.compact,
            onPressed: onAction,
          )
        : HButton.text(
            label: label,
            size: HButtonSize.compact,
            onPressed: onAction,
          );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: background,
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s16,
          vertical: HoreliaSpacing.s8,
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s12,
          runSpacing: HoreliaSpacing.s4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: HoreliaSpacing.s8,
              children: [
                Icon(icon, size: HoreliaSizes.iconMd, color: accent),
                Flexible(child: text),
              ],
            ),
            ?action,
            if (dismissLabel != null)
              HButton.text(
                label: dismissLabel!,
                size: HButtonSize.compact,
                onPressed: onDismiss,
              ),
          ],
        ),
      ),
    );
  }
}

/// "Você está sem internet" in place of the screen (FR-041): never an old
/// agenda as if it were today's. It comes back by itself when the
/// connection does.
class OfflineGate extends StatelessWidget {
  const OfflineGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<ConnectivityWatch>()) return child;
    return BlocBuilder<ConnectivityWatch, bool>(
      bloc: getIt<ConnectivityWatch>(),
      builder: (context, online) {
        if (online) return child;
        final l10n = AppLocalizations.of(context);
        return Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: HStateView(
                icon: HoreliaIcons.offline,
                title: l10n.offlineTitle,
                message: l10n.offlineMessage,
                actionLabel: l10n.bannerRetry,
                onAction: () => getIt<ConnectivityWatch>().retry(),
              ),
            ),
          ),
        );
      },
    );
  }
}

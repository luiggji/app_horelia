import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/install_suggestion.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_state.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-37 (`/e/:id/notifications`): the notices of this browser. The
/// route only exists with the public VAPID key; without it the menu hides
/// it and the address falls back to the agenda.
class WebNotificationsPage extends StatelessWidget {
  const WebNotificationsPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<WebNotificationsViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _Notices(establishmentId: establishmentId),
  );
}

class _Notices extends StatelessWidget {
  const _Notices({required this.establishmentId});

  final String establishmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final role = getIt.isRegistered<AccessGate>()
        ? getIt<AccessGate>().current(establishmentId)?.role
        : null;
    return BlocBuilder<WebNotificationsViewModel, WebNotificationsState>(
      builder: (context, state) {
        final viewModel = context.read<WebNotificationsViewModel>();
        final busy = state is WebNotificationsReady && state.busy;
        return SalonShell(
          establishmentId: establishmentId,
          area: SalonArea.notifications,
          locked: busy,
          child: PopScope(
            canPop: !busy,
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
                          l10n.noticesTitle,
                          style: HoreliaTextStyles.titleLg.copyWith(
                            color: colors.plum,
                          ),
                        ),
                      ),
                      Text(
                        l10n.noticesLead,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      switch (state) {
                        WebNotificationsLoading() => Semantics(
                          label: l10n.loading,
                          liveRegion: true,
                          excludeSemantics: true,
                          child: const HSkeleton(
                            height: 96,
                            borderRadius: HoreliaRadii.cardRadius,
                          ),
                        ),
                        WebNotificationsReady(:final status, :final failure) =>
                          _StatusCard(
                            status: status,
                            busy: busy,
                            failed: failure != null,
                            professional: role == MembershipRole.professional,
                            onEnable: () => unawaited(viewModel.enable()),
                            onDisable: () => unawaited(viewModel.disable()),
                            onNotNow: () => goToAgenda(context),
                          ),
                      },
                      const _Example(),
                      const _Where(),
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

  /// "Agora não": back to the salon.
  void goToAgenda(BuildContext context) =>
      SalonHomeRoute(establishmentId: establishmentId).go(context);
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.status,
    required this.busy,
    required this.failed,
    required this.professional,
    required this.onEnable,
    required this.onDisable,
    required this.onNotNow,
  });

  final WebPushStatus status;
  final bool busy;
  final bool failed;
  final bool professional;
  final VoidCallback onEnable;
  final VoidCallback onDisable;
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final failure = failed
        ? HAlert(
            tone: HAlertTone.error,
            lead: l10n.noticesFailedTitle,
            message: l10n.noticesFailedMessage,
            announce: true,
          )
        : null;
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s12,
        children: switch (status) {
          WebPushStatus.unsupported => [
            HAlert(
              tone: HAlertTone.warning,
              lead: l10n.noticesUnsupportedTitle,
              message: l10n.noticesUnsupportedMessage,
            ),
          ],
          WebPushStatus.appleInstallFirst => [
            HAlert(
              lead: l10n.noticesAppleTitle,
              message: l10n.noticesAppleMessage,
            ),
            HButton.outline(
              label: l10n.noticesAppleSteps,
              onPressed: () => unawaited(showAppleSteps(context)),
            ),
          ],
          WebPushStatus.denied => [
            HAlert(
              tone: HAlertTone.warning,
              lead: l10n.noticesDeniedTitle,
              message: l10n.noticesDeniedMessage,
            ),
          ],
          WebPushStatus.notAsked => [
            Text(
              l10n.noticesInviteTitle,
              style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
            ),
            Text(
              l10n.noticesInviteMessage,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
            ?failure,
            if (busy)
              Text(
                l10n.noticesBusy,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            Wrap(
              spacing: HoreliaSpacing.s12,
              runSpacing: HoreliaSpacing.s8,
              children: [
                HButton.primary(
                  label: failed ? l10n.noticesRetry : l10n.noticesTurnOn,
                  loading: busy,
                  onPressed: busy ? null : onEnable,
                ),
                HButton.text(
                  label: l10n.noticesNotNow,
                  onPressed: busy ? null : onNotNow,
                ),
              ],
            ),
          ],
          WebPushStatus.off || WebPushStatus.on => [
            HSwitchRow(
              label: l10n.noticesSwitch,
              value: status == WebPushStatus.on,
              onChanged: busy ? null : (on) => on ? onEnable() : onDisable(),
            ),
            Text(
              busy
                  ? l10n.noticesBusy
                  : professional
                  ? l10n.noticesWhoProfessional
                  : l10n.noticesWho,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
            ?failure,
            if (!busy && !failed)
              Semantics(
                liveRegion: true,
                child: Text(
                  status == WebPushStatus.on
                      ? l10n.noticesOnMessage
                      : '${l10n.noticesOffTitle}. ${l10n.noticesOffMessage}',
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
              ),
          ],
        },
      ),
    );
  }
}

class _Example extends StatelessWidget {
  const _Example();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget notice(String when, String title, String body) => Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.noticesExampleApp} · $when',
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          Text(
            title,
            style: HoreliaTextStyles.label.copyWith(color: colors.ink),
          ),
          Text(body, style: HoreliaTextStyles.body.copyWith(color: colors.ink)),
        ],
      ),
    );
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            l10n.noticesExampleTitle,
            style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
          ),
          notice(
            l10n.noticesExampleNow,
            l10n.webPushNewTitle,
            l10n.noticesExampleNewBody,
          ),
          notice(
            l10n.noticesExampleBefore,
            l10n.webPushCancelledTitle,
            l10n.noticesExampleCancelledBody,
          ),
        ],
      ),
    );
  }
}

class _Where extends StatelessWidget {
  const _Where();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget line(String title, String hint) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: HoreliaTextStyles.label.copyWith(color: colors.ink)),
        Text(
          hint,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s12,
      children: [
        Text(
          l10n.noticesWhereTitle,
          style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
        ),
        line(l10n.noticesWhereChrome, l10n.noticesWhereChromeHint),
        line(l10n.noticesWhereIphone, l10n.noticesWhereIphoneHint),
        line(l10n.noticesWhereClosed, l10n.noticesWhereClosedHint),
      ],
    );
  }
}

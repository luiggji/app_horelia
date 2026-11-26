import 'package:flutter/material.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The states of NGW-03 (`V2-NGW-03-Agenda-estados`).
class _StateCard extends StatelessWidget {
  const _StateCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(HoreliaSpacing.s24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: child,
      ),
    ),
  );
}

/// The skeleton of the columns (wide) or of the list (phone).
class AgendaLoadingView extends StatelessWidget {
  const AgendaLoadingView({required this.wide, super.key});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    if (!wide) {
      return Semantics(
        label: l10n.agendaLoading,
        liveRegion: true,
        excludeSemantics: true,
        child: ListView(
          padding: const EdgeInsets.all(HoreliaSpacing.s16),
          children: [
            for (var i = 0; i < 6; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: HoreliaSpacing.s12),
                child: HSkeleton(
                  height: HAgendaScale.listEntryMinHeight,
                  borderRadius: HoreliaRadii.thumbRadius,
                ),
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(HoreliaSpacing.s24),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.cardRadius,
          boxShadow: HoreliaShadows.card,
        ),
        clipBehavior: Clip.antiAlias,
        child: HAgendaTimelineSkeleton(semanticLabel: l10n.agendaLoading),
      ),
    );
  }
}

/// "Nenhum horário neste dia", with "Ver a semana".
class AgendaEmptyView extends StatelessWidget {
  const AgendaEmptyView({required this.week, this.onSeeWeek, super.key});

  final bool week;
  final VoidCallback? onSeeWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateCard(
      child: HStateView(
        icon: HoreliaIcons.calendar,
        title: week ? l10n.agendaEmptyWeekTitle : l10n.agendaEmptyTitle,
        message: l10n.agendaEmptyMessage,
        actionLabel: week ? null : l10n.agendaEmptyAction,
        onAction: week ? null : onSeeWeek,
      ),
    );
  }
}

/// "Sem acesso a este salão".
class AgendaNoPermissionView extends StatelessWidget {
  const AgendaNoPermissionView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateCard(
      child: HStateView(
        icon: HoreliaIcons.noAccess,
        title: l10n.agendaNoPermissionTitle,
        message: l10n.agendaNoPermissionMessage,
        actionLabel: l10n.agendaChooseOther,
        onAction: () => const EstablishmentsRoute(list: true).go(context),
      ),
    );
  }
}

/// A salon she has no link to.
class AgendaNotFoundView extends StatelessWidget {
  const AgendaNotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateCard(
      child: HStateView(
        icon: HoreliaIcons.search,
        title: l10n.notFoundTitle,
        message: l10n.notFoundMessage,
        actionLabel: l10n.notFoundAction,
        onAction: () => const EstablishmentsRoute(list: true).go(context),
      ),
    );
  }
}

/// Opening failed: "Você está sem conexão" or "Algo deu errado".
class AgendaFailureView extends StatelessWidget {
  const AgendaFailureView({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = failure is NetworkFailure
        ? (
            icon: HoreliaIcons.offline,
            title: l10n.agendaOfflineTitle,
            message: l10n.agendaOfflineMessage,
          )
        : failureMessage(l10n, failure);
    return _StateCard(
      child: HStateView(
        icon: message.icon,
        title: message.title,
        message: message.message,
        actionLabel: l10n.retry,
        onAction: onRetry,
      ),
    );
  }
}

/// No connection with the agenda open: the agenda of that moment stays,
/// the actions are off.
class OfflineNotice extends StatelessWidget {
  const OfflineNotice({required this.since, required this.zone, super.key});

  final DateTime since;
  final EstablishmentTimeZone zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HAlert(
      icon: HoreliaIcons.offline,
      tone: HAlertTone.warning,
      lead: l10n.agendaOfflineSince(formatInstant(since, zone)),
      message: l10n.agendaOfflineExplain,
      announce: true,
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_state.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_view_model.dart';
import 'package:horelia_negocios/features/team_access/ui/views/team_access_page.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Acesso ao Negócios" in the record of a professional (spec 009, NGW-10;
/// spec 010, US-109): the situation, "Dar acesso" (an invitation linked to
/// the record), "Tirar acesso" and "Devolver". Only the owner sees it: for
/// the others the database refuses the team access and the block hides.
class StaffAccessBlock extends StatelessWidget {
  const StaffAccessBlock({
    required this.establishmentId,
    required this.staffMemberId,
    super.key,
  });

  final String establishmentId;
  final String staffMemberId;

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<TeamAccessViewModel>()) {
      return const SizedBox.shrink();
    }
    return BlocProvider(
      create: (_) {
        final viewModel = getIt<TeamAccessViewModel>(param1: establishmentId);
        unawaited(viewModel.load());
        return viewModel;
      },
      child: _Block(
        establishmentId: establishmentId,
        staffMemberId: staffMemberId,
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.establishmentId, required this.staffMemberId});

  final String establishmentId;
  final String staffMemberId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<TeamAccessViewModel, TeamAccessState>(
      builder: (context, state) {
        if (state is! TeamAccessReady) return const SizedBox.shrink();
        final viewModel = context.read<TeamAccessViewModel>();
        TeamAccessEntry? entry;
        for (final item in state.entries) {
          if (item.staffMemberId == staffMemberId) entry = item;
        }
        final access = entry?.access ?? TeamAccessStatus.none;
        final invitation = entry?.invitation;
        final busy = state.busy;
        final message = switch (access) {
          TeamAccessStatus.none => l10n.staffAccessNoneMessage,
          TeamAccessStatus.invited => l10n.staffAccessInvitedMessage(
            invitation?.emailMasked ?? '•••',
            invitation?.expiresAt == null
                ? ''
                : formatInstantDay(
                    l10n,
                    invitation!.expiresAt!,
                    EstablishmentTimeZone.saoPaulo,
                  ),
          ),
          TeamAccessStatus.awaiting => l10n.staffAccessAwaitingMessage,
          TeamAccessStatus.active => l10n.staffAccessActiveMessage,
          TeamAccessStatus.inactive => l10n.staffAccessInactiveMessage,
        };
        final (situation, tone) = switch (access) {
          TeamAccessStatus.active => (
            l10n.teamAccessWithAccess,
            HTagTone.success,
          ),
          TeamAccessStatus.invited => (
            l10n.teamAccessInvited(''),
            HTagTone.highlight,
          ),
          TeamAccessStatus.awaiting => (
            l10n.teamAccessAwaiting,
            HTagTone.warning,
          ),
          TeamAccessStatus.none => (l10n.teamAccessNone, HTagTone.neutral),
          TeamAccessStatus.inactive => (
            l10n.teamAccessInactive,
            HTagTone.neutral,
          ),
        };
        return HCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s8,
            children: [
              Row(
                spacing: HoreliaSpacing.s8,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.staffAccessTitle,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                  ),
                  HTag(
                    label: situation.replaceAll(RegExp(r' · .*$'), ''),
                    tone: tone,
                  ),
                ],
              ),
              Text(
                message,
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
              if (state.refusal case final AppFailure failure)
                HAlert(
                  tone: HAlertTone.error,
                  message: teamRefusalLine(l10n, failure),
                  announce: true,
                ),
              Wrap(
                spacing: HoreliaSpacing.s8,
                children: [
                  if (access == TeamAccessStatus.none)
                    HButton.primary(
                      label: l10n.teamAccessGiveAccess,
                      size: HButtonSize.compact,
                      onPressed: busy
                          ? null
                          : () => unawaited(
                              showInviteDialog(
                                context,
                                entries: [
                                  ...state.entries,
                                  if (entry == null)
                                    TeamAccessEntry(
                                      displayName: '',
                                      access: TeamAccessStatus.none,
                                      staffMemberId: staffMemberId,
                                    ),
                                ],
                                staffMemberId: staffMemberId,
                              ),
                            ),
                    ),
                  if (access == TeamAccessStatus.active && entry != null)
                    HButton.outline(
                      label: l10n.teamAccessRemove,
                      danger: true,
                      size: HButtonSize.compact,
                      onPressed: busy
                          ? null
                          : () => unawaited(viewModel.remove(entry!)),
                    ),
                  if (access == TeamAccessStatus.inactive && entry != null)
                    HButton.outline(
                      label: l10n.teamAccessRestore,
                      size: HButtonSize.compact,
                      onPressed: busy
                          ? null
                          : () => unawaited(viewModel.restore(entry!)),
                    ),
                  if (access == TeamAccessStatus.awaiting ||
                      access == TeamAccessStatus.invited)
                    HButton.text(
                      label: l10n.salonAreaTeamAccess,
                      size: HButtonSize.compact,
                      onPressed: () =>
                          TeamAccessRoute(establishmentId: establishmentId)
                              .go(context),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

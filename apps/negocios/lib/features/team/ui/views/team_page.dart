import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/ui/team_texts.dart';
import 'package:horelia_negocios/features/team/ui/view_models/team_state.dart';
import 'package:horelia_negocios/features/team/ui/view_models/team_view_model.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_avatar.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Width of the cards beside the team (plan, "Como funciona").
const double teamSideWidth = 296;

/// Widest the team grows.
const double teamListMaxWidth = 720;

/// Size of the circle of a professional in the list.
const double teamAvatarSize = 56;

/// NGW-09, the team of the salon (`NGW-09-*`): in the order the client sees
/// it, with the situation, "sem acesso" and the plan's usage; adding within
/// the plan, "Eu também atendo", deactivating by the sheet "O que muda"
/// (NGW-16), reactivating and moving by "Mover para cima" and "Mover para
/// baixo" (menu, keyboard and screen reader) and, in "Mudar ordem", by
/// arrows on each row.
class TeamPage extends StatelessWidget {
  const TeamPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<TeamViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _TeamScreen(establishmentId: establishmentId),
  );
}

class _TeamScreen extends StatefulWidget {
  const _TeamScreen({required this.establishmentId});

  final String establishmentId;

  @override
  State<_TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<_TeamScreen> {
  bool _ordering = false;

  TeamViewModel get _viewModel => context.read<TeamViewModel>();

  void _add() {
    if (_viewModel.tryAdd()) {
      NewStaffMemberRoute(establishmentId: widget.establishmentId).go(context);
    }
  }

  void _open(StaffMember member) => StaffMemberRoute(
    establishmentId: widget.establishmentId,
    staffMemberId: member.id,
  ).go(context);

  Future<void> _deactivate(StaffMember member) async {
    final l10n = AppLocalizations.of(context);
    final zone = await _viewModel.zoneOf(member.id);
    if (!mounted) return;
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: DeactivateStaffMember.change(member.id),
      commit: () => _viewModel.deactivate(member.id),
      zone: zone,
      texts: ChangePreviewTexts(
        title: l10n.teamDeactivateTitle(member.displayName),
        intro: l10n.staffDeactivatePreview,
        confirmLabel: l10n.teamDeactivate,
        doneTitle: l10n.teamDeactivatedTitle(member.displayName),
        directMessage: l10n.teamDeactivatedToast(member.displayName),
        danger: true,
      ),
    );
  }

  Future<void> _reactivate(StaffMember member) async {
    final l10n = AppLocalizations.of(context);
    await _viewModel.reactivate(member.id);
    if (!mounted) return;
    final state = _viewModel.state;
    if (state is TeamSuccess &&
        state.failure == null &&
        !state.limit &&
        (state.team.byId(member.id)?.active ?? false)) {
      HToast.show(
        context,
        message: l10n.teamReactivatedToast(member.displayName),
      );
    }
  }

  void _listen(BuildContext context, TeamState state) {
    if (state is! TeamSuccess || state.busyId != null) return;
    final l10n = AppLocalizations.of(context);
    final moved = state.moved;
    if (moved != null) {
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          l10n.teamMoved(moved.name, moved.position),
          Directionality.of(context),
        ),
      );
    }
    final failure = state.failure;
    if (failure != null) {
      HToast.show(context, message: teamRefusalLine(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<TeamViewModel, TeamState>(
    listener: _listen,
    builder: (context, state) {
      final team = switch (state) {
        TeamSuccess(:final team) || TeamEmpty(:final team) => team,
        _ => null,
      };
      return SalonShell(
        establishmentId: widget.establishmentId,
        part: SalonPart.team,
        canEdit: team?.canEdit,
        locked: _viewModel.busy,
        child: switch (state) {
          TeamLoading() => const _TeamLoading(),
          TeamFailure() => _TeamFailureView(state: state),
          TeamEmpty(:final team) => _TeamEmptyView(
            canEdit: team.canEdit,
            onAdd: _add,
            onAddMe: () => unawaited(_viewModel.addMe()),
          ),
          TeamSuccess(:final team, :final busyId, :final limit) => _TeamList(
            team: team,
            busy: busyId != null,
            limit: limit,
            ordering: _ordering && team.canEdit,
            onToggleOrdering: () => setState(() => _ordering = !_ordering),
            onAdd: _add,
            onAddMe: () => unawaited(_viewModel.addMe()),
            onOpen: _open,
            onDeactivate: (member) => unawaited(_deactivate(member)),
            onReactivate: (member) => unawaited(_reactivate(member)),
            onMove: (member, delta) =>
                unawaited(_viewModel.move(member.id, delta)),
            onDismissLimit: _viewModel.dismissLimit,
          ),
        },
      );
    },
  );
}

class _TeamLoading extends StatelessWidget {
  const _TeamLoading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.teamLoading,
      liveRegion: true,
      excludeSemantics: true,
      child: ListView(
        padding: const EdgeInsets.all(HoreliaSpacing.s24),
        children: [
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: HoreliaSpacing.s16),
              child: Row(
                spacing: HoreliaSpacing.s16,
                children: [
                  HSkeleton(width: teamAvatarSize, height: teamAvatarSize),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: HoreliaSpacing.s8,
                      children: [
                        HSkeleton(width: 160),
                        HSkeleton(width: 220, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TeamFailureView extends StatelessWidget {
  const _TeamFailureView({required this.state});

  final TeamFailure state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A salon she has no link to, opened by its address (rule 15,
    // FR-052): "não encontrada", with the way to her salons.
    if (state.failure case NotFoundFailure() || PermissionFailure()) {
      return TeamCentered(
        child: HStateView(
          icon: HoreliaIcons.search,
          title: l10n.notFoundTitle,
          message: l10n.notFoundMessage,
          actionLabel: l10n.notFoundAction,
          onAction: () => const EstablishmentsRoute(list: true).go(context),
        ),
      );
    }
    return TeamCentered(
      child: HStateView(
        icon: state.offline ? HoreliaIcons.offline : HoreliaIcons.error,
        title: state.offline ? l10n.errorOfflineTitle : l10n.errorGenericTitle,
        message: state.offline
            ? l10n.teamOfflineMessage
            : l10n.errorGenericMessage,
        actionLabel: l10n.previewRetry,
        onAction: () => unawaited(context.read<TeamViewModel>().retry()),
      ),
    );
  }
}

class _TeamEmptyView extends StatelessWidget {
  const _TeamEmptyView({
    required this.canEdit,
    required this.onAdd,
    required this.onAddMe,
  });

  final bool canEdit;
  final VoidCallback onAdd;
  final VoidCallback onAddMe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TeamCentered(
      child: HStateView(
        icon: HoreliaIcons.team,
        title: l10n.teamEmptyTitle,
        message: canEdit ? l10n.teamEmptyMessage : l10n.teamEmptyReadOnly,
        actionLabel: canEdit ? l10n.teamAdd : null,
        onAction: canEdit ? onAdd : null,
        secondaryLabel: canEdit ? l10n.teamAddMe : null,
        onSecondary: canEdit ? onAddMe : null,
      ),
    );
  }
}

typedef _MemberAction = void Function(StaffMember member);

class _TeamList extends StatelessWidget {
  const _TeamList({
    required this.team,
    required this.busy,
    required this.limit,
    required this.ordering,
    required this.onToggleOrdering,
    required this.onAdd,
    required this.onAddMe,
    required this.onOpen,
    required this.onDeactivate,
    required this.onReactivate,
    required this.onMove,
    required this.onDismissLimit,
  });

  final SalonTeam team;
  final bool busy;
  final bool limit;
  final bool ordering;
  final VoidCallback onToggleOrdering;
  final VoidCallback onAdd;
  final VoidCallback onAddMe;
  final _MemberAction onOpen;
  final _MemberAction onDeactivate;
  final _MemberAction onReactivate;
  final void Function(StaffMember member, int delta) onMove;
  final VoidCallback onDismissLimit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final canEdit = team.canEdit;
    final plan = team.plan;
    final active = team.active;
    final inactive = team.inactive;
    final header = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s12,
      runSpacing: HoreliaSpacing.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.teamTitle,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        Wrap(
          spacing: HoreliaSpacing.s12,
          runSpacing: HoreliaSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (plan?.maxActiveStaff != null)
              HTag(
                label: l10n.staffPlanUsage(
                  plan!.activeStaff,
                  plan.maxActiveStaff!,
                  plan.name,
                ),
                tone: plan.over ? HTagTone.warning : HTagTone.highlight,
                icon: HoreliaIcons.team,
              ),
            if (canEdit)
              HButton.outline(
                label: ordering ? l10n.teamReorderDone : l10n.teamReorder,
                leadingIcon: ordering
                    ? HoreliaIcons.selected
                    : HoreliaIcons.sort,
                size: HButtonSize.compact,
                onPressed: busy ? null : onToggleOrdering,
              ),
            if (canEdit && wide)
              HButton.primary(
                label: l10n.teamAdd,
                leadingIcon: HoreliaIcons.add,
                size: HButtonSize.compact,
                onPressed: busy ? null : onAdd,
              ),
          ],
        ),
      ],
    );
    final limitTexts = plan == null ? null : planLimitTexts(l10n, plan);
    final list = ListView(
      padding: EdgeInsets.fromLTRB(
        wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
        HoreliaSpacing.s20,
        wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
        HoreliaSpacing.s32,
      ),
      children: [
        header,
        if (!canEdit) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          Text(
            l10n.teamReadOnlyHint,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ],
        if (limit && limitTexts != null) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          Semantics(
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                HAlert(
                  tone: HAlertTone.warning,
                  lead: limitTexts.lead,
                  message: limitTexts.message,
                  announce: true,
                ),
                HButton.text(
                  label: l10n.teamLimitDismiss,
                  size: HButtonSize.compact,
                  onPressed: onDismissLimit,
                ),
              ],
            ),
          ),
        ] else if (plan != null && plan.over && canEdit) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          HAlert(
            tone: HAlertTone.warning,
            lead: l10n.teamOverPlanLead,
            message: l10n.teamOverPlanMessage,
          ),
        ],
        if (active.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          _Group(
            members: active,
            canEdit: canEdit,
            busy: busy,
            ordering: ordering,
            onOpen: onOpen,
            onDeactivate: onDeactivate,
            onReactivate: onReactivate,
            onMove: onMove,
          ),
        ],
        if (canEdit && team.me == null) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          _AddMeCard(busy: busy, onAddMe: onAddMe),
        ],
        if (inactive.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s24),
          Wrap(
            spacing: HoreliaSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.teamInactiveTitle,
                  style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                ),
              ),
              Text(
                l10n.teamInactiveHint,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          _Group(
            members: inactive,
            canEdit: canEdit,
            busy: busy,
            ordering: ordering,
            onOpen: onOpen,
            onDeactivate: onDeactivate,
            onReactivate: onReactivate,
            onMove: onMove,
          ),
        ],
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: list),
          if (canEdit)
            Padding(
              padding: EdgeInsets.fromLTRB(
                HoreliaSpacing.s16,
                HoreliaSpacing.s8,
                HoreliaSpacing.s16,
                HoreliaSpacing.bottomAction(context),
              ),
              child: HButton.primary(
                label: l10n.teamAdd,
                leadingIcon: HoreliaIcons.add,
                expand: true,
                onPressed: busy ? null : onAdd,
              ),
            ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: teamListMaxWidth),
              child: list,
            ),
          ),
        ),
        SizedBox(
          width: teamSideWidth,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              0,
              HoreliaSpacing.s20,
              HoreliaSpacing.s24,
              HoreliaSpacing.s32,
            ),
            children: [
              if (plan?.maxActiveStaff != null) ...[
                _PlanCard(plan: plan!),
                const SizedBox(height: HoreliaSpacing.s16),
              ],
              const _HowItWorks(),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final PlanUsage plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final texts = planLimitTexts(l10n, plan);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            l10n.teamPlanTitle(plan.name),
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
          Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Text(
                l10n.teamPlanCount(plan.activeStaff, plan.maxActiveStaff!),
                style: HoreliaTextStyles.displayMd.copyWith(color: colors.plum),
              ),
              Expanded(
                child: Text(
                  l10n.teamPlanActive,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
            ],
          ),
          Text(
            '${texts.lead} ${texts.message}',
            style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            l10n.teamHowTitle,
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
          for (final line in [
            l10n.teamHowOrder,
            l10n.teamHowDeactivate,
            l10n.teamHowBooked,
          ])
            Text(
              '• $line',
              style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
            ),
        ],
      ),
    );
  }
}

class _AddMeCard extends StatelessWidget {
  const _AddMeCard({required this.busy, required this.onAddMe});

  final bool busy;
  final VoidCallback onAddMe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Wrap(
        spacing: HoreliaSpacing.s16,
        runSpacing: HoreliaSpacing.s12,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s4,
              children: [
                Text(
                  l10n.teamAddMeTitle,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                Text(
                  l10n.teamAddMeMessage,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          HButton.outline(
            label: l10n.teamAddMe,
            size: HButtonSize.compact,
            onPressed: busy ? null : onAddMe,
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({
    required this.members,
    required this.canEdit,
    required this.busy,
    required this.ordering,
    required this.onOpen,
    required this.onDeactivate,
    required this.onReactivate,
    required this.onMove,
  });

  final List<StaffMember> members;
  final bool canEdit;
  final bool busy;
  final bool ordering;
  final _MemberAction onOpen;
  final _MemberAction onDeactivate;
  final _MemberAction onReactivate;
  final void Function(StaffMember member, int delta) onMove;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        children: [
          for (final (index, member) in members.indexed) ...[
            if (index > 0) Divider(height: 1, color: colors.line),
            _MemberRow(
              member: member,
              first: index == 0,
              last: index == members.length - 1,
              canEdit: canEdit,
              busy: busy,
              ordering: ordering,
              onOpen: () => onOpen(member),
              onDeactivate: () => onDeactivate(member),
              onReactivate: () => onReactivate(member),
              onMove: (delta) => onMove(member, delta),
            ),
          ],
        ],
      ),
    );
  }
}

enum _MenuAction { edit, deactivate, up, down }

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.first,
    required this.last,
    required this.canEdit,
    required this.busy,
    required this.ordering,
    required this.onOpen,
    required this.onDeactivate,
    required this.onReactivate,
    required this.onMove,
  });

  final StaffMember member;
  final bool first;
  final bool last;
  final bool canEdit;
  final bool busy;
  final bool ordering;
  final VoidCallback onOpen;
  final VoidCallback onDeactivate;
  final VoidCallback onReactivate;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final erasedAt = member.dataErasedAt;
    final role = [
      ?member.roleShort,
      ?member.roleLong,
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    final details = [
      if (member.isMe) l10n.teamMeBadge,
      l10n.teamServicesCount(member.serviceIds.length),
    ].join(' · ');
    return InkWell(
      onTap: busy ? null : onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s16,
          vertical: HoreliaSpacing.s12,
        ),
        child: Row(
          spacing: HoreliaSpacing.s14,
          children: [
            StaffAvatar(name: member.displayName, url: member.photo?.smallUrl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s4,
                children: [
                  Wrap(
                    spacing: HoreliaSpacing.s8,
                    runSpacing: HoreliaSpacing.s4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        member.displayName,
                        style: HoreliaTextStyles.label.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      if (member.active)
                        HTag(
                          label: l10n.teamStatusActive,
                          tone: HTagTone.success,
                        )
                      else
                        HTag(
                          label: l10n.teamStatusInactive,
                          tone: HTagTone.neutral,
                        ),
                      if (member.access == StaffAccess.noAccess)
                        HTag(
                          label: l10n.teamNoAccess,
                          tone: HTagTone.neutral,
                          icon: HoreliaIcons.noAccess,
                        ),
                    ],
                  ),
                  if (role.isNotEmpty)
                    Text(
                      role,
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  Text(
                    erasedAt != null
                        ? l10n.teamDataErased(_day(erasedAt))
                        : member.access == StaffAccess.noAccess
                        ? l10n.teamNoAccessHint
                        : details,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (ordering) ...[
              HIconButton(
                icon: HoreliaIcons.collapse,
                label: l10n.teamMoveUpOf(member.displayName),
                disabled: first || busy,
                onPressed: () => onMove(-1),
              ),
              HIconButton(
                icon: HoreliaIcons.expand,
                label: l10n.teamMoveDownOf(member.displayName),
                disabled: last || busy,
                onPressed: () => onMove(1),
              ),
            ] else if (canEdit && !member.active)
              HButton.text(
                label: l10n.teamReactivate,
                size: HButtonSize.compact,
                onPressed: busy ? null : onReactivate,
              )
            else if (canEdit)
              _MemberMenu(
                member: member,
                first: first,
                last: last,
                busy: busy,
                onSelected: (action) => switch (action) {
                  _MenuAction.edit => onOpen(),
                  _MenuAction.deactivate => onDeactivate(),
                  _MenuAction.up => onMove(-1),
                  _MenuAction.down => onMove(1),
                },
              ),
          ],
        ),
      ),
    );
  }

  /// "12/01/2026", the day of the erasing in Brasília time.
  static String _day(DateTime instant) {
    final local = ZonedDateTime.fromUtc(
      instant,
      EstablishmentTimeZone.saoPaulo,
    );
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year}';
  }
}

class _MemberMenu extends StatelessWidget {
  const _MemberMenu({
    required this.member,
    required this.first,
    required this.last,
    required this.busy,
    required this.onSelected,
  });

  final StaffMember member;
  final bool first;
  final bool last;
  final bool busy;
  final ValueChanged<_MenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    PopupMenuItem<_MenuAction> item(
      _MenuAction action,
      String label,
      IconData icon, {
      bool enabled = true,
      bool danger = false,
    }) => PopupMenuItem(
      value: action,
      enabled: enabled,
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Icon(
            icon,
            size: HoreliaSizes.iconMd,
            color: danger ? colors.error : colors.plum,
          ),
          Text(
            label,
            style: HoreliaTextStyles.body.copyWith(
              color: danger ? colors.error : colors.ink,
            ),
          ),
        ],
      ),
    );
    return PopupMenuButton<_MenuAction>(
      tooltip: l10n.teamActions(member.displayName),
      enabled: !busy,
      color: colors.surface,
      icon: Icon(HoreliaIcons.list, color: colors.plum),
      onSelected: onSelected,
      itemBuilder: (_) => [
        item(_MenuAction.edit, l10n.teamEdit, HoreliaIcons.edit),
        item(
          _MenuAction.up,
          l10n.teamMoveUp,
          HoreliaIcons.collapse,
          enabled: !first,
        ),
        item(
          _MenuAction.down,
          l10n.teamMoveDown,
          HoreliaIcons.expand,
          enabled: !last,
        ),
        item(
          _MenuAction.deactivate,
          l10n.teamDeactivate,
          HoreliaIcons.userRemoved,
          danger: true,
        ),
      ],
    );
  }
}

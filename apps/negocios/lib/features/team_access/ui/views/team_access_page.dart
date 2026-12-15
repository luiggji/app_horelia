import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_state.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The address of the link of an invitation, on this same site
/// (`/#/join?token=`; the app keeps its address after the "#").
String invitationLink(String token, {Uri? base}) {
  final page = (base ?? Uri.base).replace(query: '', fragment: '');
  final origin = page.toString().replaceAll(RegExp(r'[?#]+$'), '');
  return '$origin#${JoinRoute(token: token).location}';
}

/// The line of a refusal of the team access (the database decides).
String teamRefusalLine(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      ConflictFailure(code: ConflictCodes.staffLimitReached, :final detail) =>
        _limitLine(l10n, int.tryParse(detail ?? '')),
      ConflictFailure(code: 'last_owner') => l10n.refusalLastOwner,
      ConflictFailure(code: ConflictCodes.alreadyInvited) =>
        l10n.refusalAlreadyInvited,
      ConflictFailure(code: 'already_member') => l10n.refusalAlreadyMember,
      // The pace and the ceiling of the sends (audit A3, 20261205122600).
      ConflictFailure(code: 'invitation_sent_recently') =>
        l10n.refusalInvitationSentRecently,
      ConflictFailure(code: 'invitation_daily_limit') =>
        l10n.refusalInvitationDailyLimit,
      ConflictFailure(code: ConflictCodes.establishmentSuspended) =>
        l10n.refusalSuspended,
      ConflictFailure(code: 'staff_member_already_linked') =>
        l10n.refusalStaffLinked,
      ConflictFailure(code: 'staff_member_required') =>
        l10n.refusalStaffRequired,
      ConflictFailure(code: 'invalid_email') => l10n.refusalInvalidEmail,
      _ => invitationFailureLine(l10n, failure),
    };

String _limitLine(AppLocalizations l10n, int? limit) => limit == null
    ? l10n.refusalStaffLimitNoNumber
    : l10n.refusalStaffLimit(limit);

/// The words of [role] in the team.
String teamRoleLabel(AppLocalizations l10n, MembershipRole role) =>
    switch (role) {
      MembershipRole.owner => l10n.roleOwner,
      MembershipRole.manager => l10n.inviteDialogRoleManager,
      MembershipRole.professional => l10n.roleProfessional,
    };

/// NGW-35, the team access (`/e/:id/access`; `/e/:id/team` is the team
/// of spec 009): only the owner (FR-016, FR-018).
class TeamAccessPage extends StatelessWidget {
  const TeamAccessPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<TeamAccessViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _TeamAccess(establishmentId: establishmentId),
  );
}

class _TeamAccess extends StatelessWidget {
  const _TeamAccess({required this.establishmentId});

  final String establishmentId;

  String? _doneLine(AppLocalizations l10n, TeamAccessReady state) {
    final name = state.doneName ?? '';
    return switch (state.done) {
      null => null,
      TeamDone.invitedByEmail => l10n.inviteSentEmail,
      TeamDone.invitedByLink => null,
      TeamDone.resent => l10n.teamAccessResent,
      TeamDone.cancelled => l10n.teamAccessCancelled,
      TeamDone.confirmed => l10n.teamAccessConfirmed(name),
      TeamDone.declined => l10n.teamAccessDeclined,
      TeamDone.roleChanged => l10n.teamAccessRoleChanged(name),
      TeamDone.removed => l10n.teamAccessRemoved(name),
      TeamDone.restored => l10n.teamAccessRestored(name),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<TeamAccessViewModel, TeamAccessState>(
      listenWhen: (previous, current) =>
          current is TeamAccessReady && current.done != null,
      listener: (context, state) {
        final line = _doneLine(l10n, state as TeamAccessReady);
        if (line != null) HToast.show(context, message: line);
      },
      builder: (context, state) {
        final viewModel = context.read<TeamAccessViewModel>();
        final ready = state is TeamAccessReady ? state : null;
        final busy = ready?.busy ?? false;
        return SalonShell(
          establishmentId: establishmentId,
          area: SalonArea.teamAccess,
          locked: busy,
          child: PopScope(
            canPop: !busy,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(HoreliaSpacing.s20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: HoreliaSpacing.s16,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: HoreliaSpacing.s8,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  l10n.teamAccessTitle,
                                  style: HoreliaTextStyles.titleLg.copyWith(
                                    color: colors.plum,
                                  ),
                                ),
                              ),
                              Text(
                                l10n.teamAccessIntro,
                                style: HoreliaTextStyles.body.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                            ],
                          ),
                          if (ready != null)
                            HButton.primary(
                              label: l10n.teamAccessInvite,
                              leadingIcon: HoreliaIcons.add,
                              size: HButtonSize.compact,
                              onPressed: busy
                                  ? null
                                  : () => unawaited(
                                      showInviteDialog(
                                        context,
                                        entries: ready.entries,
                                      ),
                                    ),
                            ),
                        ],
                      ),
                      ...switch (state) {
                        TeamAccessLoading() => [
                          Semantics(
                            label: l10n.loading,
                            liveRegion: true,
                            excludeSemantics: true,
                            child: const Column(
                              spacing: HoreliaSpacing.s8,
                              children: [
                                HSkeleton(
                                  height: 72,
                                  borderRadius: HoreliaRadii.cardRadius,
                                ),
                                HSkeleton(
                                  height: 72,
                                  borderRadius: HoreliaRadii.cardRadius,
                                ),
                                HSkeleton(
                                  height: 72,
                                  borderRadius: HoreliaRadii.cardRadius,
                                ),
                              ],
                            ),
                          ),
                        ],
                        TeamAccessOwnerOnly() => [
                          HStateView(
                            icon: HoreliaIcons.locked,
                            title: l10n.teamAccessOwnerOnlyTitle,
                            message: l10n.teamAccessOwnerOnlyMessage,
                          ),
                        ],
                        TeamAccessFailure(:final failure) => [
                          HStateView(
                            icon: failureMessage(l10n, failure).icon,
                            title: failureMessage(l10n, failure).title,
                            message: l10n.teamAccessLoadFailed,
                            actionLabel: l10n.bannerRetry,
                            onAction: () => unawaited(viewModel.load()),
                          ),
                        ],
                        TeamAccessReady() => [
                          if (state.refusal case final AppFailure failure)
                            HAlert(
                              tone: HAlertTone.error,
                              message: teamRefusalLine(l10n, failure),
                              announce: true,
                            ),
                          if (state.link?.token case final String token)
                            InvitationLinkCard(link: invitationLink(token)),
                          if (state.entries.length <= 1)
                            HAlert(message: l10n.teamAccessEmpty),
                          HCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (final entry in state.entries)
                                  _Line(
                                    entry: entry,
                                    establishmentId: establishmentId,
                                    entries: state.entries,
                                    enabled: !busy,
                                  ),
                              ],
                            ),
                          ),
                        ],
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
}

/// The link of an invitation just made, to send by WhatsApp.
class InvitationLinkCard extends StatelessWidget {
  const InvitationLinkCard({required this.link, super.key});

  final String link;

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
            l10n.inviteLinkTitle,
            style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
          ),
          Text(
            l10n.inviteLinkMessage,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          // Text she can select; "Copiar o link" is the control (T114).
          SelectionArea(
            child: Text(
              link,
              style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
            ),
          ),
          HButton.outline(
            label: l10n.inviteLinkCopy,
            size: HButtonSize.compact,
            leadingIcon: HoreliaIcons.document,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link));
              if (context.mounted) {
                HToast.show(context, message: l10n.inviteLinkCopied);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.entry,
    required this.establishmentId,
    required this.entries,
    required this.enabled,
  });

  final TeamAccessEntry entry;
  final String establishmentId;
  final List<TeamAccessEntry> entries;
  final bool enabled;

  /// Her own line: the database does not say it, so it is the line of her
  /// record in the salon open (`get_my_access`).
  bool get _isMe {
    if (entry.isMe) return true;
    final mine = getIt.isRegistered<AccessGate>()
        ? getIt<AccessGate>().current(establishmentId)?.staffMemberId
        : null;
    return mine != null && entry.staffMemberId == mine;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<TeamAccessViewModel>();
    final invitation = entry.invitation;
    final role = entry.role;
    final isMe = _isMe;
    final roleText = role == null ? null : teamRoleLabel(l10n, role);
    final (situation, tone) = switch (entry.access) {
      TeamAccessStatus.active => (l10n.teamAccessWithAccess, HTagTone.success),
      TeamAccessStatus.invited => (
        invitation?.expiresAt == null
            ? l10n.teamAccessInvited('')
            : l10n.teamAccessInvited(
                formatInstantDay(
                  l10n,
                  invitation!.expiresAt!,
                  EstablishmentTimeZone.saoPaulo,
                ),
              ),
        HTagTone.highlight,
      ),
      TeamAccessStatus.awaiting => (l10n.teamAccessAwaiting, HTagTone.warning),
      TeamAccessStatus.none => (l10n.teamAccessNone, HTagTone.neutral),
      TeamAccessStatus.inactive => (l10n.teamAccessInactive, HTagTone.neutral),
    };
    final acceptor = _acceptor(l10n, invitation);
    final detail = switch (entry.access) {
      TeamAccessStatus.awaiting when acceptor != null =>
        l10n.teamAccessAwaitingFrom(acceptor),
      TeamAccessStatus.invited => invitation?.emailMasked,
      TeamAccessStatus.none => l10n.teamAccessNoneHint,
      _ => null,
    };
    final actions = <Widget>[
      if (entry.access == TeamAccessStatus.none)
        HButton.outline(
          label: l10n.teamAccessGiveAccess,
          size: HButtonSize.compact,
          onPressed: enabled
              ? () => unawaited(
                  showInviteDialog(
                    context,
                    entries: entries,
                    staffMemberId: entry.staffMemberId,
                  ),
                )
              : null,
        ),
      if (entry.access == TeamAccessStatus.invited)
        HButton.outline(
          label: l10n.teamAccessResend,
          size: HButtonSize.compact,
          onPressed: enabled ? () => unawaited(viewModel.resend(entry)) : null,
        ),
      if (entry.access == TeamAccessStatus.awaiting)
        HButton.primary(
          label: l10n.teamAccessConfirm,
          size: HButtonSize.compact,
          onPressed: enabled
              ? () => unawaited(_confirmAwaiting(context, entry))
              : null,
        ),
      if (entry.access == TeamAccessStatus.inactive)
        HButton.outline(
          label: l10n.teamAccessRestore,
          size: HButtonSize.compact,
          onPressed: enabled ? () => unawaited(viewModel.restore(entry)) : null,
        ),
      // On any line, her own and another owner's included: the database
      // refuses what is not allowed (the only owner, `last_owner`).
      if (entry.access == TeamAccessStatus.active ||
          entry.access == TeamAccessStatus.invited)
        PopupMenuButton<String>(
          tooltip: l10n.teamAccessActions(entry.displayName),
          enabled: enabled,
          color: colors.surface,
          onSelected: (action) => unawaited(_menu(context, action, entry)),
          itemBuilder: (_) => [
            if (entry.access == TeamAccessStatus.invited)
              PopupMenuItem(
                value: 'cancel',
                child: Text(l10n.teamAccessCancel),
              ),
            if (entry.access == TeamAccessStatus.active) ...[
              PopupMenuItem(
                value: 'role',
                child: Text(l10n.teamAccessChangeRole),
              ),
              if (entry.staffMemberId != null && salonSettingsEnabled())
                PopupMenuItem(
                  value: 'record',
                  child: Text(l10n.teamAccessOpenRecord),
                ),
              PopupMenuItem(
                value: 'remove',
                child: Text(l10n.teamAccessRemove),
              ),
            ],
          ],
          child: const SizedBox.square(
            dimension: HoreliaSizes.touchTarget,
            child: Icon(HoreliaIcons.expand),
          ),
        ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: HoreliaSpacing.s12,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: HoreliaSpacing.s12,
        runSpacing: HoreliaSpacing.s8,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 220, maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s4,
              children: [
                Text(
                  isMe
                      ? '${entry.displayName} · ${l10n.teamAccessYou}'
                      : entry.displayName,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                if (roleText != null)
                  Text(
                    roleText,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                if (detail != null)
                  Text(
                    detail,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  runSpacing: HoreliaSpacing.s4,
                  children: [
                    HTag(label: situation, tone: tone),
                    if (invitation?.emailFailed ?? false)
                      HTag(
                        label: l10n.teamAccessEmailFailed,
                        tone: HTagTone.warning,
                      ),
                  ],
                ),
              ],
            ),
          ),
          Wrap(
            spacing: HoreliaSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
        ],
      ),
    );
  }

  Future<void> _menu(
    BuildContext context,
    String action,
    TeamAccessEntry entry,
  ) async {
    final viewModel = context.read<TeamAccessViewModel>();
    switch (action) {
      case 'cancel':
        await viewModel.cancel(entry);
      case 'record':
        StaffMemberRoute(
          establishmentId: establishmentId,
          staffMemberId: entry.staffMemberId!,
        ).go(context);
      case 'role':
        final role = await showDialog<MembershipRole>(
          context: context,
          barrierColor: HoreliaColors.of(context).scrim,
          builder: (_) => _RoleDialog(entry: entry),
        );
        if (role != null) await viewModel.changeRole(entry, role);
      case 'remove':
        final l10n = AppLocalizations.of(context);
        final yes = await _ask(
          context,
          title: l10n.removeDialogTitle(entry.displayName),
          message: l10n.removeDialogMessage,
          confirm: l10n.teamAccessRemove,
          danger: true,
        );
        if (yes) await viewModel.remove(entry);
    }
  }

  /// Who accepted the link (US-103 scenario 5): the name and the whole
  /// e-mail of the account, next to the record that will be linked.
  static String? _acceptor(AppLocalizations l10n, TeamInvitation? invitation) {
    final name = invitation?.acceptorName;
    final email = invitation?.acceptorEmail;
    if (name != null && email != null) {
      return l10n.teamAccessAcceptor(name, email);
    }
    return name ?? email;
  }

  Future<void> _confirmAwaiting(
    BuildContext context,
    TeamAccessEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<TeamAccessViewModel>();
    final answer = await showDialog<bool>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (dialog) => AlertDialog(
        backgroundColor: HoreliaColors.of(dialog).surface,
        title: Text(l10n.confirmDialogTitle(entry.displayName)),
        // The role right under the title, so she knows what she confirms
        // (a link for the management has no record to name it).
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s8,
          children: [
            if (entry.role case final MembershipRole role)
              Text(
                teamRoleLabel(l10n, role),
                style: HoreliaTextStyles.label.copyWith(
                  color: HoreliaColors.of(dialog).ink,
                ),
              ),
            Text(
              l10n.confirmDialogMessage(
                _acceptor(l10n, entry.invitation) ?? entry.displayName,
              ),
            ),
          ],
        ),
        actions: [
          HButton.text(
            label: l10n.confirmDialogDecline,
            onPressed: () => Navigator.of(dialog).pop(false),
          ),
          HButton.primary(
            label: l10n.confirmDialogConfirm,
            onPressed: () => Navigator.of(dialog).pop(true),
          ),
        ],
      ),
    );
    if (answer == true) await viewModel.confirm(entry);
    if (answer == false) await viewModel.decline(entry);
  }
}

Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
  bool danger = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    barrierColor: HoreliaColors.of(context).scrim,
    builder: (dialog) => AlertDialog(
      backgroundColor: HoreliaColors.of(dialog).surface,
      title: Text(title),
      content: Text(message),
      actions: [
        HButton.text(
          label: l10n.inviteDialogCancel,
          onPressed: () => Navigator.of(dialog).pop(false),
        ),
        HButton.primary(
          label: confirm,
          danger: danger,
          onPressed: () => Navigator.of(dialog).pop(true),
        ),
      ],
    ),
  );
  return answer ?? false;
}

class _RoleDialog extends StatefulWidget {
  const _RoleDialog({required this.entry});

  final TeamAccessEntry entry;

  @override
  State<_RoleDialog> createState() => _RoleDialogState();
}

class _RoleDialogState extends State<_RoleDialog> {
  late MembershipRole _role = widget.entry.role ?? MembershipRole.manager;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      backgroundColor: HoreliaColors.of(context).surface,
      title: Text(l10n.roleDialogTitle(widget.entry.displayName)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          HOptionGroup<MembershipRole>(
            semanticLabel: l10n.inviteDialogRole,
            value: _role,
            options: [
              for (final role in MembershipRole.values)
                HOption(value: role, label: teamRoleLabel(l10n, role)),
            ],
            onChanged: (role) => setState(() => _role = role),
          ),
          if (_role == MembershipRole.owner) Text(l10n.roleOwnerHint),
        ],
      ),
      actions: [
        HButton.text(
          label: l10n.inviteDialogCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        HButton.primary(
          label: l10n.roleDialogSave,
          onPressed: () => Navigator.of(context).pop(_role),
        ),
      ],
    );
  }
}

/// "Convidar" (and "Dar acesso" with [staffMemberId]): the role, by e-mail
/// or by link, and for a professional the record it is linked to, or a new
/// one (FR-014, FR-015, FR-059).
Future<void> showInviteDialog(
  BuildContext context, {
  required List<TeamAccessEntry> entries,
  String? staffMemberId,
}) {
  final viewModel = context.read<TeamAccessViewModel>();
  return showDialog<void>(
    context: context,
    barrierColor: HoreliaColors.of(context).scrim,
    builder: (_) => BlocProvider.value(
      value: viewModel,
      child: InviteDialog(entries: entries, staffMemberId: staffMemberId),
    ),
  );
}

/// The form of an invitation.
class InviteDialog extends StatefulWidget {
  const InviteDialog({required this.entries, this.staffMemberId, super.key});

  final List<TeamAccessEntry> entries;
  final String? staffMemberId;

  @override
  State<InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<InviteDialog> {
  static const String _newRecord = '__new__';

  late MembershipRole _role = widget.staffMemberId == null
      ? MembershipRole.manager
      : MembershipRole.professional;
  bool _byEmail = true;
  late String? _record = widget.staffMemberId;
  final TextEditingController _email = TextEditingController();
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  List<TeamAccessEntry> get _records => [
    for (final entry in widget.entries)
      if (entry.staffMemberId != null &&
          (entry.access == TeamAccessStatus.none ||
              entry.access == TeamAccessStatus.inactive))
        entry,
  ];

  bool get _complete {
    if (_byEmail && _email.text.trim().isEmpty) return false;
    if (_role != MembershipRole.professional) return true;
    if (_record == _newRecord) return _name.text.trim().isNotEmpty;
    return _record != null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<TeamAccessViewModel, TeamAccessState>(
      listenWhen: (previous, current) =>
          previous is TeamAccessReady &&
          previous.busy &&
          current is TeamAccessReady &&
          !current.busy &&
          current.refusal == null,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, state) {
        final ready = state is TeamAccessReady ? state : null;
        final busy = ready?.busy ?? false;
        final refusal = ready?.refusal;
        return PopScope(
          canPop: !busy,
          child: AlertDialog(
            backgroundColor: colors.surface,
            title: Text(l10n.inviteDialogTitleNoName),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s16,
                  children: [
                    Text(l10n.inviteDialogRole, style: HoreliaTextStyles.label),
                    HOptionGroup<MembershipRole>(
                      semanticLabel: l10n.inviteDialogRole,
                      value: _role,
                      options: [
                        HOption(
                          value: MembershipRole.manager,
                          label: l10n.inviteDialogRoleManager,
                        ),
                        HOption(
                          value: MembershipRole.professional,
                          label: l10n.inviteDialogRoleProfessional,
                        ),
                      ],
                      onChanged: busy
                          ? null
                          : (role) => setState(() {
                              _role = role;
                              // Another role: the record chosen no longer
                              // fits (rule 14).
                              if (role != MembershipRole.professional) {
                                _record = null;
                              }
                            }),
                    ),
                    Text(
                      _role == MembershipRole.manager
                          ? l10n.inviteDialogRoleManagerHint
                          : l10n.inviteDialogRoleProfessionalHint,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                    if (_role == MembershipRole.professional) ...[
                      Text(
                        l10n.inviteDialogRecord,
                        style: HoreliaTextStyles.label,
                      ),
                      HOptionGroup<String>(
                        semanticLabel: l10n.inviteDialogRecord,
                        value: _record ?? '',
                        options: [
                          for (final entry in _records)
                            HOption(
                              value: entry.staffMemberId!,
                              label: entry.displayName,
                            ),
                          HOption(
                            value: _newRecord,
                            label: l10n.inviteDialogNewRecord,
                          ),
                        ],
                        onChanged: busy
                            ? null
                            : (record) => setState(() => _record = record),
                      ),
                      Text(
                        l10n.inviteDialogRecordHint,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      if (_record == _newRecord)
                        HTextField(
                          label: l10n.inviteDialogNewRecordName,
                          controller: _name,
                          enabled: !busy,
                          onChanged: (_) => setState(() {}),
                        ),
                    ],
                    HSegmentedControl<bool>(
                      semanticLabel: l10n.inviteDialogHow,
                      value: _byEmail,
                      segments: [
                        HSegment(value: true, label: l10n.inviteDialogByEmail),
                        HSegment(value: false, label: l10n.inviteDialogByLink),
                      ],
                      onChanged: (value) {
                        if (!busy) setState(() => _byEmail = value);
                      },
                    ),
                    if (_byEmail)
                      HTextField(
                        label: l10n.inviteDialogEmail,
                        controller: _email,
                        enabled: !busy,
                        keyboardType: TextInputType.emailAddress,
                        leadingIcon: HoreliaIcons.email,
                        onChanged: (_) => setState(() {}),
                      ),
                    if (refusal != null)
                      HAlert(
                        tone: HAlertTone.error,
                        message: teamRefusalLine(l10n, refusal),
                        announce: true,
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              HButton.text(
                label: l10n.inviteDialogCancel,
                onPressed: busy ? null : () => Navigator.of(context).pop(),
              ),
              HButton.primary(
                label: busy
                    ? l10n.inviteDialogSending
                    : _byEmail
                    ? l10n.inviteDialogSend
                    : l10n.inviteDialogCreateLink,
                loading: busy,
                onPressed: busy || !_complete
                    ? null
                    : () => unawaited(
                        context.read<TeamAccessViewModel>().invite(
                          role: _role,
                          email: _byEmail ? _email.text : null,
                          staffMemberId: _record == _newRecord ? null : _record,
                          newName: _record == _newRecord ? _name.text : null,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/salon/salon_shell_view_model.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/panel_banners.dart';
import 'package:horelia_negocios/app/widgets/skip_to_content.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_toolbar.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The six parts of the group "Salão" (spec 009, NGW-06), in the order of
/// the menu.
enum SalonPart { services, team, hours, timeOff, rules, identity }

/// The parts of the salon of spec 010, in the group "Seu salão" above the
/// parts of spec 009 (NGW-38).
enum SalonArea { start, summary, registration, teamAccess, notifications }

/// The parts of spec 010 [role] sees in a salon in [status] (FR-016): the
/// first steps for the owner while the salon is not on the air, the
/// registration data for the owner and the management, the team access
/// for the owner, and the notices of this browser for everyone, only with
/// the public VAPID key ([notices]).
List<SalonArea> visibleAreas(
  MembershipRole? role,
  EstablishmentStatus? status, {
  bool notices = false,
}) => [
  if (role == MembershipRole.owner &&
      (status == EstablishmentStatus.draft ||
          status == EstablishmentStatus.pendingReview))
    SalonArea.start,
  // The trial starts at the approval: no summary before it.
  if (role == MembershipRole.owner &&
      status != null &&
      status != EstablishmentStatus.draft &&
      status != EstablishmentStatus.pendingReview)
    SalonArea.summary,
  if (role == MembershipRole.owner || role == MembershipRole.manager)
    SalonArea.registration,
  if (role == MembershipRole.owner) SalonArea.teamAccess,
  if (notices && role != null) SalonArea.notifications,
];

/// The name of [area] in the menu.
String salonAreaLabel(AppLocalizations l10n, SalonArea area) => switch (area) {
  SalonArea.start => l10n.salonAreaStart,
  SalonArea.summary => l10n.salonAreaSummary,
  SalonArea.registration => l10n.salonAreaRegistration,
  SalonArea.teamAccess => l10n.salonAreaTeamAccess,
  SalonArea.notifications => l10n.salonAreaNotifications,
};

/// The icon of [area] in the menu.
IconData salonAreaIcon(SalonArea area) => switch (area) {
  SalonArea.start => HoreliaIcons.list,
  SalonArea.summary => HoreliaIcons.calendar,
  SalonArea.registration => HoreliaIcons.place,
  SalonArea.teamAccess => HoreliaIcons.team,
  SalonArea.notifications => HoreliaIcons.notification,
};

/// Opens [area] of the salon [establishmentId].
void goToSalonArea(
  BuildContext context,
  String establishmentId,
  SalonArea area,
) => context.go(salonAreaPath(establishmentId, area));

/// The address of [area] in [establishmentId] (contracts/app.md; the team
/// access is `/e/:id/access`, because `/e/:id/team` is the team of spec
/// 009).
String salonAreaPath(String establishmentId, SalonArea area) => switch (area) {
  SalonArea.start => '/e/$establishmentId/start',
  SalonArea.summary => '/e/$establishmentId/summary',
  SalonArea.registration => '/e/$establishmentId/registration',
  SalonArea.teamAccess => '/e/$establishmentId/access',
  SalonArea.notifications => '/e/$establishmentId/notifications',
};

/// Width of the list of parts beside the screen, on a wide screen.
const double salonMenuWidth = 240;

/// The name of [part] in the menu.
String salonPartLabel(AppLocalizations l10n, SalonPart part) => switch (part) {
  SalonPart.services => l10n.salonPartServices,
  SalonPart.team => l10n.salonPartTeam,
  SalonPart.hours => l10n.salonPartHours,
  SalonPart.timeOff => l10n.salonPartTimeOff,
  SalonPart.rules => l10n.salonPartRules,
  SalonPart.identity => l10n.salonPartIdentity,
};

/// The icon of [part] in the menu.
IconData salonPartIcon(SalonPart part) => switch (part) {
  SalonPart.services => HoreliaIcons.list,
  SalonPart.team => HoreliaIcons.team,
  SalonPart.hours => HoreliaIcons.time,
  SalonPart.timeOff => HoreliaIcons.calendar,
  SalonPart.rules => HoreliaIcons.filters,
  SalonPart.identity => HoreliaIcons.image,
};

/// Opens [part] of the salon [establishmentId].
void goToSalonPart(
  BuildContext context,
  String establishmentId,
  SalonPart part,
) => switch (part) {
  SalonPart.services => ServicesRoute(establishmentId: establishmentId),
  SalonPart.team => TeamRoute(establishmentId: establishmentId),
  SalonPart.hours => HoursRoute(establishmentId: establishmentId),
  SalonPart.timeOff => TimeOffRoute(establishmentId: establishmentId),
  SalonPart.rules => RulesRoute(establishmentId: establishmentId),
  SalonPart.identity => IdentityRoute(establishmentId: establishmentId),
}.go(context);

/// The frame of every screen of the group "Salão" (NGW-06): the top bar
/// with the salon, the menu (with "Para decidir" and "Salão"), "Só
/// consulta" when she cannot change what the screen shows, the notice of a
/// salon suspended, in review, in draft or closed, and, on a wide screen,
/// the list of the six parts on the left.
///
/// The shell never decides a role or a rule (FR-001, FR-008): [canEdit]
/// comes from the screen's own read (`can_edit`) and the situation of the
/// salon from the list of her salons.
class SalonShell extends StatelessWidget {
  const SalonShell({
    required this.establishmentId,
    required this.child,
    this.part,
    this.section = NegociosSection.salon,
    this.canEdit,
    this.toDecide,
    this.locked = false,
    this.area,
    super.key,
  });

  final String establishmentId;

  /// The part of spec 010 shown, marked in the group "Seu salão".
  final SalonArea? area;

  /// The part shown, underlined in the menu; null on the list of parts and
  /// on "Para decidir".
  final SalonPart? part;

  /// The section of the top menu.
  final NegociosSection section;

  /// What the screen's read says (`can_edit`); null while it comes. False
  /// shows "Só consulta".
  final bool? canEdit;

  /// Appointments waiting for a decision (P1-B); null shows no number.
  final int? toDecide;

  /// An action of the screen is being sent: the menu waits (rule 13).
  final bool locked;

  final Widget child;

  /// The list of the six parts shows beside the screens of "Salão" and
  /// "Para decidir"; the other sections (the screens of spec 008) take the
  /// whole width.
  bool get withPartsMenu =>
      section == NegociosSection.salon || section == NegociosSection.toDecide;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<SalonShellViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _RecheckAccessAfterAction(
      establishmentId: establishmentId,
      locked: locked,
      child: BlocBuilder<SalonShellViewModel, MyEstablishment?>(
        builder: (context, salon) => _SalonFrame(shell: this, salon: salon),
      ),
    ),
  );
}

/// After each action sent from a screen of the salon ([locked] goes back
/// to false), her access is read again: a link taken away while the screen
/// was open refuses the action and takes her out of the salon with the
/// notice (US-096, scenario 4), without waiting for the check of every
/// five minutes. The database decides; the gate only reads it.
class _RecheckAccessAfterAction extends StatefulWidget {
  const _RecheckAccessAfterAction({
    required this.establishmentId,
    required this.locked,
    required this.child,
  });

  final String establishmentId;
  final bool locked;
  final Widget child;

  @override
  State<_RecheckAccessAfterAction> createState() =>
      _RecheckAccessAfterActionState();
}

class _RecheckAccessAfterActionState extends State<_RecheckAccessAfterAction> {
  @override
  void didUpdateWidget(_RecheckAccessAfterAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locked &&
        !widget.locked &&
        getIt.isRegistered<AccessGate>()) {
      unawaited(getIt<AccessGate>().refresh(widget.establishmentId));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _SalonFrame extends StatelessWidget {
  const _SalonFrame({required this.shell, required this.salon});

  final SalonShell shell;
  final MyEstablishment? salon;

  @override
  Widget build(BuildContext context) {
    final wide = HAgendaScale.isWide(context);
    final colors = HoreliaColors.of(context);
    final l10n = AppLocalizations.of(context);
    final salon = this.salon;
    final readOnly = shell.canEdit == false;
    final topBar = NegociosTopBar(
      compact: !wide,
      center: salon == null
          ? null
          : SalonSwitcher(name: salon.name, enabled: !shell.locked),
      nav: NegociosNav(
        establishmentId: shell.establishmentId,
        current: shell.section,
        toDecide: shell.toDecide,
        role: salon?.role,
        enabled: !shell.locked,
      ),
      trailing: readOnly ? const ReadOnlyBadge() : null,
      roleLabel: salon == null ? null : roleLabel(l10n, salon.role),
    );
    final notice = salon == null ? null : SalonSituationNotice(salon.status);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Spec 010 (NGW-38): the banners; the situation of the salon is
        // the notice of spec 009 above.
        PanelBanners(
          establishmentId: shell.establishmentId,
          showSituation: false,
        ),
        ?notice,
        Expanded(
          child: SkipToContent.target(child: OfflineGate(child: shell.child)),
        ),
      ],
    );
    return Scaffold(
      backgroundColor: colors.offWhite,
      body: SafeArea(
        child: SkipToContent(
          child: Column(
            children: [
              topBar,
              if (!wide)
                NegociosTabs(
                  establishmentId: shell.establishmentId,
                  current: shell.section,
                  role: salon?.role,
                  enabled: !shell.locked,
                ),
              Expanded(
                child: wide && shell.withPartsMenu
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SalonMenu(
                            establishmentId: shell.establishmentId,
                            current: shell.part,
                            enabled: !shell.locked,
                            role: salon?.role,
                            status: salon?.status,
                            area: shell.area,
                          ),
                          Expanded(child: body),
                        ],
                      )
                    : body,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Só consulta": she sees, but cannot change (FR-005, FR-008).
class ReadOnlyBadge extends StatelessWidget {
  const ReadOnlyBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.readOnlyBadgeSemantic,
      excludeSemantics: true,
      child: HTag(
        label: l10n.readOnlyBadge,
        tone: HTagTone.neutral,
        icon: HoreliaIcons.locked,
      ),
    );
  }
}

/// The notice of the salon's situation (NGW-06-Situacoes): suspended (she
/// keeps editing), in review or in draft (nothing is public yet) and
/// closed (only to consult). An approved salon shows none.
class SalonSituationNotice extends StatelessWidget {
  const SalonSituationNotice(this.status, {super.key});

  final EstablishmentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alert = switch (status) {
      EstablishmentStatus.approved => null,
      EstablishmentStatus.suspended => HAlert(
        tone: HAlertTone.warning,
        lead: l10n.salonSuspendedLead,
        message: l10n.salonSuspendedBanner,
      ),
      EstablishmentStatus.pendingReview => HAlert(
        icon: HoreliaIcons.time,
        lead: l10n.salonReviewLead,
        message: l10n.salonNotPublicBanner,
      ),
      EstablishmentStatus.draft => HAlert(
        icon: HoreliaIcons.edit,
        lead: l10n.salonDraftLead,
        message: l10n.salonNotPublicBanner,
      ),
      EstablishmentStatus.closed => HAlert(
        icon: HoreliaIcons.locked,
        lead: l10n.salonClosedLead,
        message: l10n.salonClosedBanner,
      ),
    };
    if (alert == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.s16,
        HoreliaSpacing.s12,
        HoreliaSpacing.s16,
        0,
      ),
      child: alert,
    );
  }
}

/// The list of the six parts beside the screen (wide screen), the current
/// one marked.
class SalonMenu extends StatelessWidget {
  const SalonMenu({
    required this.establishmentId,
    this.current,
    this.enabled = true,
    this.role,
    this.status,
    this.area,
    super.key,
  });

  final String establishmentId;
  final SalonPart? current;
  final bool enabled;

  /// Spec 010: her role and the situation of the salon decide the group
  /// "Seu salão"; [area] is the one shown.
  final MembershipRole? role;
  final EstablishmentStatus? status;
  final SalonArea? area;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Container(
      width: salonMenuWidth,
      decoration: BoxDecoration(
        color: colors.offWhite,
        border: Border(right: BorderSide(color: colors.line)),
      ),
      child: Semantics(
        container: true,
        label: l10n.salonMenuLabel,
        explicitChildNodes: true,
        child: ListView(
          padding: const EdgeInsets.all(HoreliaSpacing.s16),
          children: [
            // Spec 010: "Seu salão" above the parts of spec 009.
            if (visibleAreas(
                  role,
                  status,
                  notices:
                      getIt.isRegistered<NegociosConfig>() &&
                      getIt<NegociosConfig>().webPushVapidPublicKey != null,
                )
                case final areas when areas.isNotEmpty) ...[
              _MenuTitle(l10n.salonYoursTitle),
              for (final item in areas)
                _MenuLine(
                  icon: salonAreaIcon(item),
                  label: salonAreaLabel(l10n, item),
                  selected: item == area,
                  onPressed: enabled && item != area
                      ? () => goToSalonArea(context, establishmentId, item)
                      : null,
                ),
              const SizedBox(height: HoreliaSpacing.s12),
            ],
            if (salonSettingsEnabled()) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HoreliaSpacing.s12,
                  HoreliaSpacing.s8,
                  HoreliaSpacing.s12,
                  HoreliaSpacing.s12,
                ),
                child: ExcludeSemantics(
                  child: Text(
                    l10n.salonMenuTitle.toUpperCase(),
                    style: HoreliaTextStyles.overline.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ),
              for (final part in SalonPart.values)
                _MenuItem(
                  part: part,
                  selected: part == current,
                  onPressed: enabled && part != current
                      ? () => goToSalonPart(context, establishmentId, part)
                      : null,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuTitle extends StatelessWidget {
  const _MenuTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      HoreliaSpacing.s12,
      HoreliaSpacing.s8,
      HoreliaSpacing.s12,
      HoreliaSpacing.s12,
    ),
    child: ExcludeSemantics(
      child: Text(
        text.toUpperCase(),
        style: HoreliaTextStyles.overline.copyWith(
          color: HoreliaColors.of(context).muted,
        ),
      ),
    ),
  );
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.part,
    required this.selected,
    required this.onPressed,
  });

  final SalonPart part;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _MenuLine(
    icon: salonPartIcon(part),
    label: salonPartLabel(AppLocalizations.of(context), part),
    selected: selected,
    onPressed: onPressed,
  );
}

class _MenuLine extends StatelessWidget {
  const _MenuLine({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.only(bottom: HoreliaSpacing.s4),
        child: Material(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: HoreliaRadii.fieldRadius,
          child: InkWell(
            borderRadius: HoreliaRadii.fieldRadius,
            onTap: onPressed,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: HoreliaSizes.touchTarget,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s12,
              ),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: selected ? colors.raspberry : Colors.transparent,
                    width: HoreliaSizes.strokeProgress,
                  ),
                ),
              ),
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
                  Expanded(
                    child: Text(
                      label,
                      style: HoreliaTextStyles.body.copyWith(
                        color: selected ? colors.plum : colors.ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Salão" on a phone (NGW-06-Salao-celular), and the frame of a part
/// still to come: the list of the six parts, each with what it holds.
class SalonHubView extends StatelessWidget {
  const SalonHubView({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    String hint(SalonPart part) => switch (part) {
      SalonPart.services => l10n.salonHubServices,
      SalonPart.team => l10n.salonHubTeam,
      SalonPart.hours => l10n.salonHubHours,
      SalonPart.timeOff => l10n.salonHubTimeOff,
      SalonPart.rules => l10n.salonHubRules,
      SalonPart.identity => l10n.salonHubIdentity,
    };
    return SalonShell(
      establishmentId: establishmentId,
      child: ListView(
        padding: const EdgeInsets.all(HoreliaSpacing.s20),
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.salonMenuTitle,
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          Text(
            l10n.salonHubIntro,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          HCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final part in SalonPart.values) ...[
                  if (part != SalonPart.values.first)
                    Divider(height: 1, color: colors.line),
                  _HubRow(
                    icon: salonPartIcon(part),
                    title: salonPartLabel(l10n, part),
                    subtitle: hint(part),
                    onPressed: () =>
                        goToSalonPart(context, establishmentId, part),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HubRow extends StatelessWidget {
  const _HubRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HoreliaSpacing.s16,
            vertical: HoreliaSpacing.s12,
          ),
          child: Row(
            spacing: HoreliaSpacing.s16,
            children: [
              Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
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
                    Text(
                      subtitle,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                HoreliaIcons.forward,
                size: HoreliaSizes.iconSm,
                color: colors.plum,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A part of the group "Salão" whose screen comes in a later step of spec
/// 009: the shell, with the menu working, and a neutral notice.
class SalonPartComingView extends StatelessWidget {
  const SalonPartComingView({
    required this.establishmentId,
    this.part,
    this.section = NegociosSection.salon,
    super.key,
  });

  final String establishmentId;
  final SalonPart? part;
  final NegociosSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SalonShell(
      establishmentId: establishmentId,
      part: part,
      section: section,
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: HStateView(
              icon: part == null ? HoreliaIcons.list : salonPartIcon(part!),
              title: l10n.salonPartComingTitle,
              message: l10n.salonPartComingMessage,
            ),
          ),
        ),
      ),
    );
  }
}

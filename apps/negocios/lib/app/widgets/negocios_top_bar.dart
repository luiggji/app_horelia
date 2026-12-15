import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/to_decide_count.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Whether the "Negócios" tag shows next to the name (question 1 of the
/// owner: it stays, for now). One switch for the whole app.
const bool showBrandTag = true;

/// The name "Horélia" and the "Negócios" tag, as in every NGW board.
class NegociosBrand extends StatelessWidget {
  const NegociosBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.brandSemantic,
      header: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s12,
        children: [
          const HBrandWordmark(height: 26),
          if (showBrandTag) HTag(label: l10n.brandTag),
        ],
      ),
    );
  }
}

/// The bar on top of the salon screens (tela larga): the brand, then
/// [center] (the salon switcher on the agenda), then [nav] (Agenda and
/// Avaliações), then [trailing] (the live sign) and the account with "Sair".
class NegociosTopBar extends StatelessWidget {
  const NegociosTopBar({
    this.center,
    this.nav,
    this.trailing,
    this.roleLabel,
    this.compact = false,
    super.key,
  });

  final Widget? center;

  /// The sections of the salon, on a wide screen; on a phone they go in
  /// the tabs below the bar ([NegociosTabs]).
  final Widget? nav;
  final Widget? trailing;

  /// "Dona", under the name of the account, on the agenda.
  final String? roleLabel;

  /// On a phone the brand gives way to the salon.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final divider = Container(
      width: HoreliaSizes.strokeHairline,
      height: HoreliaSpacing.s32,
      margin: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s16),
      color: colors.line,
    );
    return Container(
      constraints: const BoxConstraints(minHeight: HoreliaSizes.topBar),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? HoreliaSpacing.s16 : HoreliaSpacing.s24,
      ),
      child: Row(
        children: [
          if (!compact) const NegociosBrand(),
          if (compact) ...[
            if (center != null) ...[
              Expanded(child: center!),
              const SizedBox(width: HoreliaSpacing.s12),
            ] else
              const Spacer(),
          ] else
            // The salon and the sections share the room left beside the
            // brand and the account: with large text, or with the sections
            // of specs 008 and 009, the sections scroll sideways instead of
            // pushing the salon off the bar.
            Expanded(
              child: Row(
                children: [
                  if (center != null) ...[
                    divider,
                    Flexible(flex: 2, child: center!),
                  ],
                  if (nav != null) ...[
                    divider,
                    Flexible(
                      flex: 4,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: nav,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (trailing != null) ...[
            trailing!,
            const SizedBox(width: HoreliaSpacing.s16),
          ],
          _AccountButton(roleLabel: roleLabel, compact: compact),
        ],
      ),
    );
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton({required this.roleLabel, required this.compact});

  final String? roleLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final name = context.watch<AccountViewModel>().state;
    final shown = name ?? l10n.accountFallbackName;
    return PopupMenuButton<void>(
      tooltip: l10n.accountMenu(shown),
      position: PopupMenuPosition.under,
      color: colors.surface,
      itemBuilder: (context) => [
        // Spec 010 (NGW-38): "Conta e segurança" and, on the salon
        // computer, "Trocar de pessoa".
        PopupMenuItem<void>(
          onTap: () => AccountSecurityRoute(
            salon: salonIdOf(
              GoRouter.of(context).routeInformationProvider.value.uri,
            ),
          ).go(context),
          child: _MenuLine(
            icon: HoreliaIcons.privacy,
            label: l10n.accountMenuSecurity,
          ),
        ),
        if (getIt.isRegistered<SessionRepository>() &&
            getIt<SessionRepository>().sharedDevice)
          PopupMenuItem<void>(
            onTap: () => unawaited(getIt<SessionRepository>().switchPerson()),
            child: _MenuLine(
              icon: HoreliaIcons.refresh,
              label: l10n.accountMenuSwitchPerson,
            ),
          ),
        PopupMenuItem<void>(
          onTap: () => context.read<AccountViewModel>().signOut(),
          child: Row(
            spacing: HoreliaSpacing.s8,
            children: [
              Icon(HoreliaIcons.signOut, color: colors.raspberry),
              Text(
                l10n.signOut,
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.raspberry,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: HoreliaSizes.touchTarget,
          minWidth: HoreliaSizes.touchTarget,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: HoreliaSpacing.s8,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.babyPink,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(HoreliaSpacing.s4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  initialsOf(shown),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.plum,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (!compact)
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shown,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (roleLabel != null)
                    Text(
                      roleLabel!,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
            if (!compact)
              Icon(
                HoreliaIcons.expand,
                size: HoreliaSizes.iconSm,
                color: colors.plum,
              ),
          ],
        ),
      ),
    );
  }
}

/// The sections of a salon in Horélia Negócios. "Para decidir" and "Salão"
/// come with spec 009, behind [NegociosConfig.salonSettings]; "Clientes"
/// with spec 008, for the three roles.
enum NegociosSection { agenda, reviews, toDecide, salon, clients }

/// Whether the group "Salão" and "Para decidir" are on (spec 009, T045).
bool salonSettingsEnabled() =>
    getIt.isRegistered<NegociosConfig>() &&
    getIt<NegociosConfig>().salonSettings;

/// The sections the menu shows for [role]: "Para decidir" is for the owner
/// and the management (P1-B), never for a professional, and waits for the
/// role to be known; "Clientes" is for everyone (spec 008), right after
/// "Agenda", as in the boards NGW-20 to NGW-27.
List<NegociosSection> visibleSections(MembershipRole? role) => [
  NegociosSection.agenda,
  NegociosSection.clients,
  NegociosSection.reviews,
  if (salonSettingsEnabled() &&
      (role == MembershipRole.owner || role == MembershipRole.manager))
    NegociosSection.toDecide,
  if (salonSettingsEnabled()) NegociosSection.salon,
];

void _goTo(BuildContext context, String establishmentId, NegociosSection to) {
  switch (to) {
    case NegociosSection.agenda:
      AgendaRoute(establishmentId: establishmentId).go(context);
    case NegociosSection.reviews:
      ReviewsRoute(establishmentId: establishmentId).go(context);
    case NegociosSection.clients:
      ClientsRoute(establishmentId: establishmentId).go(context);
    case NegociosSection.toDecide:
      ToDecideRoute(establishmentId: establishmentId).go(context);
    case NegociosSection.salon:
      // A wide screen opens the first part, with the list of parts on its
      // side; a phone opens the list (NGW-06-Salao-celular).
      if (HAgendaScale.isWide(context)) {
        ServicesRoute(establishmentId: establishmentId).go(context);
      } else {
        SalonRoute(establishmentId: establishmentId).go(context);
      }
  }
}

/// "Agenda" and "Avaliações" in the top bar of a wide screen (NGW-05), the
/// current one underlined, with the number of reviews waiting for a reply
/// when it is known; with spec 009 on, also "Para decidir" (with the number
/// of appointments to decide) and "Salão" (NGW-06).
class NegociosNav extends StatelessWidget {
  const NegociosNav({
    required this.establishmentId,
    required this.current,
    this.unanswered,
    this.toDecide,
    this.role,
    this.enabled = true,
    super.key,
  });

  final String establishmentId;
  final NegociosSection current;

  /// Off while an action of the screen is being sent (rule 13).
  final bool enabled;

  /// Reviews on the air without a reply; null or zero shows no number.
  final int? unanswered;

  /// Appointments waiting for a decision; null or zero shows no number.
  final int? toDecide;

  /// Her role in the salon, when known: it decides whether "Para decidir"
  /// shows.
  final MembershipRole? role;

  @override
  Widget build(BuildContext context) {
    final sections = visibleSections(role);
    // The number beside "Para decidir": the screen's own, or read here
    // (P1-B, T078).
    return ToDecideCount(
      establishmentId: establishmentId,
      read: sections.contains(NegociosSection.toDecide),
      known: toDecide,
      builder: (context, toDecide) => _nav(context, sections, toDecide),
    );
  }

  Widget _nav(
    BuildContext context,
    List<NegociosSection> sections,
    int? toDecide,
  ) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.navMenu,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s8,
        children: [
          for (final section in sections)
            switch (section) {
              NegociosSection.agenda => _NavItem(
                label: l10n.navAgenda,
                enabled: enabled,
                selected: current == section,
                onPressed: () => _goTo(context, establishmentId, section),
              ),
              NegociosSection.reviews => _NavItem(
                label: l10n.navReviews,
                enabled: enabled,
                count: unanswered,
                semanticLabel: (unanswered ?? 0) > 0
                    ? l10n.navReviewsUnanswered(unanswered!)
                    : null,
                selected: current == section,
                onPressed: () => _goTo(context, establishmentId, section),
              ),
              NegociosSection.toDecide => _NavItem(
                label: l10n.navToDecide,
                enabled: enabled,
                count: toDecide,
                semanticLabel: (toDecide ?? 0) > 0
                    ? l10n.navToDecideCount(toDecide!)
                    : null,
                selected: current == section,
                onPressed: () => _goTo(context, establishmentId, section),
              ),
              NegociosSection.salon => _NavItem(
                label: l10n.navSalon,
                enabled: enabled,
                selected: current == section,
                onPressed: () => _goTo(context, establishmentId, section),
              ),
              NegociosSection.clients => _NavItem(
                label: l10n.navClients,
                enabled: enabled,
                selected: current == section,
                onPressed: () => _goTo(context, establishmentId, section),
              ),
            },
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.onPressed,
    required this.enabled,
    this.count,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final bool enabled;
  final int? count;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final shown = count != null && count! > 0;
    final tap = selected || !enabled ? null : onPressed;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: tap,
      child: InkWell(
        onTap: tap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: HoreliaSizes.topBar,
            minWidth: HoreliaSizes.touchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? colors.raspberry : Colors.transparent,
                width: HoreliaSizes.strokeProgress,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s8,
            children: [
              Text(
                label,
                style: HoreliaTextStyles.body.copyWith(
                  color: selected ? colors.plum : colors.muted,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (shown)
                Container(
                  constraints: const BoxConstraints(minWidth: HoreliaSizes.tag),
                  padding: const EdgeInsets.symmetric(
                    horizontal: HoreliaSpacing.s6,
                    vertical: HoreliaSpacing.s2,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.babyPink,
                    borderRadius: HoreliaRadii.pillRadius,
                  ),
                  child: Text(
                    '$count',
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Agenda" and "Avaliações" as tabs below the top bar on a phone
/// (`V2-NGW-05-Profissional-celular`); with spec 009 on, also "Para
/// decidir" and "Salão" (`V2-NGW-06-Salao-celular`).
class NegociosTabs extends StatelessWidget {
  const NegociosTabs({
    required this.establishmentId,
    required this.current,
    this.role,
    this.enabled = true,
    super.key,
  });

  final String establishmentId;
  final NegociosSection current;

  /// Her role in the salon, when known ([NegociosNav.role]).
  final MembershipRole? role;

  /// Off while an action of the screen is being sent (rule 13).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final sections = visibleSections(role);
    final index = sections.indexOf(current);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.offWhite,
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s20),
        child: HTabs(
          labels: [
            for (final section in sections)
              switch (section) {
                NegociosSection.agenda => l10n.navAgenda,
                NegociosSection.reviews => l10n.navReviews,
                NegociosSection.toDecide => l10n.navToDecide,
                NegociosSection.salon => l10n.navSalon,
                NegociosSection.clients => l10n.navClients,
              },
          ],
          currentIndex: index < 0 ? 0 : index,
          semanticLabel: l10n.navMenu,
          onSelected: (selected) {
            final to = sections[selected];
            // Inside a part of the salon, "Salão" goes back to its list.
            if (enabled && (to != current || to == NegociosSection.salon)) {
              _goTo(context, establishmentId, to);
            }
          },
        ),
      ),
    );
  }
}

/// A line of the account menu: an icon and its words.
class _MenuLine extends StatelessWidget {
  const _MenuLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Row(
      spacing: HoreliaSpacing.s8,
      children: [
        Icon(icon, color: colors.plum),
        Text(label, style: HoreliaTextStyles.body.copyWith(color: colors.ink)),
      ],
    );
  }
}

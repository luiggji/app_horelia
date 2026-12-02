import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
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
          if (center != null) ...[
            if (!compact)
              Container(
                width: HoreliaSizes.strokeHairline,
                height: HoreliaSpacing.s32,
                margin: const EdgeInsets.symmetric(
                  horizontal: HoreliaSpacing.s16,
                ),
                color: colors.line,
              ),
            if (compact) ...[
              Expanded(child: center!),
              const SizedBox(width: HoreliaSpacing.s12),
            ] else
              Flexible(child: center!),
          ],
          if (nav != null && !compact) ...[
            Container(
              width: HoreliaSizes.strokeHairline,
              height: HoreliaSpacing.s32,
              margin: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s16,
              ),
              color: colors.line,
            ),
            nav!,
          ],
          if (!compact || center == null) const Spacer(),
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

/// The sections of a salon in Horélia Negócios.
enum NegociosSection { agenda, reviews }

void _goTo(BuildContext context, String establishmentId, NegociosSection to) {
  switch (to) {
    case NegociosSection.agenda:
      AgendaRoute(establishmentId: establishmentId).go(context);
    case NegociosSection.reviews:
      ReviewsRoute(establishmentId: establishmentId).go(context);
  }
}

/// "Agenda" and "Avaliações" in the top bar of a wide screen (NGW-05), the
/// current one underlined, with the number of reviews waiting for a reply
/// when it is known.
class NegociosNav extends StatelessWidget {
  const NegociosNav({
    required this.establishmentId,
    required this.current,
    this.unanswered,
    this.enabled = true,
    super.key,
  });

  final String establishmentId;
  final NegociosSection current;

  /// Off while an action of the screen is being sent (rule 13).
  final bool enabled;

  /// Reviews on the air without a reply; null or zero shows no number.
  final int? unanswered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.navMenu,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s8,
        children: [
          _NavItem(
            label: l10n.navAgenda,
            enabled: enabled,
            selected: current == NegociosSection.agenda,
            onPressed: () =>
                _goTo(context, establishmentId, NegociosSection.agenda),
          ),
          _NavItem(
            label: l10n.navReviews,
            enabled: enabled,
            count: unanswered,
            semanticLabel: (unanswered ?? 0) > 0
                ? l10n.navReviewsUnanswered(unanswered!)
                : null,
            selected: current == NegociosSection.reviews,
            onPressed: () =>
                _goTo(context, establishmentId, NegociosSection.reviews),
          ),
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
/// (`V2-NGW-05-Profissional-celular`).
class NegociosTabs extends StatelessWidget {
  const NegociosTabs({
    required this.establishmentId,
    required this.current,
    this.enabled = true,
    super.key,
  });

  final String establishmentId;
  final NegociosSection current;

  /// Off while an action of the screen is being sent (rule 13).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.offWhite,
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s20),
        child: HTabs(
          labels: [l10n.navAgenda, l10n.navReviews],
          currentIndex: current.index,
          semanticLabel: l10n.navMenu,
          onSelected: (index) {
            final to = NegociosSection.values[index];
            if (enabled && to != current) _goTo(context, establishmentId, to);
          },
        ),
      ),
    );
  }
}

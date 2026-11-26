import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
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
/// [center] (the salon switcher on the agenda), then [trailing] (the live
/// sign) and the account with "Sair".
class NegociosTopBar extends StatelessWidget {
  const NegociosTopBar({
    this.center,
    this.trailing,
    this.roleLabel,
    this.compact = false,
    super.key,
  });

  final Widget? center;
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

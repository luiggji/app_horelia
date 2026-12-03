import 'package:flutter/material.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Identidade e fotos" with the switch between NGW-14 and NGW-15.
class IdentityHeader extends StatelessWidget {
  const IdentityHeader({
    required this.establishmentId,
    required this.photos,
    this.enabled = true,
    super.key,
  });

  final String establishmentId;

  /// NGW-15 is shown.
  final bool photos;

  /// Off while an action is being sent (rule 13).
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s16,
      runSpacing: HoreliaSpacing.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.identityTitle,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        HSegmentedControl<bool>(
          semanticLabel: l10n.identityTitle,
          value: photos,
          onChanged: (next) {
            if (!enabled || next == photos) return;
            if (next) {
              PhotosRoute(establishmentId: establishmentId).go(context);
            } else {
              IdentityRoute(establishmentId: establishmentId).go(context);
            }
          },
          segments: [
            HSegment(value: false, label: l10n.identityTabIdentity),
            HSegment(value: true, label: l10n.identityTabPhotos),
          ],
        ),
      ],
    );
  }
}

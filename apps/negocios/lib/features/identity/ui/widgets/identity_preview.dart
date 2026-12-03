import 'package:flutter/material.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/features/identity/ui/identity_texts.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/catalog_image.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The color of the salon from its code (`#RRGGBB`), or null.
Color? salonColor(String? hex) {
  final match = RegExp(r'^#([0-9A-Fa-f]{6})$').firstMatch(hex ?? '');
  if (match == null) return null;
  return Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}

/// The image of the logo for [HSalonLogo], when it has one.
ImageProvider? logoImage(CatalogPhoto? logo) {
  final url = logo?.smallUrl;
  return url == null || logo?.takenDown != null ? null : NetworkImage(url);
}

/// How the client sees the salon (FR-036, DS-02): the top of the profile
/// (the cover whole, the logo in the white circle with the ring in the
/// color, the name and the phrase), the card of a booking with the thin
/// line in the color, and the tab "Sobre". The color is never a band, a
/// button or a large area.
class IdentityPreview extends StatelessWidget {
  const IdentityPreview({
    required this.identity,
    required this.draft,
    super.key,
  });

  final SalonIdentity identity;
  final IdentityDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final accent = salonColor(draft.accentColor) ?? colors.plum;
    final initials = draft.initials.trim().isEmpty
        ? identity.suggestedInitials ?? ''
        : draft.initials.trim().toUpperCase();
    final cover = identity.cover;
    final hasCover = cover != null && cover.takenDown == null;
    final tagline = draft.tagline.trim();
    final logo = HSalonLogo(
      initials: initials,
      accent: accent,
      image: logoImage(identity.logo),
      size: 48,
      onCover: hasCover,
    );
    final nameColor = hasCover ? colors.surface : colors.plum;
    final top = ClipRRect(
      borderRadius: HoreliaRadii.cardRadius,
      child: Stack(
        children: [
          Positioned.fill(
            child: hasCover
                ? CatalogImage(
                    photo: cover,
                    large: true,
                    radius: BorderRadius.zero,
                  )
                : ColoredBox(color: colors.babyPink),
          ),
          if (hasCover)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.ink.withValues(alpha: 0),
                      colors.ink.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HoreliaSpacing.s16,
              HoreliaSpacing.s32 + HoreliaSpacing.s16,
              HoreliaSpacing.s16,
              HoreliaSpacing.s16,
            ),
            child: Row(
              spacing: HoreliaSpacing.s12,
              children: [
                logo,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        identity.name,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: nameColor,
                        ),
                      ),
                      if (tagline.isNotEmpty)
                        Text(
                          tagline,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: hasCover ? colors.surface : colors.ink,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(color: colors.line),
      ),
      child: ClipRRect(
        borderRadius: HoreliaRadii.cardRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 4, child: ColoredBox(color: accent)),
            Padding(
              padding: const EdgeInsets.all(HoreliaSpacing.s16),
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  HSalonLogo(
                    initials: initials,
                    accent: accent,
                    image: logoImage(identity.logo),
                    size: 32,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          identity.name,
                          style: HoreliaTextStyles.titleSm.copyWith(
                            color: colors.plum,
                          ),
                        ),
                        Text(
                          l10n.identityPreviewCardLine,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final description = draft.description.trim();
    final instagram = draft.instagramHandle.trim().replaceFirst('@', '');
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s8,
      children: [
        if (tagline.isNotEmpty)
          HSalonPhrase(
            phrase: tagline,
            accent: accent,
            text: description.isEmpty ? null : description,
          )
        else if (description.isNotEmpty)
          Text(
            description,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
        if (draft.amenities.isNotEmpty)
          Text(
            [
              for (final amenity in Amenity.values)
                if (draft.amenities.contains(amenity))
                  l10n.amenityLabel(amenity),
            ].join(' · '),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
        if (draft.paymentMethods.isNotEmpty)
          Text(
            [
              for (final method in PaymentMethod.values)
                if (draft.paymentMethods.contains(method))
                  l10n.paymentLabel(method),
            ].join(' · '),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
        if (instagram.isNotEmpty)
          Text(
            '@$instagram',
            style: HoreliaTextStyles.label.copyWith(color: colors.raspberry),
          ),
      ],
    );
    Text caption(String text) => Text(
      text,
      style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
    );
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s12,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.identityPreview,
              style: HoreliaTextStyles.titleSm.copyWith(color: colors.plum),
            ),
          ),
          caption(l10n.identityPreviewTop),
          top,
          caption(l10n.identityPreviewCard),
          card,
          caption(l10n.identityPreviewAbout),
          about,
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The card of a place with its texts written for the client: the types of
/// service and the distance, the rating, the next free time relative to
/// [nowUtc] and the heart. Used in Início and Descobrir; [compact] is the
/// card over the map (CLI-16).
class PlaceSummaryCard extends StatelessWidget {
  const PlaceSummaryCard({
    required this.place,
    required this.nowUtc,
    required this.onOpen,
    required this.onToggleFavorite,
    this.compact = false,
    super.key,
  });

  final PlaceSummary place;
  final DateTime nowUtc;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final niches = place.nicheNames.join(' · ');
    final distance = formatDistanceOrNull(l10n, place.distanceMeters);
    final rating = place.rating;
    final slot = place.nextFreeSlot;
    final favorite = HFavoriteButton(
      isFavorite: place.isFavorite,
      onPhoto: !compact,
      label: place.isFavorite
          ? l10n.favoriteRemove(place.name)
          : l10n.favoriteAdd(place.name),
      onPressed: onToggleFavorite,
    );
    final ratingText = rating == null ? null : formatRating(rating);
    final ratingLabel = ratingText == null
        ? null
        : l10n.placeRatingLabel(ratingText, place.reviewCount);
    final image = imageFromRef(place.coverRef);
    if (compact) {
      return HPlaceCard.compact(
        image: image,
        name: place.name,
        // Without a rating the distance goes with the types of service.
        details: ratingText == null ? joinDetails([niches, distance]) : niches,
        rating: ratingText,
        reviewCount: joinDetails(['(${place.reviewCount})', distance]),
        ratingLabel: ratingLabel == null
            ? null
            : [ratingLabel, ?distance].join(', '),
        nextSlot: slot == null
            ? null
            : capitalize(formatSlot(l10n, slot, nowUtc)),
        favorite: favorite,
        onPressed: onOpen,
      );
    }
    return HPlaceCard(
      image: image,
      name: place.name,
      details: joinDetails([niches, distance]),
      rating: ratingText,
      reviewCount: '(${place.reviewCount})',
      ratingLabel: ratingLabel,
      nextSlotPrefix: l10n.placeNextSlot,
      nextSlot: slot == null ? null : formatSlot(l10n, slot, nowUtc),
      favorite: favorite,
      onPressed: onOpen,
    );
  }
}

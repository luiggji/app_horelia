import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A saved place in the list of Favoritos (CLI-50): the photo on the left,
/// what it does, the rating with the distance, the next free time relative
/// to [nowUtc] (green when it is today) and the filled heart that takes it
/// out of the list.
class FavoritePlaceCard extends StatelessWidget {
  const FavoritePlaceCard({
    required this.place,
    required this.nowUtc,
    required this.onOpen,
    required this.onRemove,
    super.key,
  });

  final PlaceSummary place;
  final DateTime nowUtc;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final distance = formatDistanceOrNull(l10n, place.distanceMeters);
    final niches = place.nicheNames.join(' · ');
    final rating = place.rating;
    final ratingText = rating == null ? null : formatRating(rating);
    final slot = place.nextFreeSlot;
    return HPlaceCard.row(
      image: imageFromRef(place.coverRef),
      name: place.name,
      // Without a rating the distance goes with the types of service.
      details: ratingText == null ? joinDetails([niches, distance]) : niches,
      rating: ratingText,
      reviewCount: joinDetails(['(${place.reviewCount})', distance]),
      ratingLabel: ratingText == null
          ? null
          : [
              l10n.placeRatingLabel(ratingText, place.reviewCount),
              ?distance,
            ].join(', '),
      nextSlot: slot == null
          ? null
          : capitalize(formatSlot(l10n, slot, nowUtc)),
      nextSlotToday: slot != null && isToday(slot, nowUtc),
      favorite: HFavoriteButton(
        isFavorite: true,
        onPhoto: false,
        label: l10n.favoriteRemove(place.name),
        onPressed: onRemove,
      ),
      onPressed: onOpen,
    );
  }
}

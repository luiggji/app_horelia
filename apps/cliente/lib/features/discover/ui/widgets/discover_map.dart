import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_summary_card.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The results of Descobrir on the map (CLI-16): a pin for each place, the
/// client's position and, below, the card of the chosen place.
///
/// The map itself is still the illustrated one of the V2 screens: the pins
/// are laid out from the coordinates of the places, so they move to the real
/// map (Google Maps, spec of Descobrir) without changing this contract.
class DiscoverMap extends StatelessWidget {
  const DiscoverMap({
    required this.results,
    required this.selectedPlaceId,
    required this.nowUtc,
    required this.onSelect,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onSearchArea,
    super.key,
  });

  final SearchResults results;
  final String? selectedPlaceId;
  final DateTime nowUtc;
  final ValueChanged<String> onSelect;
  final ValueChanged<PlaceSummary> onOpen;
  final ValueChanged<PlaceSummary> onToggleFavorite;
  final VoidCallback onSearchArea;

  // The pins stay clear of the pill on top, of the card below and of the
  // sides.
  static const EdgeInsets _pinArea = EdgeInsets.fromLTRB(72, 104, 72, 208);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A place without a point stays in the list, out of the map.
    final places = results.mapPlaces;
    final selected = places.isEmpty
        ? null
        : places.firstWhere(
            (place) => place.id == selectedPlaceId,
            orElse: () => places.first,
          );
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(HoreliaSpacing.s24),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final project = _projection(constraints.biggest);
          Widget at(Offset point, Widget child) => Positioned(
            left: point.dx,
            top: point.dy,
            child: FractionalTranslation(
              translation: const Offset(-0.5, -0.5),
              child: child,
            ),
          );
          return Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  image: true,
                  label: l10n.mapLabel(results.cityName, places.length),
                  child: const HMapBlocks(),
                ),
              ),
              at(
                project(results.latitude, results.longitude),
                HMapUserDot(semanticLabel: l10n.mapYouAreHere),
              ),
              for (final place in places)
                if (place.id != selected?.id)
                  at(
                    project(place.latitude!, place.longitude!),
                    HMapPin(
                      label: place.name,
                      onPressed: () => onSelect(place.id),
                    ),
                  ),
              if (selected != null)
                at(
                  project(selected.latitude!, selected.longitude!),
                  HMapPin(
                    label: l10n.mapSelected(selected.name),
                    selected: true,
                    onPressed: () => onOpen(selected),
                  ),
                ),
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: HoreliaSpacing.s10),
                  child: HFloatingPill(
                    icon: HoreliaIcons.refresh,
                    label: l10n.mapSearchArea,
                    onPressed: onSearchArea,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(HoreliaSpacing.s12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: HoreliaSpacing.s8,
                    children: [
                      if (selected != null) ...[
                        HRoundButton(
                          icon: HoreliaIcons.locate,
                          label: l10n.mapLocate,
                          variant: HRoundButtonVariant.floating,
                          onPressed: () => onSelect(places.first.id),
                        ),
                        PlaceSummaryCard(
                          place: selected,
                          nowUtc: nowUtc,
                          compact: true,
                          onOpen: () => onOpen(selected),
                          onToggleFavorite: () => onToggleFavorite(selected),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Fits the places and the client's position in the area of [size] left
  /// for the pins. North is up.
  Offset Function(double latitude, double longitude) _projection(Size size) {
    final latitudes = [
      results.latitude,
      for (final place in results.mapPlaces) place.latitude!,
    ];
    final longitudes = [
      results.longitude,
      for (final place in results.mapPlaces) place.longitude!,
    ];
    final north = latitudes.reduce(math.max);
    final south = latitudes.reduce(math.min);
    final west = longitudes.reduce(math.min);
    final east = longitudes.reduce(math.max);
    final area = _pinArea.deflateRect(Offset.zero & size);
    double share(double value, double from, double to) =>
        to == from ? 0.5 : (value - from) / (to - from);
    return (latitude, longitude) => Offset(
      area.left + area.width * share(longitude, west, east),
      area.top + area.height * share(latitude, north, south),
    );
  }
}

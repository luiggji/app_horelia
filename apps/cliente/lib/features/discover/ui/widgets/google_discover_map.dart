import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_summary_card.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The results of Descobrir on the real map (US-030, ADR-0028): Google Maps
/// in the Horélia style, a pin for each place, the client's position when it
/// is known and, below, the card of the chosen place. The same contract as
/// the illustrated map of the demonstration (`DiscoverMap`), plus the part
/// of the map for "Buscar nesta área".
///
/// The pins are where the search says: a place that goes to the client's
/// home comes already at the rounded point (FR-047). The map is only shown
/// with the key of the platform (Q11); the list is the alternative for
/// screen readers.
class GoogleDiscoverMap extends StatefulWidget {
  const GoogleDiscoverMap({
    required this.results,
    required this.selectedPlaceId,
    required this.nowUtc,
    required this.onSelect,
    required this.onOpen,
    required this.onToggleFavorite,
    required this.onSearchArea,
    this.searching = false,
    this.followResults = true,
    super.key,
  });

  final SearchResults results;
  final String? selectedPlaceId;
  final DateTime nowUtc;
  final ValueChanged<String> onSelect;
  final ValueChanged<PlaceSummary> onOpen;
  final ValueChanged<PlaceSummary> onToggleFavorite;

  /// "Buscar nesta área": the part of the map on screen.
  final ValueChanged<SearchArea> onSearchArea;

  /// A search is on its way: "Buscar nesta área" waits for it (rule 13).
  final bool searching;

  /// Whether new results move the map to show them all. Off after "Buscar
  /// nesta área", so the map stays where the client left it.
  final bool followResults;

  @override
  State<GoogleDiscoverMap> createState() => _GoogleDiscoverMapState();
}

class _GoogleDiscoverMapState extends State<GoogleDiscoverMap> {
  GoogleMapController? _controller;
  Map<HMapMarkerKind, BitmapDescriptor>? _icons;
  double? _iconRatio;

  // Clear of the pill on top and of the card below, so the pins fitted on
  // the map are not under them, and the Google logo stays visible.
  static const EdgeInsets _mapPadding = EdgeInsets.only(top: 64, bottom: 196);
  static const double _fitMargin = 48;
  static const double _initialZoom = 13;
  static const double _singleZoom = 15;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ratio = MediaQuery.devicePixelRatioOf(context);
    if (ratio != _iconRatio) {
      _iconRatio = ratio;
      unawaited(_loadIcons(ratio, HoreliaColors.of(context)));
    }
  }

  @override
  void didUpdateWidget(GoogleDiscoverMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.followResults && !_samePoints(oldWidget.results)) {
      unawaited(_fit());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadIcons(double ratio, HoreliaColors colors) async {
    final icons = <HMapMarkerKind, BitmapDescriptor>{
      for (final kind in HMapMarkerKind.values)
        kind: BitmapDescriptor.bytes(
          await HMapMarkerImage.png(
            kind,
            colors: colors,
            devicePixelRatio: ratio,
          ),
          imagePixelRatio: ratio,
        ),
    };
    if (!mounted || ratio != _iconRatio) return;
    setState(() => _icons = icons);
  }

  bool _samePoints(SearchResults old) {
    final places = widget.results.mapPlaces;
    final before = old.mapPlaces;
    if (before.length != places.length) return false;
    for (var i = 0; i < places.length; i++) {
      if (before[i].id != places[i].id ||
          before[i].latitude != places[i].latitude ||
          before[i].longitude != places[i].longitude) {
        return false;
      }
    }
    return true;
  }

  /// The places and, when known, the client.
  List<LatLng> get _points => [
    // A place without a point stays in the list, out of the map.
    for (final place in widget.results.mapPlaces)
      LatLng(place.latitude!, place.longitude!),
    if (widget.results.locationKnown)
      LatLng(widget.results.latitude, widget.results.longitude),
  ];

  LatLng get _initialTarget {
    final points = _points;
    if (points.isEmpty) {
      return LatLng(widget.results.latitude, widget.results.longitude);
    }
    final bounds = _bounds(points);
    return LatLng(
      (bounds.southwest.latitude + bounds.northeast.latitude) / 2,
      (bounds.southwest.longitude + bounds.northeast.longitude) / 2,
    );
  }

  static LatLngBounds _bounds(List<LatLng> points) => LatLngBounds(
    southwest: LatLng(
      points.map((point) => point.latitude).reduce(math.min),
      points.map((point) => point.longitude).reduce(math.min),
    ),
    northeast: LatLng(
      points.map((point) => point.latitude).reduce(math.max),
      points.map((point) => point.longitude).reduce(math.max),
    ),
  );

  /// Moves the map to show every place and the client.
  Future<void> _fit() async {
    final controller = _controller;
    final points = _points;
    if (controller == null || points.isEmpty) return;
    final bounds = _bounds(points);
    final update = bounds.southwest == bounds.northeast
        ? CameraUpdate.newLatLngZoom(points.first, _singleZoom)
        : CameraUpdate.newLatLngBounds(bounds, _fitMargin);
    try {
      await controller.moveCamera(update);
    } on PlatformException {
      // The map has no size yet: it stays on the first position, which is
      // already around the places.
    }
  }

  Future<void> _searchHere() async {
    final controller = _controller;
    if (controller == null) return;
    final region = await controller.getVisibleRegion();
    if (!mounted) return;
    widget.onSearchArea(
      SearchArea.covering(
        south: region.southwest.latitude,
        west: region.southwest.longitude,
        north: region.northeast.latitude,
        east: region.northeast.longitude,
      ),
    );
  }

  Future<void> _locate() async {
    await _controller?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(widget.results.latitude, widget.results.longitude),
        _singleZoom,
      ),
    );
  }

  Set<Marker> _markers(PlaceSummary? selected) {
    final icons = _icons;
    // No marker until the Horélia pins are drawn: never the default pin.
    if (icons == null) return const {};
    final results = widget.results;
    return {
      if (results.locationKnown)
        Marker(
          markerId: const MarkerId('client'),
          position: LatLng(results.latitude, results.longitude),
          icon: icons[HMapMarkerKind.user]!,
          anchor: HMapMarkerImage.anchor,
          consumeTapEvents: true,
        ),
      for (final place in results.mapPlaces)
        Marker(
          markerId: MarkerId(place.id),
          position: LatLng(place.latitude!, place.longitude!),
          icon: place.id == selected?.id
              ? icons[HMapMarkerKind.selectedPlace]!
              : icons[HMapMarkerKind.place]!,
          anchor: HMapMarkerImage.anchor,
          zIndexInt: place.id == selected?.id ? 2 : 1,
          consumeTapEvents: true,
          onTap: place.id == selected?.id
              ? () => widget.onOpen(place)
              : () => widget.onSelect(place.id),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = widget.results;
    final places = results.mapPlaces;
    final selected = places.isEmpty
        ? null
        : places.firstWhere(
            (place) => place.id == widget.selectedPlaceId,
            orElse: () => places.first,
          );
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(HoreliaSpacing.s24),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: l10n.mapLabel(results.cityName, places.length),
              container: true,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _initialTarget,
                  zoom: _initialZoom,
                ),
                style: HoreliaMapStyle.json(HoreliaColors.of(context)),
                markers: _markers(selected),
                padding: _mapPadding,
                // The client's dot is a Horélia marker, from the position
                // the search already has: the map asks for no permission.
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                buildingsEnabled: false,
                // The map takes the drag, inside the tab.
                gestureRecognizers: const {
                  Factory<OneSequenceGestureRecognizer>(
                    EagerGestureRecognizer.new,
                  ),
                },
                onMapCreated: (controller) {
                  _controller = controller;
                  unawaited(_fit());
                },
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: HoreliaSpacing.s10),
              child: HFloatingPill(
                icon: HoreliaIcons.refresh,
                label: l10n.mapSearchArea,
                onPressed: widget.searching
                    ? null
                    : () => unawaited(_searchHere()),
              ),
            ),
          ),
          if (selected != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(HoreliaSpacing.s12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: HoreliaSpacing.s8,
                  children: [
                    if (results.locationKnown)
                      HRoundButton(
                        icon: HoreliaIcons.locate,
                        label: l10n.mapLocate,
                        variant: HRoundButtonVariant.floating,
                        onPressed: () => unawaited(_locate()),
                      ),
                    PlaceSummaryCard(
                      place: selected,
                      nowUtc: widget.nowUtc,
                      compact: true,
                      onOpen: () => widget.onOpen(selected),
                      onToggleFavorite: () => widget.onToggleFavorite(selected),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

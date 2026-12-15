import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/ui/widgets/google_discover_map.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../../../helpers/fake_google_maps.dart';
import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late FakeGoogleMaps maps;
  late List<String> selected;
  late List<PlaceSummary> opened;
  late List<PlaceSummary> hearts;
  late List<SearchArea> areas;

  // The search did not know where the client is.
  final unlocated = twoPlaces.copyWith(locationKnown: false);

  setUp(() {
    maps = FakeGoogleMaps.install(addTearDown);
    selected = [];
    opened = [];
    hearts = [];
    areas = [];
  });

  Widget map({
    SearchResults? results,
    String? selectedPlaceId = 'studio',
    bool searching = false,
    bool followResults = true,
  }) => GoogleDiscoverMap(
    results: results ?? unlocated,
    selectedPlaceId: selectedPlaceId,
    nowUtc: fixedClock.nowUtc(),
    searching: searching,
    followResults: followResults,
    onSelect: selected.add,
    onOpen: opened.add,
    onToggleFavorite: hearts.add,
    onSearchArea: areas.add,
  );

  /// Pumps the map and lets the pins be drawn, which needs real time.
  Future<void> pumpMap(WidgetTester tester, Widget widget) async {
    await tester.pumpApp(Scaffold(body: widget));
    // Each step of the drawing finishes in real time, then on a frame.
    for (var step = 0; step < 12; step++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  testWidgets('a Horélia pin for each place and one for the client', (
    tester,
  ) async {
    await pumpMap(
      tester,
      map(results: twoPlaces.copyWith(locationKnown: true)),
    );

    expect(maps.markers.keys.map((id) => id.value), {
      'client',
      'studio',
      'dalia',
    });
    for (final marker in maps.markers.values) {
      expect(marker.icon, isA<BytesMapBitmap>());
      expect(marker.anchor, HMapMarkerImage.anchor);
      expect(marker.consumeTapEvents, isTrue);
    }
    expect(maps.markers[const MarkerId('studio')]!.zIndexInt, 2);
    expect(maps.markers[const MarkerId('dalia')]!.zIndexInt, 1);
    expect(
      maps.markers[const MarkerId('dalia')]!.position,
      LatLng(dalia.latitude!, dalia.longitude!),
    );
  });

  testWidgets('a place without a point stays out of the map', (tester) async {
    final results = twoPlaces.copyWith(
      locationKnown: true,
      places: [
        twoPlaces.places.first,
        dalia.copyWith(latitude: null, longitude: null),
      ],
    );
    await pumpMap(tester, map(results: results));

    expect(maps.markers.keys.map((id) => id.value), {'client', 'studio'});
    expect(tester.takeException(), isNull);
  });

  testWidgets('no place with a point: the map opens without a card', (
    tester,
  ) async {
    final results = twoPlaces.copyWith(
      locationKnown: true,
      places: [
        for (final place in twoPlaces.places)
          place.copyWith(latitude: null, longitude: null),
      ],
    );
    await pumpMap(tester, map(results: results));

    expect(maps.markers.keys.map((id) => id.value), {'client'});
    expect(tester.takeException(), isNull);
  });

  testWidgets('without the location, no "você está aqui" nor "centralizar"', (
    tester,
  ) async {
    await pumpMap(tester, map());

    expect(maps.markers.keys.map((id) => id.value), {'studio', 'dalia'});
    expect(find.bySemanticsLabel(l10n.mapLocate), findsNothing);
  });

  testWidgets('opens on the places, in the Horélia style, with no '
      'permission asked', (tester) async {
    await pumpMap(tester, map());

    final camera = maps.initialCamera!;
    expect(camera.target.latitude, closeTo(-23.29175, 0.0001));
    expect(camera.target.longitude, closeTo(-50.07425, 0.0001));
    expect(maps.configuration.style, HoreliaMapStyle.json());
    expect(maps.configuration.myLocationEnabled, isFalse);
    expect(maps.configuration.myLocationButtonEnabled, isFalse);
    expect(maps.configuration.zoomControlsEnabled, isFalse);
    expect(maps.configuration.mapToolbarEnabled, isFalse);
    // Fitted to every place once the map exists.
    expect(maps.moves, hasLength(1));
    expect(
      find.bySemanticsLabel(l10n.mapLabel(twoPlaces.cityName, 2)),
      findsOneWidget,
    );
  });

  testWidgets('a single place is shown up close', (tester) async {
    await pumpMap(
      tester,
      map(results: unlocated.copyWith(places: [studio], total: 1)),
    );

    expect(maps.moves.single.toJson(), [
      'newLatLngZoom',
      [studio.latitude, studio.longitude],
      15.0,
    ]);
  });

  testWidgets('a map without size yet keeps the first position', (
    tester,
  ) async {
    maps.failMoves = true;
    await pumpMap(tester, map());

    expect(tester.takeException(), isNull);
    expect(maps.moves, isEmpty);
  });

  testWidgets('a pin chooses the place; the chosen one opens it', (
    tester,
  ) async {
    await pumpMap(tester, map());

    maps.tapMarker('dalia');
    await tester.pump();
    expect(selected, ['dalia']);

    maps.tapMarker('studio');
    await tester.pump();
    expect(opened, [studio]);
  });

  testWidgets('the card of the chosen place opens it and saves it', (
    tester,
  ) async {
    await pumpMap(tester, map(selectedPlaceId: 'dalia'));

    expect(find.text(dalia.name), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.favoriteRemove(dalia.name)));
    expect(hearts, [dalia]);
  });

  testWidgets('"Buscar nesta área" sends the part of the map on screen', (
    tester,
  ) async {
    await pumpMap(tester, map());

    await tester.tap(find.text(l10n.mapSearchArea));
    await tester.pump();

    expect(areas, [
      SearchArea.covering(
        south: -23.20,
        west: -50.10,
        north: -23.16,
        east: -50.06,
      ),
    ]);
  });

  testWidgets('while searching, "Buscar nesta área" waits (rule 13)', (
    tester,
  ) async {
    await pumpMap(tester, map(searching: true));

    final pill = tester.widget<HFloatingPill>(find.byType(HFloatingPill));
    expect(pill.onPressed, isNull);
    await tester.tap(find.text(l10n.mapSearchArea), warnIfMissed: false);
    await tester.pump();
    expect(areas, isEmpty);
  });

  testWidgets('"Centralizar em mim" goes to the client', (tester) async {
    await pumpMap(
      tester,
      map(results: twoPlaces.copyWith(locationKnown: true)),
    );

    await tester.tap(find.bySemanticsLabel(l10n.mapLocate));
    await tester.pump();

    expect(maps.animations.single.toJson(), [
      'newLatLngZoom',
      [twoPlaces.latitude, twoPlaces.longitude],
      15.0,
    ]);
  });

  testWidgets('new places move the map, unless they came from the area', (
    tester,
  ) async {
    await pumpMap(tester, map());
    expect(maps.moves, hasLength(1));

    final other = unlocated.copyWith(places: [dalia], total: 1);
    await pumpMap(tester, map(results: other, followResults: false));
    expect(maps.moves, hasLength(1));

    await pumpMap(tester, map(results: unlocated));
    expect(maps.moves, hasLength(2));

    // The same places again: the map stays.
    await pumpMap(tester, map(results: unlocated));
    expect(maps.moves, hasLength(2));
  });

  testWidgets('without places, no card and no marker', (tester) async {
    await pumpMap(
      tester,
      map(
        results: noPlaces.copyWith(locationKnown: false),
        selectedPlaceId: null,
      ),
    );

    expect(maps.markers, isEmpty);
    expect(find.text(studio.name), findsNothing);
    expect(maps.moves, isEmpty);
  });
}

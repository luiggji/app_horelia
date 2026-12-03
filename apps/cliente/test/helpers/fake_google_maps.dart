import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

/// The Google Maps of the tests: no native map, only what the widget asked
/// for (markers, camera moves, the style) and a way to tap a marker.
///
/// Install it with [FakeGoogleMaps.install], which puts the real platform
/// back at the end of the test.
class FakeGoogleMaps extends GoogleMapsFlutterPlatform {
  /// Replaces the platform for this test.
  // A static method: it also puts the platform back at the end.
  // ignore: prefer_constructors_over_static_methods
  static FakeGoogleMaps install(void Function(void Function()) addTearDown) {
    final previous = GoogleMapsFlutterPlatform.instance;
    final fake = FakeGoogleMaps();
    GoogleMapsFlutterPlatform.instance = fake;
    addTearDown(() {
      GoogleMapsFlutterPlatform.instance = previous;
      unawaited(fake._events.close());
    });
    return fake;
  }

  final StreamController<MapEvent<Object?>> _events =
      StreamController<MapEvent<Object?>>.broadcast();

  /// The id of the last map built.
  int? mapId;

  /// The markers on the map now, by id.
  final Map<MarkerId, Marker> markers = {};

  /// The configuration the widget gave, with its later updates.
  MapConfiguration configuration = const MapConfiguration();

  /// The camera position the map opened at.
  CameraPosition? initialCamera;

  /// The camera moves, without and with animation, in order.
  final List<CameraUpdate> moves = [];
  final List<CameraUpdate> animations = [];

  /// What the map shows, for "Buscar nesta área".
  LatLngBounds visibleRegion = LatLngBounds(
    southwest: const LatLng(-23.20, -50.10),
    northeast: const LatLng(-23.16, -50.06),
  );

  /// Makes `moveCamera` fail as a map without size does.
  bool failMoves = false;

  /// Taps the marker [id], as the native map would.
  void tapMarker(String id) =>
      _events.add(MarkerTapEvent(mapId!, MarkerId(id)));

  Stream<T> _of<T extends MapEvent<Object?>>(int mapId) => _events.stream
      .where((event) => event is T && event.mapId == mapId)
      .cast<T>();

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapObjects mapObjects = const MapObjects(),
    MapConfiguration mapConfiguration = const MapConfiguration(),
  }) {
    if (mapId != creationId) {
      mapId = creationId;
      initialCamera = widgetConfiguration.initialCameraPosition;
      configuration = mapConfiguration;
      markers
        ..clear()
        ..addEntries(
          mapObjects.markers.map((marker) => MapEntry(marker.markerId, marker)),
        );
      onPlatformViewCreated(creationId);
    }
    return const SizedBox.expand();
  }

  @override
  Future<void> init(int mapId) async {}

  @override
  void dispose({required int mapId}) {}

  @override
  Future<void> updateMapConfiguration(
    MapConfiguration configuration, {
    required int mapId,
  }) async {
    this.configuration = this.configuration.applyDiff(configuration);
  }

  @override
  Future<void> updateMarkers(
    MarkerUpdates markerUpdates, {
    required int mapId,
  }) async {
    markerUpdates.markerIdsToRemove.forEach(markers.remove);
    for (final marker in [
      ...markerUpdates.markersToAdd,
      ...markerUpdates.markersToChange,
    ]) {
      markers[marker.markerId] = marker;
    }
  }

  @override
  Future<void> updatePolygons(
    PolygonUpdates polygonUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updatePolylines(
    PolylineUpdates polylineUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateCircles(
    CircleUpdates circleUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateHeatmaps(
    HeatmapUpdates heatmapUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateTileOverlays({
    required Set<TileOverlay> newTileOverlays,
    required int mapId,
  }) async {}

  @override
  Future<void> updateClusterManagers(
    ClusterManagerUpdates clusterManagerUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateGroundOverlays(
    GroundOverlayUpdates groundOverlayUpdates, {
    required int mapId,
  }) async {}

  @override
  Future<void> moveCamera(CameraUpdate cameraUpdate, {required int mapId}) {
    if (failMoves) {
      return Future.error(PlatformException(code: 'no_size'));
    }
    moves.add(cameraUpdate);
    return Future.value();
  }

  @override
  Future<void> animateCamera(
    CameraUpdate cameraUpdate, {
    required int mapId,
  }) async => animations.add(cameraUpdate);

  @override
  Future<void> animateCameraWithConfiguration(
    CameraUpdate cameraUpdate,
    CameraUpdateAnimationConfiguration configuration, {
    required int mapId,
  }) async => animations.add(cameraUpdate);

  @override
  Future<LatLngBounds> getVisibleRegion({required int mapId}) async =>
      visibleRegion;

  @override
  Future<double> getZoomLevel({required int mapId}) async => 13;

  @override
  Future<Uint8List?> takeSnapshot({required int mapId}) async => null;

  @override
  Stream<CameraMoveStartedEvent> onCameraMoveStarted({required int mapId}) =>
      _of(mapId);

  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) => _of(mapId);

  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) => _of(mapId);

  @override
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) => _of(mapId);

  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) =>
      _of(mapId);

  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) =>
      _of(mapId);

  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) => _of(mapId);

  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) =>
      _of(mapId);

  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) => _of(mapId);

  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) => _of(mapId);

  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) => _of(mapId);

  @override
  Stream<PointOfInterestTapEvent> onPointOfInterestTap({required int mapId}) =>
      _of(mapId);

  @override
  Stream<MapTapEvent> onTap({required int mapId}) => _of(mapId);

  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) => _of(mapId);

  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) => _of(mapId);

  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) =>
      _of(mapId);
}

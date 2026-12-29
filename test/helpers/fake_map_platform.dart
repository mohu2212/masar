import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:masar/core/geo/geo_point.dart';

/// A map without a map: it remembers what it was told to show, and moves its
/// camera the way the real one reports it.
class FakeMapPlatform extends GoogleMapsFlutterPlatform {
  final _events = StreamController<MapEvent<Object?>>.broadcast();

  final markers = <String, Marker>{};
  final lines = <String, Polyline>{};

  /// Every camera command, newest last.
  final glides = <CameraUpdate>[];
  final jumps = <CameraUpdate>[];

  /// Markers that were changed while they were on the map.
  final movedMarkers = <String>{};

  /// The part of the map covered by the card, and all its earlier values.
  final paddings = <EdgeInsets>[];
  CameraPosition camera = const CameraPosition(target: LatLng(0, 0));
  int markerUpdates = 0;

  int _mapId = 0;
  bool _isCreated = false;

  GeoPoint get target => GeoPoint(
    latitude: camera.target.latitude,
    longitude: camera.target.longitude,
  );

  /// The rider drags the map until [point] is under the pin.
  void drag(GeoPoint point) {
    lift(point);
    rest();
  }

  /// The map is moving and [point] passes under the pin.
  void lift(GeoPoint point) => _moveTo(
    CameraPosition(
      target: LatLng(point.latitude, point.longitude),
      zoom: camera.zoom,
    ),
  );

  void rest() => _events.add(CameraIdleEvent(_mapId));

  void _moveTo(CameraPosition position) {
    camera = position;
    _events.add(CameraMoveEvent(_mapId, position));
  }

  void _follow(CameraUpdate update) {
    switch (update) {
      case CameraUpdateNewCameraPosition(:final cameraPosition):
        _moveTo(cameraPosition);
      case CameraUpdateNewLatLng(:final latLng):
        _moveTo(CameraPosition(target: latLng, zoom: camera.zoom));
      case CameraUpdateNewLatLngZoom(:final latLng, :final zoom):
        _moveTo(CameraPosition(target: latLng, zoom: zoom));
      case CameraUpdateNewLatLngBounds(:final bounds):
        _moveTo(
          CameraPosition(
            target: LatLng(
              (bounds.southwest.latitude + bounds.northeast.latitude) / 2,
              (bounds.southwest.longitude + bounds.northeast.longitude) / 2,
            ),
            zoom: 12,
          ),
        );
      case _:
        throw UnsupportedError('$update');
    }
    rest();
  }

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    if (!_isCreated) {
      _isCreated = true;
      _mapId = creationId;
      camera = widgetConfiguration.initialCameraPosition;
      paddings.add(mapConfiguration.padding ?? EdgeInsets.zero);
      for (final marker in mapObjects.markers) {
        markers[marker.markerId.value] = marker;
      }
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => onPlatformViewCreated(creationId),
      );
    }
    // Takes touches, like the native view does.
    return const ColoredBox(color: Color(0x00000000), child: SizedBox.expand());
  }

  @override
  Future<void> init(int mapId) async {}

  @override
  Future<void> updateMapConfiguration(
    MapConfiguration configuration, {
    required int mapId,
  }) async {
    if (configuration.padding case final padding?) paddings.add(padding);
  }

  @override
  Future<void> updateMarkers(
    MarkerUpdates markerUpdates, {
    required int mapId,
  }) async {
    this.markerUpdates++;
    for (final marker in markerUpdates.markersToChange) {
      movedMarkers.add(marker.markerId.value);
    }
    for (final id in markerUpdates.markerIdsToRemove) {
      markers.remove(id.value);
    }
    for (final marker in {
      ...markerUpdates.markersToAdd,
      ...markerUpdates.markersToChange,
    }) {
      markers[marker.markerId.value] = marker;
    }
  }

  @override
  Future<void> updatePolylines(
    PolylineUpdates polylineUpdates, {
    required int mapId,
  }) async {
    for (final id in polylineUpdates.polylineIdsToRemove) {
      lines.remove(id.value);
    }
    for (final line in {
      ...polylineUpdates.polylinesToAdd,
      ...polylineUpdates.polylinesToChange,
    }) {
      lines[line.polylineId.value] = line;
    }
  }

  @override
  Future<void> moveCamera(CameraUpdate update, {required int mapId}) async {
    jumps.add(update);
    _follow(update);
  }

  @override
  Future<void> animateCameraWithConfiguration(
    CameraUpdate update,
    CameraUpdateAnimationConfiguration configuration, {
    required int mapId,
  }) async {
    glides.add(update);
    _follow(update);
  }

  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) => _on();

  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) => _on();

  @override
  void dispose({required int mapId}) {}

  // Nothing below matters to this app, but the map widget asks for it.

  @override
  Future<void> updatePolygons(
    PolygonUpdates polygonUpdates, {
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
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) => _on();

  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) => _on();

  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) => _on();

  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) => _on();

  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) => _on();

  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) => _on();

  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) => _on();

  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) => _on();

  @override
  Stream<PointOfInterestTapEvent> onPointOfInterestTap({required int mapId}) =>
      _on();

  @override
  Stream<MapTapEvent> onTap({required int mapId}) => _on();

  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) => _on();

  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) => _on();

  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) =>
      _on();

  Stream<T> _on<T>() => _events.stream.where((event) => event is T).cast<T>();
}

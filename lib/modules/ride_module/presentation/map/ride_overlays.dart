import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/geo/geo_point.dart';
import '../../../../core/resources/tokens/app_tokens.dart';
import '../../domain/entities/place_entity.dart';
import '../../domain/entities/ride_route_entity.dart';
import '../controllers/ride_stage.dart';
import 'car_pose.dart';
import 'geo_point_extensions.dart';
import 'marker_icons.dart';

/// What is drawn on the map at one stage of the ride.
///
/// Everything that stays put is built once. Only the car, and the line behind
/// it, are made again while it drives.
class RideOverlays {
  RideOverlays({
    required this._stage,
    required this._route,
    required this._icons,
    required this._tokens,
    required PlaceEntity? pickup,
    required PlaceEntity? destination,
  }) {
    if (pickup != null) _fixedMarkers.add(_pickupMarker(pickup.point));
    if (destination != null) {
      _fixedMarkers.addAll(_destinationMarkers(destination.point));
    }
    final route = _route;
    if (route != null) _fixedLines.addAll(_routeLines(route.path.points));
  }

  /// The grey line grows in steps this long. The car's disc covers the end of
  /// it, so finer steps would cost messages and change nothing.
  static const _travelledStep = 10.0;

  /// The car counts as arrived this close to the end of the route.
  static const _arrivedWithin = 1.0;

  /// The tip of the pin sits just above the lower edge of its picture.
  static const _pinAnchor = Offset(0.5, 0.98);
  static const _centerAnchor = Offset(0.5, 0.5);

  static const _carIds = [MarkerId('car'), MarkerId('car_again')];

  final RideStage _stage;
  final RideRouteEntity? _route;
  final MarkerIcons _icons;
  final AppTokens _tokens;

  final Set<Marker> _fixedMarkers = {};
  final Set<Polyline> _fixedLines = {};

  double? _travelledSteps;
  Polyline? _travelledLine;
  int _carTurn = 0;

  Set<Marker> markersWith(CarPose? car) {
    if (car == null || !_isCarVisible(car)) return _fixedMarkers;
    return {..._fixedMarkers, _carMarker(car)};
  }

  Set<Polyline> linesWith(CarPose? car) {
    final route = _route;
    // After the arrival the whole route is green again.
    if (car == null || route == null || !_stage.isUnderWay) return _fixedLines;

    final steps = (car.distance / _travelledStep).floorToDouble();
    if (steps != _travelledSteps) {
      _travelledSteps = steps;
      _travelledLine = _line(
        'travelled',
        route.path.upTo(steps * _travelledStep),
        color: _tokens.colors.routeTravelled,
        width: _tokens.sizes.routeWidth,
        order: 3,
      );
    }
    return {..._fixedLines, ?_travelledLine};
  }

  /// On arrival the car first finishes its way to the pin.
  bool _isCarVisible(CarPose car) {
    final length = _route?.path.length ?? 0;
    return _stage.isUnderWay ||
        (_stage == RideStage.arrived && car.distance < length - _arrivedWithin);
  }

  Marker _pickupMarker(GeoPoint point) => Marker(
    markerId: const MarkerId('pickup'),
    position: point.toLatLng(),
    icon: _icons.pickup,
    anchor: _centerAnchor,
    consumeTapEvents: true,
    zIndexInt: 1,
  );

  List<Marker> _destinationMarkers(GeoPoint point) => [
    Marker(
      markerId: const MarkerId('route_end'),
      position: point.toLatLng(),
      icon: _icons.routeEnd,
      anchor: _centerAnchor,
      consumeTapEvents: true,
      zIndexInt: 1,
    ),
    Marker(
      markerId: const MarkerId('destination'),
      position: point.toLatLng(),
      icon: _icons.destination,
      anchor: _pinAnchor,
      consumeTapEvents: true,
      zIndexInt: 2,
    ),
  ];

  /// The same marker all the way on Android, a new one for every pose on iOS.
  ///
  /// The iOS map animates each marker it is told to move. At 30 poses a second
  /// these animations cut each other short: the car falls half a second behind
  /// its place, and jumps there when a frame is late. A marker the map has not
  /// seen yet goes straight to its place.
  MarkerId _nextCarId() {
    if (defaultTargetPlatform == TargetPlatform.iOS) _carTurn = 1 - _carTurn;
    return _carIds[_carTurn];
  }

  Marker _carMarker(CarPose car) => Marker(
    markerId: _nextCarId(),
    position: car.point.toLatLng(),
    rotation: car.heading,
    icon: _stage == RideStage.lost ? _icons.mutedCar : _icons.car,
    anchor: _centerAnchor,
    flat: true,
    consumeTapEvents: true,
    zIndexInt: 3,
  );

  List<Polyline> _routeLines(List<GeoPoint> points) => [
    _line(
      'casing',
      points,
      color: _tokens.colors.routeCasing,
      width: _tokens.sizes.routeCasingWidth,
      order: 1,
    ),
    _line(
      'route',
      points,
      color: _tokens.colors.primary,
      width: _tokens.sizes.routeWidth,
      order: 2,
    ),
  ];

  static Polyline _line(
    String id,
    List<GeoPoint> points, {
    required Color color,
    required int width,
    required int order,
  }) {
    return Polyline(
      polylineId: PolylineId(id),
      points: [for (final point in points) point.toLatLng()],
      color: color,
      width: width,
      zIndex: order,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    );
  }
}

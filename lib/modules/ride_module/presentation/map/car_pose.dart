import '../../../../core/geo/geo_point.dart';

/// Where the car is drawn on one frame.
class CarPose {
  const CarPose({
    required this.distance,
    required this.point,
    required this.heading,
  });

  /// Meters from the start of the route.
  final double distance;
  final GeoPoint point;

  /// Compass direction of the front of the car, 0..360.
  final double heading;
}

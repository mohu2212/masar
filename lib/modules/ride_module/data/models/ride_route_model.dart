import '../../../../core/geo/geo_point.dart';
import '../../../../core/geo/route_path.dart';
import '../../domain/entities/ride_route_entity.dart';
import 'osrm_coordinate.dart';

/// The best route of an OSRM `route` answer.
class RideRouteModel {
  const RideRouteModel({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.streetLengths,
  });

  /// Throws when the answer holds no usable route; the repository turns that
  /// into a failure.
  factory RideRouteModel.fromJson(Map<String, dynamic> json) {
    final routes = json['routes'] as List<dynamic>;
    final route = routes.first as Map<String, dynamic>;
    final geometry = route['geometry'] as Map<String, dynamic>;
    return RideRouteModel(
      points: [
        for (final coordinate in geometry['coordinates'] as List<dynamic>)
          OsrmCoordinate.parse(coordinate),
      ],
      distanceMeters: (route['distance'] as num).toDouble(),
      durationSeconds: (route['duration'] as num).toDouble(),
      streetLengths: _measureStreets(route['legs'] as List<dynamic>),
    );
  }

  final List<GeoPoint> points;
  final double distanceMeters;
  final double durationSeconds;

  /// Meters driven on each named street.
  final Map<String, double> streetLengths;

  RideRouteEntity toEntity() {
    return RideRouteEntity(
      path: RoutePath(points),
      distanceMeters: distanceMeters,
      duration: Duration(milliseconds: (durationSeconds * 1000).round()),
      mainStreet: _longestStreet(),
    );
  }

  String? _longestStreet() {
    if (streetLengths.isEmpty) return null;
    return streetLengths.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
  }

  /// A street is often split over several steps, so its parts are added up.
  static Map<String, double> _measureStreets(List<dynamic> legs) {
    final lengths = <String, double>{};
    for (final leg in legs.cast<Map<String, dynamic>>()) {
      final steps = leg['steps'] as List<dynamic>? ?? const [];
      for (final step in steps.cast<Map<String, dynamic>>()) {
        final name = step['name'] as String? ?? '';
        if (name.isEmpty) continue;
        final meters = (step['distance'] as num).toDouble();
        lengths.update(name, (sum) => sum + meters, ifAbsent: () => meters);
      }
    }
    return lengths;
  }
}

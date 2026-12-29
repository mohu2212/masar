import '../../../../core/geo/geo_point.dart';

/// The only place that knows OSRM puts longitude first.
abstract final class OsrmCoordinate {
  static GeoPoint parse(Object? json) {
    final [longitude as num, latitude as num, ...] = json! as List<Object?>;
    return GeoPoint(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    );
  }

  /// Five decimals are about a meter, finer than a finger on a map.
  static String format(GeoPoint point) =>
      '${point.longitude.toStringAsFixed(5)},'
      '${point.latitude.toStringAsFixed(5)}';
}

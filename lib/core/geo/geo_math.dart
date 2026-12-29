import 'dart:math' as math;

import 'geo_point.dart';

const double _earthRadiusMeters = 6371008.8;
const double _degreesPerRadian = 180 / math.pi;

/// Great-circle distance between two points, in meters.
double distanceBetween(GeoPoint a, GeoPoint b) {
  final latitudeA = a.latitude / _degreesPerRadian;
  final latitudeB = b.latitude / _degreesPerRadian;
  final halfLatitude = (latitudeB - latitudeA) / 2;
  final halfLongitude = (b.longitude - a.longitude) / _degreesPerRadian / 2;
  final h =
      math.pow(math.sin(halfLatitude), 2) +
      math.cos(latitudeA) *
          math.cos(latitudeB) *
          math.pow(math.sin(halfLongitude), 2);
  return 2 * _earthRadiusMeters * math.asin(math.sqrt(math.min(1, h)));
}

/// Compass direction from [from] to [to]: 0 is north, 90 is east.
double bearingBetween(GeoPoint from, GeoPoint to) {
  final latitudeA = from.latitude / _degreesPerRadian;
  final latitudeB = to.latitude / _degreesPerRadian;
  final deltaLongitude = (to.longitude - from.longitude) / _degreesPerRadian;
  final y = math.sin(deltaLongitude) * math.cos(latitudeB);
  final x =
      math.cos(latitudeA) * math.sin(latitudeB) -
      math.sin(latitudeA) * math.cos(latitudeB) * math.cos(deltaLongitude);
  return normalizeDegrees(math.atan2(y, x) * _degreesPerRadian);
}

/// The same angle inside 0..360.
double normalizeDegrees(double degrees) => (degrees % 360 + 360) % 360;

/// The signed turn from [from] to [to] along the shortest arc, -180..180.
///
/// Going from 350° to 10° is a turn of +20°, not -340°.
double shortestTurn({required double from, required double to}) {
  final turn = normalizeDegrees(to - from);
  return turn > 180 ? turn - 360 : turn;
}

/// The point at [fraction] of the straight line between [a] and [b].
///
/// Accurate for route segments, which are at most a few hundred meters.
GeoPoint pointBetween(GeoPoint a, GeoPoint b, double fraction) {
  return GeoPoint(
    latitude: a.latitude + (b.latitude - a.latitude) * fraction,
    longitude: a.longitude + (b.longitude - a.longitude) * fraction,
  );
}

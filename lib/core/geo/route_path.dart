import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'geo_math.dart';
import 'geo_point.dart';

/// A route measured along its own line.
///
/// Everything that moves is described by one number, the distance from the
/// start. That number can be animated without cutting corners, which raw
/// coordinates cannot.
class RoutePath extends Equatable {
  RoutePath(List<GeoPoint> points)
    : assert(points.length >= 2, 'A route needs a start and an end'),
      points = List.unmodifiable(points),
      _distances = _measure(points);

  final List<GeoPoint> points;

  /// Distance from the start to the point with the same index, in meters.
  final List<double> _distances;

  double get length => _distances.last;
  GeoPoint get start => points.first;
  GeoPoint get end => points.last;

  /// The position after driving [distance] meters. Clamped to the route.
  GeoPoint pointAt(double distance) {
    final travelled = distance.clamp(0.0, length);
    final index = _segmentAt(travelled);
    return pointBetween(
      points[index],
      points[index + 1],
      _fractionOf(travelled, index),
    );
  }

  /// The driving direction at [distance].
  ///
  /// Measured between a point just behind and one just ahead, so the car turns
  /// through a corner instead of snapping at it.
  double headingAt(double distance, {double reach = 14}) {
    final travelled = distance.clamp(0.0, length);
    final behind = pointAt(travelled - reach);
    final ahead = pointAt(travelled + reach);
    return bearingBetween(behind, ahead);
  }

  /// How far along the route [point] is, looking only ahead of [from].
  ///
  /// The car never drives backwards, and a route may pass the same street
  /// twice. Searching forward and keeping the first of two equally good
  /// matches picks the right pass.
  double project(GeoPoint point, {double from = 0}) {
    const tieMeters = 1.0;
    final start = from.clamp(0.0, length);
    var bestDistance = start;
    var bestOffset = distanceBetween(point, pointAt(start));
    for (var i = _segmentAt(start); i < points.length - 1; i++) {
      final fraction = _closestFraction(point, points[i], points[i + 1]);
      final along = math.max(
        start,
        _distances[i] + (_distances[i + 1] - _distances[i]) * fraction,
      );
      final offset = distanceBetween(point, pointAt(along));
      if (offset < bestOffset - tieMeters ||
          (offset < bestOffset && along - bestDistance < tieMeters)) {
        bestOffset = offset;
        bestDistance = along;
      }
    }
    return bestDistance;
  }

  /// The part of the route from its start to [distance], for drawing.
  List<GeoPoint> upTo(double distance) {
    final travelled = distance.clamp(0.0, length);
    final index = _segmentAt(travelled);
    return [...points.take(index + 1), pointAt(travelled)];
  }

  /// Index of the segment that holds [distance].
  int _segmentAt(double distance) {
    var low = 0;
    var high = points.length - 2;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (_distances[middle] <= distance) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  }

  double _fractionOf(double distance, int index) {
    final segment = _distances[index + 1] - _distances[index];
    if (segment == 0) return 0;
    return ((distance - _distances[index]) / segment).clamp(0.0, 1.0);
  }

  /// Where the perpendicular from [point] meets the segment, as 0..1.
  ///
  /// Works on a flat plane around the segment: longitude shrinks with latitude,
  /// everything else is close enough at this scale.
  static double _closestFraction(GeoPoint point, GeoPoint a, GeoPoint b) {
    final shrink = math.cos(a.latitude * math.pi / 180);
    final segmentX = (b.longitude - a.longitude) * shrink;
    final segmentY = b.latitude - a.latitude;
    final squared = segmentX * segmentX + segmentY * segmentY;
    if (squared == 0) return 0;
    final pointX = (point.longitude - a.longitude) * shrink;
    final pointY = point.latitude - a.latitude;
    return ((pointX * segmentX + pointY * segmentY) / squared).clamp(0.0, 1.0);
  }

  static List<double> _measure(List<GeoPoint> points) {
    var total = 0.0;
    return List.unmodifiable([
      0.0,
      for (var i = 1; i < points.length; i++)
        total += distanceBetween(points[i - 1], points[i]),
    ]);
  }

  @override
  List<Object?> get props => [points];
}

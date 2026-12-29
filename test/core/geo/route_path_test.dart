import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/geo/geo_math.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/core/geo/route_path.dart';

import '../../helpers/ride_fixtures.dart';

void main() {
  final corner = distanceBetween(cornerPath.points[0], cornerPath.points[1]);

  test('length is the sum of the segments, not the straight line', () {
    final straight = distanceBetween(cornerPath.start, cornerPath.end);

    expect(cornerPath.length, closeTo(2001, 1));
    expect(cornerPath.length, greaterThan(straight * 1.4));
  });

  group('pointAt', () {
    test('follows the road around the corner', () {
      expect(cornerPath.pointAt(corner), cornerPath.points[1]);

      final halfway = cornerPath.pointAt(corner / 2);
      expect(halfway.longitude, 46.7);
      expect(halfway.latitude, closeTo(24.6955, 1e-6));
    });

    test('stays on the route before the start and past the end', () {
      expect(cornerPath.pointAt(-50), cornerPath.start);
      expect(cornerPath.pointAt(cornerPath.length + 50), cornerPath.end);
    });
  });

  group('headingAt', () {
    test('is the direction of the road', () {
      expect(cornerPath.headingAt(corner / 2), closeTo(180, 0.5));
      expect(cornerPath.headingAt(corner + 500), closeTo(90, 0.5));
    });

    test('turns through a corner instead of snapping', () {
      expect(cornerPath.headingAt(corner), closeTo(135, 2));
    });

    test('is still defined at both ends', () {
      expect(cornerPath.headingAt(0), closeTo(180, 0.5));
      expect(cornerPath.headingAt(cornerPath.length), closeTo(90, 0.5));
    });
  });

  group('project', () {
    test('finds how far along the route a point beside it is', () {
      // About 20 meters west of the first street.
      const beside = GeoPoint(latitude: 24.6955, longitude: 46.6998);

      expect(cornerPath.project(beside), closeTo(corner / 2, 1));
    });

    test('never goes back behind the last known position', () {
      final behind = cornerPath.pointAt(100);

      expect(cornerPath.project(behind, from: 400), 400);
    });

    test('picks the first pass of a street the route uses twice', () {
      final outAndBack = RoutePath(const [
        GeoPoint(latitude: 24.700, longitude: 46.700),
        GeoPoint(latitude: 24.709, longitude: 46.700),
        GeoPoint(latitude: 24.700, longitude: 46.700),
      ]);
      const onStreet = GeoPoint(latitude: 24.7045, longitude: 46.7);

      final first = outAndBack.project(onStreet, from: 200);
      final second = outAndBack.project(onStreet, from: 700);

      expect(first, closeTo(outAndBack.length * 0.25, 1));
      expect(second, closeTo(outAndBack.length * 0.75, 1));
    });
  });

  group('upTo', () {
    test('is the driven part, ending exactly at the car', () {
      final driven = cornerPath.upTo(corner + 300);

      expect(driven.first, cornerPath.start);
      expect(driven[1], cornerPath.points[1]);
      expect(driven.last, cornerPath.pointAt(corner + 300));
    });
  });

  test('a repeated point in the geometry does not break the maths', () {
    final path = RoutePath(const [
      GeoPoint(latitude: 24.70, longitude: 46.70),
      GeoPoint(latitude: 24.70, longitude: 46.70),
      GeoPoint(latitude: 24.71, longitude: 46.70),
    ]);

    expect(path.pointAt(0).latitude, 24.70);
    expect(path.headingAt(0), closeTo(0, 0.5));
    expect(path.project(path.end), closeTo(path.length, 0.01));
  });
}

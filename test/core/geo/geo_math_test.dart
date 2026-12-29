import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/geo/geo_math.dart';
import 'package:masar/core/geo/geo_point.dart';

void main() {
  const origin = GeoPoint(latitude: 24.7, longitude: 46.7);

  test('a thousandth of a degree of latitude is about 111 meters', () {
    const north = GeoPoint(latitude: 24.701, longitude: 46.7);

    expect(distanceBetween(origin, north), closeTo(111.2, 0.1));
  });

  test('longitude degrees shrink with latitude', () {
    const east = GeoPoint(latitude: 24.7, longitude: 46.701);

    expect(distanceBetween(origin, east), closeTo(101, 0.1));
  });

  group('bearing', () {
    final cases = {
      const GeoPoint(latitude: 24.8, longitude: 46.7): 0.0,
      const GeoPoint(latitude: 24.7, longitude: 46.8): 90.0,
      const GeoPoint(latitude: 24.6, longitude: 46.7): 180.0,
      const GeoPoint(latitude: 24.7, longitude: 46.6): 270.0,
    };
    for (final MapEntry(key: target, value: degrees) in cases.entries) {
      test('$degrees degrees', () {
        expect(bearingBetween(origin, target), closeTo(degrees, 0.1));
      });
    }
  });

  group('shortest turn', () {
    test('crosses north instead of going around', () {
      expect(shortestTurn(from: 350, to: 10), closeTo(20, 1e-9));
      expect(shortestTurn(from: 10, to: 350), closeTo(-20, 1e-9));
    });

    test('is zero for the same direction', () {
      expect(shortestTurn(from: 90, to: 450), closeTo(0, 1e-9));
    });
  });
}

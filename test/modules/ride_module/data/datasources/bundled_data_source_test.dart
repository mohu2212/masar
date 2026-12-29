import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/geo/geo_math.dart';
import 'package:masar/modules/ride_module/data/datasources/bundled_data_source.dart';

import '../../../../helpers/ride_fixtures.dart';

/// Checks the files that really ship with the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dataSource = BundledDataSource(rootBundle);

  test('the saved route is the demo trip', () async {
    final route = (await dataSource.getDemoRoute()).toEntity();

    expect(route.distanceMeters, closeTo(8700, 50));
    expect(route.duration.inMinutes, 10);
    expect(route.mainStreet, 'شارع العليا');
    expect(distanceBetween(route.path.start, kingdomTower), lessThan(250));
    expect(distanceBetween(route.path.end, nationalMuseum), lessThan(250));
    // The line is as long as the server says, so no bend was simplified away.
    expect(route.path.length / route.distanceMeters, closeTo(1, 0.01));
  });

  test('every landmark is in or around Riyadh and has a size', () async {
    final landmarks = await dataSource.getLandmarks();

    expect(landmarks, hasLength(greaterThan(20)));
    expect({
      for (final landmark in landmarks) landmark.name,
    }, hasLength(landmarks.length));
    for (final landmark in landmarks) {
      expect(landmark.latitude, inInclusiveRange(24.4, 25.1));
      expect(landmark.longitude, inInclusiveRange(46.4, 47.1));
      expect(landmark.radius, greaterThan(0));
    }
  });
}

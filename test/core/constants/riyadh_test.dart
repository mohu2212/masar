import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/riyadh.dart';
import 'package:masar/core/geo/geo_point.dart';

void main() {
  test('the museum is suggested, unless the trip starts there', () {
    const besideMuseum = GeoPoint(latitude: 24.6500, longitude: 46.7120);

    expect(
      Riyadh.suggestedDestinationFrom(Riyadh.kingdomTower),
      Riyadh.nationalMuseum,
    );
    expect(Riyadh.suggestedDestinationFrom(besideMuseum), Riyadh.kingdomTower);
  });
}

import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/ride_fixtures.dart';

void main() {
  test('distance and time shrink together along the route', () {
    final progress = cornerRoute.progressAt(cornerPath.length * 0.25);

    expect(progress.fraction, closeTo(0.25, 1e-9));
    expect(progress.remainingMeters, closeTo(1500, 0.01));
    expect(progress.minutesLeft, 8); // 7.5 rounds up
  });

  test('the estimate never reaches zero before the captain arrives', () {
    expect(cornerRoute.progressAt(cornerPath.length * 0.99).minutesLeft, 1);
    expect(cornerRoute.progressAt(cornerPath.length).minutesLeft, 1);
  });

  test('stays between zero and the whole trip', () {
    expect(cornerRoute.progressAt(-10).fraction, 0);
    expect(cornerRoute.progressAt(cornerPath.length + 10).fraction, 1);
  });
}

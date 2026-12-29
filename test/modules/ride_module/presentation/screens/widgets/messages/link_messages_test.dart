import 'package:flutter_test/flutter_test.dart';

import '../../../../../../helpers/ride_robot.dart';

void main() {
  Future<RideRobot> openLostTrip(WidgetTester tester) async {
    final ride = RideRobot(tester);
    await ride.open();
    await ride.startTrip();
    await ride.report(0.2);
    ride.trips.setConnected(false);
    await ride.wait();
    return ride;
  }

  testWidgets('the strip counts how old the position is', (tester) async {
    final ride = await openLostTrip(tester);

    await ride.wait(const Duration(seconds: 1));
    expect(find.text('آخر تحديث منذ ثانيتين'), findsOne);

    await ride.wait(const Duration(seconds: 9));
    expect(find.text('آخر تحديث منذ 11 ثانية'), findsOne);

    await ride.wait(const Duration(seconds: 50));
    expect(find.text('آخر تحديث منذ دقيقة'), findsOne);
  });

  testWidgets('the good news stays for three seconds', (tester) async {
    final ride = await openLostTrip(tester);

    await ride.report(0.4);
    expect(find.text('عاد الاتصال بالكابتن'), findsOne);
    expect(find.textContaining('آخر تحديث منذ'), findsNothing);

    await ride.wait(const Duration(seconds: 3));
    expect(find.text('عاد الاتصال بالكابتن'), findsNothing);
  });

  testWidgets('an arrival is news enough', (tester) async {
    final ride = await openLostTrip(tester);

    await ride.arrive();

    expect(find.text('الحمد لله على السلامة'), findsOne);
    expect(find.text('عاد الاتصال بالكابتن'), findsNothing);
  });
}

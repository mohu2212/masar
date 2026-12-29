import 'package:either_dart/either.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show GoogleMap;
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/errors/app_message.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/geo/geo_math.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/modules/ride_module/presentation/map/geo_point_extensions.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/ride_card.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/trip_controls.dart';

import '../../../../helpers/ride_fixtures.dart';
import '../../../../helpers/ride_robot.dart';

void main() {
  testWidgets('a whole ride, and the start of the next one', (tester) async {
    final ride = RideRobot(tester);
    await ride.open();
    expect(find.text('من وين نبدأ؟'), findsOne);
    expect(find.text('برج المملكة'), findsOne);

    await ride.tap('تأكيد موقع الانطلاق');
    expect(find.text('وين وجهتك؟'), findsOne);
    expect(find.text('المتحف الوطني'), findsOne, reason: 'suggested');

    await ride.tap('تأكيد الوجهة');
    expect(find.text('مشوارك جاهز'), findsOne);
    for (final text in ['عبر شارع العليا', '10', 'دقائق', '2.0', 'كم']) {
      expect(find.text(text), findsOne);
    }
    expect(ride.map.lines.keys, containsAll(['casing', 'route']));

    await ride.tap('ابدأ المشوار');
    await ride.report(0.25);
    expect(find.text('في الطريق إلى وجهتك'), findsOne);
    expect(find.text('8'), findsOne);
    expect(find.text('1.5'), findsOne);
    expect(find.text('فهد العتيبي'), findsOne);

    ride.trips.setConnected(false);
    await ride.wait(const Duration(seconds: 1));
    expect(find.text('الاتصال منقطع'), findsOne);
    expect(find.text('آخر وقت معروف'), findsOne);

    await ride.report(0.5);
    expect(find.text('عاد الاتصال بالكابتن'), findsOne);
    expect(find.text('5'), findsOne);

    await ride.arrive();
    expect(find.text('الحمد لله على السلامة'), findsOne);
    expect(ride.trips.endedTrips, isEmpty, reason: 'still on the screen');

    await ride.tap('إنهاء المشوار');
    expect(find.text('من وين نبدأ؟'), findsOne);
    expect(ride.map.markers, isEmpty);
    expect(ride.map.lines, isEmpty);
    expect(ride.trips.endedTrips, [cornerTrip.id]);
    expect(ride.captain.stops, 1);
  });

  group('choosing a place', () {
    testWidgets('the pin names the place it is dropped on', (tester) async {
      final ride = RideRobot(tester);
      await ride.open();

      ride.map.drag(nationalMuseum);
      await ride.wait(const Duration(seconds: 1));

      expect(find.text('المتحف الوطني'), findsOne);
      expect(find.text('المربع، الرياض'), findsOne);
    });

    testWidgets('nothing can be confirmed while the map moves', (tester) async {
      final ride = RideRobot(tester);
      await ride.open();

      ride.map.lift(nationalMuseum);
      await ride.wait(const Duration(milliseconds: 300));
      expect(find.text('نحدد الموقع'), findsOne);

      await ride.tap('تأكيد موقع الانطلاق');
      expect(find.text('من وين نبدأ؟'), findsOne, reason: 'still choosing');
    });

    testWidgets('a destination beside the pickup is explained', (tester) async {
      final ride = RideRobot(tester);
      await ride.open();
      await ride.tap('تأكيد موقع الانطلاق');

      ride.map.drag(
        GeoPoint(
          latitude: kingdomTower.latitude + 0.0002,
          longitude: kingdomTower.longitude,
        ),
      );
      await ride.wait(const Duration(seconds: 1));

      expect(find.text('الوجهة قريبة جدًا. حرّك الخريطة لمكان أبعد'), findsOne);
      await ride.tap('تأكيد الوجهة');
      expect(find.text('وين وجهتك؟'), findsOne, reason: 'still choosing');
    });

    testWidgets('going back puts the pin on the previous choice', (
      tester,
    ) async {
      final ride = RideRobot(tester);
      await ride.open();
      await ride.tap('تأكيد موقع الانطلاق');

      await ride.goBack();

      expect(find.text('من وين نبدأ؟'), findsOne);
      expect(find.text('برج المملكة'), findsOne);
      expect(distanceBetween(ride.map.target, kingdomTower), lessThan(1));
    });
  });

  testWidgets('the whole route is shown, even if it comes at once', (
    tester,
  ) async {
    final ride = RideRobot(tester);
    await ride.open();

    await ride.chooseTrip();

    final shown = ride.map.glides.last as CameraUpdateNewLatLngBounds;
    for (final point in [kingdomTower, nationalMuseum, ...cornerPath.points]) {
      expect(shown.bounds.contains(point.toLatLng()), isTrue);
    }
  });

  group('when something fails', () {
    testWidgets('the route can be asked for again', (tester) async {
      final ride = RideRobot(tester);
      ride.routes.result = const Left(
        ServerFailure(AppMessage(AppTranslationKeys.errorRouteUnavailable)),
      );
      await ride.open();
      await ride.chooseTrip();
      expect(find.text('ما قدرنا نجهّز المسار'), findsOne);
      expect(find.text('تعذّر تحميل الطريق الآن. جرّب مرة ثانية'), findsOne);

      ride.routes.result = Right(cornerRoute);
      await ride.tap('إعادة المحاولة');

      expect(find.text('مشوارك جاهز'), findsOne);
    });

    testWidgets('a trip that did not open can be started again', (
      tester,
    ) async {
      final ride = RideRobot(tester);
      ride.trips.startResult = const Left(NetworkFailure());
      await ride.open();
      await ride.startTrip();
      expect(find.text('ما قدرنا نبدأ المشوار'), findsOne);

      ride.trips.startResult = const Right(null);
      await ride.tap('إعادة المحاولة');

      expect(find.text('في الطريق إلى وجهتك'), findsOne);
    });

    testWidgets('going back from a failed start keeps the route', (
      tester,
    ) async {
      final ride = RideRobot(tester);
      ride.trips.startResult = const Left(NetworkFailure());
      await ride.open();
      await ride.startTrip();

      await ride.goBack();

      expect(find.text('مشوارك جاهز'), findsOne);
    });
  });

  group('the car on the map', () {
    testWidgets('turns grey and stops while the link is lost', (tester) async {
      final ride = RideRobot(tester);
      await ride.open();
      await ride.startTrip();
      await ride.report(0.2);
      final live = ride.map.markers['car']!;

      // The captain drives on, but nothing reaches the rider.
      await ride.wait(const Duration(seconds: 6));

      final lost = ride.map.markers['car']!;
      expect(lost.icon, isNot(live.icon));
      expect(find.text('آخر تحديث منذ 7 ثوانٍ'), findsOne);
      final updates = ride.map.markerUpdates;
      await ride.wait(const Duration(seconds: 2));
      expect(ride.map.markerUpdates, updates, reason: 'it does not move');

      await ride.report(0.6, then: const Duration(seconds: 2));

      final back = ride.map.markers['car']!;
      expect(back.icon, live.icon);
      expect(
        distanceBetween(
          back.position.toGeoPoint(),
          cornerPath.pointAt(cornerPath.length * 0.6),
        ),
        lessThan(2),
      );
    });

    // Moving a marker is animated by the iOS map itself, which leaves the car
    // behind its place.
    testWidgets('on iOS it is put in its place, never moved', (tester) async {
      final ride = RideRobot(tester);
      await ride.open();
      await ride.startTrip();
      await ride.report(0.1);
      await ride.report(0.2);

      final cars = ride.map.markers.keys.where((id) => id.startsWith('car'));
      expect(cars, hasLength(1));
      expect(ride.map.markerUpdates, greaterThan(10), reason: 'it drives');
      expect(ride.map.movedMarkers, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('leaves the driven part of the route grey', (tester) async {
      final ride = RideRobot(tester);
      await ride.open();
      await ride.startTrip();
      await ride.report(0.1);
      await ride.report(0.5, then: const Duration(seconds: 2));

      final driven = ride.map.lines['travelled']!.points.last.toGeoPoint();

      // It grows in steps of ten meters.
      expect(
        distanceBetween(driven, cornerPath.pointAt(cornerPath.length * 0.5)),
        lessThan(11),
      );
    });

    testWidgets('keeps the camera until the rider looks around', (
      tester,
    ) async {
      final ride = RideRobot(tester);
      await ride.open();
      await ride.startTrip();
      for (final fraction in [0.02, 0.06, 0.1, 0.14, 0.18]) {
        await ride.report(fraction);
      }
      final car = cornerPath.pointAt(cornerPath.length * 0.18);
      // It trails the car by a few pixels.
      expect(distanceBetween(ride.map.target, car), lessThan(60));

      await tester.drag(find.byType(GoogleMap), const Offset(0, -120));
      final jumps = ride.map.jumps.length;
      await ride.report(0.5, then: const Duration(seconds: 2));
      expect(ride.map.jumps, hasLength(jumps), reason: 'the rider has it');

      await ride.tapLabel('توسيط الخريطة على السيارة');
      expect(
        distanceBetween(
          ride.map.target,
          cornerPath.pointAt(cornerPath.length * 0.5),
        ),
        lessThan(2),
      );
    });

    // A camera that steps under a finger ends the drag that is just beginning,
    // and the map does not come along.
    testWidgets('holds the camera still under a finger', (tester) async {
      final ride = RideRobot(tester);
      await ride.open();
      await ride.startTrip();
      await ride.report(0.1);

      final map = tester.getCenter(find.byType(GoogleMap));
      final finger = await tester.startGesture(map);
      final jumps = ride.map.jumps.length;
      await ride.report(0.12);
      expect(ride.map.jumps, hasLength(jumps));

      final other = await tester.startGesture(map + const Offset(40, 0));
      await finger.up();
      await ride.report(0.14);
      expect(ride.map.jumps, hasLength(jumps), reason: 'one is still there');

      await other.cancel();
      for (final fraction in [0.16, 0.18, 0.2]) {
        await ride.report(fraction);
      }
      final car = cornerPath.pointAt(cornerPath.length * 0.2);
      expect(distanceBetween(ride.map.target, car), lessThan(60));
    });
  });

  testWidgets('on arrival the map slides with the card, it does not hop', (
    tester,
  ) async {
    final ride = RideRobot(tester);
    await ride.open();
    await ride.startTrip();
    await ride.report(0.9);
    final before = ride.map.paddings.last.bottom;
    ride.map.paddings.clear();

    await ride.arrive();

    final steps = [for (final padding in ride.map.paddings) padding.bottom];
    expect(steps.last, lessThan(before), reason: 'the card got shorter');
    expect(steps, hasLength(greaterThan(2)));
    expect(steps.first, lessThan(before));
    expect(steps.first, greaterThan(steps.last));
  });

  testWidgets('the map buttons do not cover the Google logo', (tester) async {
    // Measured on a phone: the logo reaches this far above the card.
    const logoTop = 34;
    final ride = RideRobot(tester);
    await ride.open();
    await ride.startTrip();
    await ride.report(0.2);

    final buttons = tester.getRect(find.byType(TripControls));
    final card = tester.getRect(find.byType(RideCard));

    expect(card.top - buttons.bottom, greaterThan(logoTop));
  });

  testWidgets('the demo button cuts the link and brings it back', (
    tester,
  ) async {
    final ride = RideRobot(tester);
    await ride.open();
    await ride.startTrip();
    await ride.report(0.2);

    await ride.tapLabel('محاكاة انقطاع الاتصال');
    expect(ride.trips.outages, 1);

    ride.trips.setConnected(false);
    await ride.wait(const Duration(seconds: 1));
    await ride.tapLabel('إعادة الاتصال');
    expect(ride.trips.reconnects, 1);
  });
}

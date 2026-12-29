import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_assets.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/trip_road.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/trip_scene.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Finder picture(String asset) => find.byWidgetPredicate(
    (widget) =>
        widget is SvgPicture && widget.bytesLoader == SvgAssetLoader(asset),
  );

  Future<void> show(
    WidgetTester tester,
    TripScene scene, {
    TextDirection textDirection = TextDirection.rtl,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 320,
            child: Directionality(textDirection: textDirection, child: scene),
          ),
        ),
      ),
    );
  }

  group('the car', () {
    testWidgets('drives from the right, where the reading starts', (
      tester,
    ) async {
      await show(tester, const TripScene(road: TripRoad.live, position: 0));
      final start = tester.getRect(picture(AppAssets.tripCar));

      await show(tester, const TripScene(road: TripRoad.live, position: 1));
      await tester.pump(const Duration(milliseconds: 450));
      final onTheWay = tester.getRect(picture(AppAssets.tripCar));
      await tester.pump(const Duration(milliseconds: 450));
      final end = tester.getRect(picture(AppAssets.tripCar));

      expect(onTheWay.left, lessThan(start.left), reason: 'no jump');
      expect(end.left, lessThan(onTheWay.left));
      // It never stands on the pin.
      expect(
        end.left,
        greaterThan(tester.getRect(picture(AppAssets.tripPin)).right),
      );
    });

    testWidgets('drives from the left in a left-to-right language', (
      tester,
    ) async {
      await show(
        tester,
        const TripScene(road: TripRoad.live, position: 0),
        textDirection: TextDirection.ltr,
      );

      final scene = tester.getRect(find.byType(TripScene));
      final car = tester.getRect(picture(AppAssets.tripCar));
      expect(car.center.dx, lessThan(scene.center.dx));
    });
  });

  group('the dashes', () {
    testWidgets('move only while the route is looked for', (tester) async {
      await show(tester, const TripScene(road: TripRoad.planned));
      await tester.pumpAndSettle();

      await show(tester, const TripScene(road: TripRoad.searching));
      await tester.pump(const Duration(seconds: 5));
      expect(tester.hasRunningAnimations, isTrue);

      await show(tester, const TripScene(road: TripRoad.live, position: 0));
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('stand still when the phone asks for less motion', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await show(tester, const TripScene(road: TripRoad.searching));
      await tester.pump();

      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}

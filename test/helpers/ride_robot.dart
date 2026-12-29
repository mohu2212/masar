import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show GoogleMap;
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:masar/app.dart';
import 'package:masar/core/localization/app_localization.dart';
import 'package:masar/core/services/services_locator.dart';
import 'package:masar/modules/ride_module/domain/entities/captain_update_entity.dart';
import 'package:masar/modules/ride_module/domain/usecases/describe_point.dart';
import 'package:masar/modules/ride_module/domain/usecases/end_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/get_ride_route.dart';
import 'package:masar/modules/ride_module/domain/usecases/reconnect_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/simulate_outage.dart';
import 'package:masar/modules/ride_module/domain/usecases/start_trip.dart';
import 'package:masar/modules/ride_module/domain/usecases/watch_trip.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_plan/ride_plan_bloc.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_tracking/ride_tracking_bloc.dart';

import 'fake_captain_repository.dart';
import 'fake_map_platform.dart';
import 'fake_place_repository.dart';
import 'fake_route_repository.dart';
import 'fake_trip_repository.dart';
import 'ride_fixtures.dart';

/// Runs the whole app on a fake map, with servers and a captain that do what
/// the test says.
class RideRobot {
  RideRobot(this.tester);

  final WidgetTester tester;

  final map = FakeMapPlatform();
  final places = FakePlaceRepository();
  final routes = FakeRouteRepository();
  final trips = FakeTripRepository();
  final captain = FakeCaptainRepository();

  /// The phone of the design.
  static const phone = Size(393, 852);

  Future<void> open({Size size = phone, double textScale = 1}) async {
    const pixelRatio = 2.0;
    const insets = FakeViewPadding(
      top: 50 * pixelRatio,
      bottom: 34 * pixelRatio,
    );
    tester.view
      ..devicePixelRatio = pixelRatio
      ..physicalSize = size * pixelRatio
      ..viewPadding = insets
      ..padding = insets;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    // Both keep futures of the previous test, which never complete in this
    // one's fake time.
    rootBundle.clear();
    svg.cache.clear();
    GoogleMapsFlutterPlatform.instance = map;

    await sl.reset();
    sl
      ..registerFactory(
        () => RidePlanBloc(
          describePoint: DescribePoint(places),
          getRideRoute: GetRideRoute(routes),
        ),
      )
      ..registerFactory(
        () => RideTrackingBloc(
          startTrip: StartTrip(trips: trips, captain: captain),
          watchTrip: WatchTrip(trips, now: () => clock.now()),
          reconnectTrip: ReconnectTrip(trips),
          simulateOutage: SimulateOutage(trips),
          endTrip: EndTrip(trips: trips, captain: captain),
        ),
      );
    addTearDown(sl.reset);

    await tester.pumpWidget(const AppLocalization(child: MasarApp()));
    // The markers are drawn by the engine, which does not follow fake time.
    for (var i = 0; i < 50 && find.byType(GoogleMap).evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await wait(const Duration(seconds: 1));
  }

  /// Lets time pass, a frame at a time.
  ///
  /// A cancelled stream finishes on the real event loop, which fake time does
  /// not reach. Both are moved forward together.
  Future<void> wait([Duration time = Duration.zero]) async {
    const frame = Duration(milliseconds: 100);
    await _settle();
    for (var passed = Duration.zero; passed < time; passed += frame) {
      await tester.pump(frame);
      await _settle();
    }
  }

  Future<void> _settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => pumpEventQueue(times: 3));
      await tester.pump();
    }
  }

  /// Taps a button of the card, which scrolls when the text is large.
  Future<void> tap(String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pump();
    await tester.tap(find.text(text));
    await wait(const Duration(milliseconds: 1500));
  }

  /// Taps a button that has a picture instead of a text.
  Future<void> tapLabel(String label) async {
    await tester.tap(find.byTooltip(label));
    await wait(const Duration(milliseconds: 1500));
  }

  Future<void> goBack() => tapLabel('رجوع للخطوة السابقة');

  Future<void> chooseTrip() async {
    await tap('تأكيد موقع الانطلاق');
    await tap('تأكيد الوجهة');
  }

  Future<void> startTrip() async {
    await chooseTrip();
    await tap('ابدأ المشوار');
  }

  int _sequence = 0;

  /// The captain reports from [fraction] of the route.
  Future<void> report(
    double fraction, {
    Duration then = const Duration(seconds: 1),
  }) async {
    trips.report(reportAt(fraction, sequence: _sequence++));
    await wait(then);
  }

  /// The captain reports the end of the trip.
  Future<void> arrive() async {
    trips.report(
      reportAt(1, sequence: _sequence++, status: TripStatus.arrived),
    );
    await wait(const Duration(seconds: 2));
  }
}

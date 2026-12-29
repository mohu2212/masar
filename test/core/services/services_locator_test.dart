import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/config/app_config.dart';
import 'package:masar/core/services/services_locator.dart';
import 'package:masar/modules/ride_module/data/datasources/base_captain_data_source.dart';
import 'package:masar/modules/ride_module/data/datasources/base_rider_data_source.dart';
import 'package:masar/modules/ride_module/data/datasources/firebase_captain_data_source.dart';
import 'package:masar/modules/ride_module/data/datasources/firebase_rider_data_source.dart';
import 'package:masar/modules/ride_module/domain/repository/base_outage_repository.dart';
import 'package:masar/modules/ride_module/domain/repository/base_trip_repository.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_plan/ride_plan_bloc.dart';
import 'package:masar/modules/ride_module/presentation/controllers/ride_tracking/ride_tracking_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(sl.reset);

  test('builds everything the screen needs', () async {
    setUpServices(trackingSource: TrackingSource.local);

    final (plan, tracking) = (sl<RidePlanBloc>(), sl<RideTrackingBloc>());

    await plan.close();
    await tracking.close();
  });

  test('every screen gets its own BLoCs', () async {
    setUpServices(trackingSource: TrackingSource.local);

    final (first, second) = (sl<RidePlanBloc>(), sl<RidePlanBloc>());

    expect(first, isNot(same(second)));

    await first.close();
    await second.close();
  });

  test('the outage acts on the feed the trip listens to', () {
    setUpServices(trackingSource: TrackingSource.local);

    expect(sl<BaseOutageRepository>(), same(sl<BaseTripRepository>()));
  });

  test('in memory, rider and captain share one feed', () {
    setUpServices(trackingSource: TrackingSource.local);

    expect(sl<BaseRiderDataSource>(), same(sl<BaseCaptainDataSource>()));
  });

  test('on Firebase, rider and captain are two users', () {
    setUpServices(trackingSource: TrackingSource.firebase);

    expect(sl<BaseRiderDataSource>(), isA<FirebaseRiderDataSource>());
    expect(sl<BaseCaptainDataSource>(), isA<FirebaseCaptainDataSource>());
  });

  group('prepareLiveFeed', () {
    test('has nothing to do for a trip in memory', () async {
      setUpServices(trackingSource: TrackingSource.local);

      await expectLater(prepareLiveFeed(), completes);
    });

    // There is no Firebase behind a unit test, so signing in fails here.
    test('keeps a failure to itself', () async {
      setUpServices(trackingSource: TrackingSource.firebase);

      await expectLater(prepareLiveFeed(), completes);
    });
  });
}

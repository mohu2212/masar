import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../firebase_options.dart';
import '../../modules/ride_module/data/datasources/base_bundled_data_source.dart';
import '../../modules/ride_module/data/datasources/base_captain_data_source.dart';
import '../../modules/ride_module/data/datasources/base_osrm_data_source.dart';
import '../../modules/ride_module/data/datasources/base_rider_data_source.dart';
import '../../modules/ride_module/data/datasources/bundled_data_source.dart';
import '../../modules/ride_module/data/datasources/firebase_captain_data_source.dart';
import '../../modules/ride_module/data/datasources/firebase_rider_data_source.dart';
import '../../modules/ride_module/data/datasources/local_trip_data_source.dart';
import '../../modules/ride_module/data/datasources/osrm_data_source.dart';
import '../../modules/ride_module/data/repository/captain_repository_impl.dart';
import '../../modules/ride_module/data/repository/place_repository_impl.dart';
import '../../modules/ride_module/data/repository/route_repository_impl.dart';
import '../../modules/ride_module/data/repository/trip_repository_impl.dart';
import '../../modules/ride_module/data/simulation/captain_simulator.dart';
import '../../modules/ride_module/domain/repository/base_captain_repository.dart';
import '../../modules/ride_module/domain/repository/base_outage_repository.dart';
import '../../modules/ride_module/domain/repository/base_place_repository.dart';
import '../../modules/ride_module/domain/repository/base_route_repository.dart';
import '../../modules/ride_module/domain/repository/base_trip_repository.dart';
import '../../modules/ride_module/domain/usecases/describe_point.dart';
import '../../modules/ride_module/domain/usecases/end_trip.dart';
import '../../modules/ride_module/domain/usecases/get_ride_route.dart';
import '../../modules/ride_module/domain/usecases/reconnect_trip.dart';
import '../../modules/ride_module/domain/usecases/simulate_outage.dart';
import '../../modules/ride_module/domain/usecases/start_trip.dart';
import '../../modules/ride_module/domain/usecases/watch_trip.dart';
import '../../modules/ride_module/presentation/controllers/ride_plan/ride_plan_bloc.dart';
import '../../modules/ride_module/presentation/controllers/ride_tracking/ride_tracking_bloc.dart';
import '../config/app_config.dart';
import '../data/remote/dio_client.dart';
import '../data/remote/firebase_connection.dart';
import '../utils/app_logger.dart';

final sl = GetIt.instance;

/// The two people of a live trip, each signed in with an account of its own.
enum _FeedUser { rider, captain }

/// Connects every abstract type to its implementation.
///
/// The only file that knows them all, and the only one in `core` that may
/// look into a module. Nothing is created here: each object is built the
/// first time somebody asks for it.
void setUpServices({TrackingSource? trackingSource}) {
  // External
  sl.registerLazySingleton<Dio>(DioClient.create);

  // BLoCs
  sl
    ..registerFactory(
      () => RidePlanBloc(describePoint: sl(), getRideRoute: sl()),
    )
    ..registerFactory(
      () => RideTrackingBloc(
        startTrip: sl(),
        watchTrip: sl(),
        reconnectTrip: sl(),
        simulateOutage: sl(),
        endTrip: sl(),
      ),
    );

  // Use cases
  sl
    ..registerLazySingleton(() => DescribePoint(sl()))
    ..registerLazySingleton(() => GetRideRoute(sl()))
    ..registerLazySingleton(() => StartTrip(trips: sl(), captain: sl()))
    ..registerLazySingleton(() => WatchTrip(sl()))
    ..registerLazySingleton(() => ReconnectTrip(sl()))
    ..registerLazySingleton(() => SimulateOutage(sl()))
    ..registerLazySingleton(() => EndTrip(trips: sl(), captain: sl()));

  // Repositories
  sl
    ..registerLazySingleton<BasePlaceRepository>(
      () => PlaceRepositoryImpl(osrm: sl(), bundled: sl()),
    )
    ..registerLazySingleton<BaseRouteRepository>(
      () => RouteRepositoryImpl(osrm: sl(), bundled: sl()),
    )
    ..registerLazySingleton(() => TripRepositoryImpl(sl()))
    ..registerLazySingleton<BaseTripRepository>(sl.call<TripRepositoryImpl>)
    ..registerLazySingleton<BaseOutageRepository>(sl.call<TripRepositoryImpl>)
    ..registerLazySingleton<BaseCaptainRepository>(
      () => CaptainRepositoryImpl(feed: sl(), simulator: CaptainSimulator()),
    );

  // Data sources
  sl
    ..registerLazySingleton<BaseOsrmDataSource>(() => OsrmDataSource(sl()))
    ..registerLazySingleton<BaseBundledDataSource>(
      () => BundledDataSource(rootBundle),
    );
  _registerFeed(trackingSource ?? AppConfig.trackingSource);
}

/// Picks where the captain's position comes from. Nothing above the data
/// sources can tell the difference.
void _registerFeed(TrackingSource source) {
  switch (source) {
    case TrackingSource.firebase:
      final options = DefaultFirebaseOptions.currentPlatform;
      for (final _FeedUser(:name) in _FeedUser.values) {
        sl.registerLazySingleton(
          () => FirebaseConnection(name: name, options: options),
          instanceName: name,
        );
      }
      sl
        ..registerLazySingleton<BaseRiderDataSource>(
          () => FirebaseRiderDataSource(_connectionOf(_FeedUser.rider)),
        )
        ..registerLazySingleton<BaseCaptainDataSource>(
          () => FirebaseCaptainDataSource(_connectionOf(_FeedUser.captain)),
        );
    case TrackingSource.local:
      sl
        ..registerLazySingleton(LocalTripDataSource.new)
        ..registerLazySingleton<BaseRiderDataSource>(
          sl.call<LocalTripDataSource>,
        )
        ..registerLazySingleton<BaseCaptainDataSource>(
          sl.call<LocalTripDataSource>,
        );
  }
}

FirebaseConnection _connectionOf(_FeedUser user) => sl(instanceName: user.name);

/// Signs both users in while the rider is still choosing the places.
///
/// Only the first run of the app has to create them, and that takes a few
/// seconds the rider would otherwise spend looking at the start button. A
/// failure is not shown: the start of the trip tries again, and reports it.
Future<void> prepareLiveFeed() async {
  final isOnFirebase = sl.isRegistered<FirebaseConnection>(
    instanceName: _FeedUser.rider.name,
  );
  if (!isOnFirebase) return;
  try {
    await Future.wait([
      for (final user in _FeedUser.values) _connectionOf(user).open(),
    ]);
  } on Exception catch (error) {
    AppLogger.warning('The early sign-in failed', error: error);
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/errors/app_message.dart';
import 'package:masar/core/errors/exceptions.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/modules/ride_module/data/datasources/base_osrm_data_source.dart';
import 'package:masar/modules/ride_module/data/datasources/bundled_data_source.dart';
import 'package:masar/modules/ride_module/data/models/ride_route_model.dart';
import 'package:masar/modules/ride_module/data/models/road_point_model.dart';
import 'package:masar/modules/ride_module/data/repository/route_repository_impl.dart';

import '../../../../helpers/ride_fixtures.dart';

class _FakeOsrm implements BaseOsrmDataSource {
  Object? error;
  int routeRequests = 0;
  List<GeoPoint> points = cornerPath.points;

  @override
  Future<RideRouteModel> getRoute({
    required GeoPoint from,
    required GeoPoint to,
  }) async {
    routeRequests++;
    if (error case final error?) throw error;
    return RideRouteModel(
      points: points,
      distanceMeters: points.toSet().length < 2 ? 0 : 2000,
      durationSeconds: 600,
      streetLengths: const {},
    );
  }

  @override
  Future<List<RoadPointModel>> getNearestRoads(GeoPoint point) =>
      throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const otherPlace = GeoPoint(latitude: 24.7748, longitude: 46.7381);
  const serverDown = ServerException(
    AppMessage(AppTranslationKeys.errorRouteUnavailable),
  );

  late _FakeOsrm osrm;
  late RouteRepositoryImpl repository;

  setUp(() {
    osrm = _FakeOsrm();
    repository = RouteRepositoryImpl(
      osrm: osrm,
      bundled: BundledDataSource(rootBundle),
    );
  });

  test('asks the server once for the same pair', () async {
    final first = await repository.getRoute(from: kingdomTower, to: otherPlace);
    final again = await repository.getRoute(from: kingdomTower, to: otherPlace);

    expect(first.right, again.right);
    expect(osrm.routeRequests, 1);
  });

  group('when the server is down', () {
    setUp(() => osrm.error = serverDown);

    test('the demo trip still works, from the saved route', () async {
      final result = await repository.getRoute(
        from: kingdomTower,
        to: nationalMuseum,
      );

      expect(result.right.mainStreet, 'شارع العليا');
      expect(result.right.distanceMeters, closeTo(8700, 50));
    });

    test('any other trip is a failure the rider can retry', () async {
      final result = await repository.getRoute(
        from: kingdomTower,
        to: otherPlace,
      );
      expect(result.left, ServerFailure(serverDown.message));

      osrm.error = null;
      final retried = await repository.getRoute(
        from: kingdomTower,
        to: otherPlace,
      );
      expect(retried.isRight, isTrue);
    });

    test('the saved route is not remembered as the server\'s', () async {
      await repository.getRoute(from: kingdomTower, to: nationalMuseum);
      osrm.error = null;
      final result = await repository.getRoute(
        from: kingdomTower,
        to: nationalMuseum,
      );

      expect(result.right.path, cornerPath);
    });
  });

  test('a route with nothing to drive is "no route"', () async {
    osrm.points = const [otherPlace, otherPlace];

    final result = await repository.getRoute(from: otherPlace, to: otherPlace);

    expect(result.left.message.key, AppTranslationKeys.errorNoRoute);
  });

  test('a malformed answer is a failure, not a crash', () async {
    osrm.error = const FormatException('not json');

    final result = await repository.getRoute(
      from: kingdomTower,
      to: otherPlace,
    );

    expect(result.left, const UnexpectedFailure());
  });
}

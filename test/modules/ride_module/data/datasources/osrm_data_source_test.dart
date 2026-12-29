import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/errors/exceptions.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/modules/ride_module/data/datasources/osrm_data_source.dart';

import '../../../../helpers/ride_fixtures.dart';
import '../../../../helpers/stub_http_adapter.dart';

void main() {
  late StubHttpAdapter server;
  late OsrmDataSource dataSource;

  setUp(() {
    server = StubHttpAdapter((_) => const StubResponse('{}'));
    dataSource = OsrmDataSource(
      Dio(BaseOptions(baseUrl: 'https://routing.test/'))
        ..httpClientAdapter = server,
    );
  });

  group('nearest', () {
    const answer = '''
      {"code": "Ok", "waypoints": [
        {"name": "", "location": [46.6742, 24.7116], "distance": 33.1},
        {"name": "شارع العليا", "location": [46.6751, 24.7112], "distance": 71}
      ]}''';

    test('sends longitude first and asks for three roads', () async {
      server.answer = (_) => const StubResponse(answer);

      await dataSource.getNearestRoads(kingdomTower);

      final uri = server.requests.single.uri;
      expect(uri.path, '/nearest/v1/driving/46.67440,24.71140');
      expect(uri.queryParameters, {'number': '3'});
    });

    test('reads longitude first and treats an empty name as none', () async {
      server.answer = (_) => const StubResponse(answer);

      final roads = await dataSource.getNearestRoads(kingdomTower);
      final [unnamed, named] = [for (final road in roads) road.toEntity()];

      expect(
        unnamed.point,
        const GeoPoint(latitude: 24.7116, longitude: 46.6742),
      );
      expect(unnamed.streetName, isNull);
      expect(named.streetName, 'شارع العليا');
    });
  });

  group('route', () {
    const answer = '''
      {"code": "Ok", "routes": [{
        "distance": 1500.4, "duration": 120.5,
        "geometry": {"coordinates": [[46.70, 24.70], [46.71, 24.70]]},
        "legs": [{"steps": [
          {"name": "", "distance": 900},
          {"name": "شارع العليا", "distance": 250},
          {"name": "طريق الملك فهد", "distance": 300},
          {"name": "شارع العليا", "distance": 200}
        ]}]
      }]}''';

    test('asks for the full line and the street names', () async {
      server.answer = (_) => const StubResponse(answer);

      await dataSource.getRoute(from: kingdomTower, to: nationalMuseum);

      final uri = server.requests.single.uri;
      expect(uri.path, '/route/v1/driving/46.67440,24.71140;46.71070,24.64730');
      expect(uri.queryParameters, {
        'overview': 'full',
        'geometries': 'geojson',
        'steps': 'true',
      });
    });

    test('keeps the server\'s distance, time and line', () async {
      server.answer = (_) => const StubResponse(answer);

      final model = await dataSource.getRoute(
        from: kingdomTower,
        to: nationalMuseum,
      );
      final route = model.toEntity();

      expect(route.distanceMeters, 1500.4);
      expect(route.duration, const Duration(seconds: 120, milliseconds: 500));
      expect(route.path.end, const GeoPoint(latitude: 24.70, longitude: 46.71));
    });

    test('names the street with the longest total, not longest step', () async {
      server.answer = (_) => const StubResponse(answer);

      final model = await dataSource.getRoute(
        from: kingdomTower,
        to: nationalMuseum,
      );

      expect(model.toEntity().mainStreet, 'شارع العليا');
    });

    test('"no road goes there" has its own message', () {
      server.answer = (_) =>
          const StubResponse('{"code": "NoRoute"}', status: 400);

      expect(
        dataSource.getRoute(from: kingdomTower, to: nationalMuseum),
        throwsA(
          isA<ServerException>().having(
            (exception) => exception.message.key,
            'message',
            AppTranslationKeys.errorNoRoute,
          ),
        ),
      );
    });

    test('a failing server is an app exception, not a Dio one', () {
      server.answer = (_) => const StubResponse('{}', status: 502);

      expect(
        dataSource.getRoute(from: kingdomTower, to: nationalMuseum),
        throwsA(isA<ServerException>()),
      );
    });
  });
}

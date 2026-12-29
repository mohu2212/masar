import 'package:either_dart/either.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/core/geo/geo_point.dart';
import 'package:masar/modules/ride_module/domain/entities/landmark_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/place_entity.dart';
import 'package:masar/modules/ride_module/domain/entities/road_point_entity.dart';
import 'package:masar/modules/ride_module/domain/repository/base_place_repository.dart';
import 'package:masar/modules/ride_module/domain/usecases/describe_point.dart';

class _FakePlaces implements BasePlaceRepository {
  Either<Failure, List<RoadPointEntity>> roads = const Left(NetworkFailure());
  Either<Failure, List<LandmarkEntity>> landmarks = const Right([]);

  @override
  Future<Either<Failure, List<RoadPointEntity>>> getNearestRoads(
    GeoPoint point,
  ) async => roads;

  @override
  Future<Either<Failure, List<LandmarkEntity>>> getLandmarks() async =>
      landmarks;
}

void main() {
  const point = GeoPoint(latitude: 24.70, longitude: 46.70);
  const road = GeoPoint(latitude: 24.7001, longitude: 46.70);

  /// About [meters] north of [point].
  LandmarkEntity landmark(
    String name, {
    double meters = 0,
    double radius = 100,
  }) {
    return LandmarkEntity(
      name: name,
      area: 'حي $name',
      point: GeoPoint(latitude: 24.70 + meters / 111195, longitude: 46.70),
      radiusMeters: radius,
    );
  }

  late _FakePlaces places;
  late DescribePoint describePoint;

  setUp(() {
    places = _FakePlaces();
    describePoint = DescribePoint(places);
  });

  test('a landmark around the point wins over the street', () async {
    places
      ..roads = const Right([RoadPointEntity(point: road, streetName: 'شارع')])
      ..landmarks = Right([landmark('البرج', meters: 80)]);

    final place = await describePoint(point);

    expect(place.match, PlaceMatch.landmark);
    expect(place.name, 'البرج');
    expect(place.area, 'حي البرج');
    expect(place.point, point);
    expect(place.roadPoint, road);
  });

  test('inside two sites, the one it is deeper in wins', () async {
    places.landmarks = Right([
      landmark('الجامعة', meters: 900, radius: 1000),
      landmark('المكتبة', meters: 20, radius: 60),
    ]);

    expect((await describePoint(point)).name, 'المكتبة');
  });

  test('takes the first road that has a name, stops on the closest', () async {
    places.roads = const Right([
      RoadPointEntity(point: road),
      RoadPointEntity(
        point: GeoPoint(latitude: 24.701, longitude: 46.70),
        streetName: 'شارع التحلية',
      ),
    ]);

    final place = await describePoint(point);

    expect(place.match, PlaceMatch.street);
    expect(place.name, 'شارع التحلية');
    expect(place.roadPoint, road);
  });

  test('without a street name, falls back to a landmark close by', () async {
    places
      ..roads = const Right([RoadPointEntity(point: road)])
      ..landmarks = Right([
        landmark('البعيد', meters: 1000),
        landmark('القريب', meters: 700),
      ]);

    final place = await describePoint(point);

    expect(place.match, PlaceMatch.nearLandmark);
    expect(place.name, 'القريب');
  });

  test('a landmark over a kilometer away is not "near"', () async {
    places.landmarks = Right([landmark('البعيد', meters: 1200)]);

    expect((await describePoint(point)).match, PlaceMatch.unnamed);
  });

  test('without a network the point is still usable', () async {
    places.landmarks = const Left(UnexpectedFailure());

    final place = await describePoint(point);

    expect(place.match, PlaceMatch.unnamed);
    expect(place.name, isNull);
    expect(place.roadPoint, point);
  });
}

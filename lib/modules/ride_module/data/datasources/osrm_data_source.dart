import 'package:dio/dio.dart';

import '../../../../core/constants/app_translation_keys.dart';
import '../../../../core/data/remote/api_constance.dart';
import '../../../../core/data/remote/dio_error_mapper.dart';
import '../../../../core/errors/app_message.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/geo/geo_point.dart';
import '../models/osrm_coordinate.dart';
import '../models/ride_route_model.dart';
import '../models/road_point_model.dart';
import 'base_osrm_data_source.dart';

class OsrmDataSource implements BaseOsrmDataSource {
  OsrmDataSource(this._dio);

  final Dio _dio;

  /// Many Riyadh roads have no name, so one answer is rarely enough.
  static const _roadsToAsk = 3;

  /// A name is nice to have. The rider should not wait long for it.
  static const _nearestTimeout = Duration(seconds: 4);

  static const _noRouteCodes = {'NoRoute', 'NoSegment'};

  CancelToken? _nearestToken;
  CancelToken? _routeToken;

  @override
  Future<List<RoadPointModel>> getNearestRoads(GeoPoint point) async {
    _nearestToken?.cancel();
    final token = _nearestToken = CancelToken();
    final json =
        await _get(
          ApiConstance.nearest(OsrmCoordinate.format(point)),
          query: const {'number': _roadsToAsk},
          cancelToken: token,
        ).timeout(
          _nearestTimeout,
          onTimeout: () {
            token.cancel();
            throw const NetworkException(
              AppMessage(AppTranslationKeys.errorTimeout),
            );
          },
        );
    return [
      for (final waypoint in json['waypoints'] as List<dynamic>)
        RoadPointModel.fromJson(waypoint as Map<String, dynamic>),
    ];
  }

  @override
  Future<RideRouteModel> getRoute({
    required GeoPoint from,
    required GeoPoint to,
  }) async {
    _routeToken?.cancel();
    final token = _routeToken = CancelToken();
    final json = await _get(
      ApiConstance.route(
        '${OsrmCoordinate.format(from)};${OsrmCoordinate.format(to)}',
      ),
      query: const {
        'overview': 'full',
        'geometries': 'geojson',
        // Steps carry the street names.
        'steps': true,
      },
      cancelToken: token,
    );
    return RideRouteModel.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    required Map<String, Object> query,
    required CancelToken cancelToken,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
        cancelToken: cancelToken,
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      // OSRM answers 400 both for a bad request and for "no road goes there".
      // Only the second one is something the rider can fix.
      final body = error.response?.data;
      if (body is Map && _noRouteCodes.contains(body['code'])) {
        throw const ServerException(
          AppMessage(AppTranslationKeys.errorNoRoute),
        );
      }
      throw DioErrorMapper.map(error);
    }
  }
}

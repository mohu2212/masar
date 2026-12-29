import 'package:either_dart/either.dart';

import '../../../../core/constants/app_translation_keys.dart';
import '../../../../core/errors/app_message.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/safe_call.dart';
import '../../../../core/geo/geo_math.dart';
import '../../../../core/geo/geo_point.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/ride_route_entity.dart';
import '../../domain/repository/base_route_repository.dart';
import '../datasources/base_bundled_data_source.dart';
import '../datasources/base_osrm_data_source.dart';
import '../models/ride_route_model.dart';

class RouteRepositoryImpl implements BaseRouteRepository {
  RouteRepositoryImpl({required this._osrm, required this._bundled});

  final BaseOsrmDataSource _osrm;
  final BaseBundledDataSource _bundled;

  /// Routes already answered by the server, so going back and forth between
  /// steps costs it nothing.
  final _answered = <(GeoPoint, GeoPoint), RideRouteEntity>{};

  /// How far a chosen point may be from the saved route and still be the
  /// same trip.
  static const _sameTripMeters = 250.0;

  @override
  Future<Either<Failure, RideRouteEntity>> getRoute({
    required GeoPoint from,
    required GeoPoint to,
  }) {
    return safeCall(() async {
      if (_answered[(from, to)] case final route?) return route;
      try {
        final model = await _osrm.getRoute(from: from, to: to);
        return _answered[(from, to)] = _drivable(model);
      } on AppException catch (error) {
        final saved = await _savedRoute(from, to);
        if (saved == null) rethrow;
        AppLogger.warning('Using the saved demo route', error: error);
        return saved;
      }
    });
  }

  /// Two points can snap to the same spot of the same road. The server calls
  /// that a route, but there is nothing to drive.
  RideRouteEntity _drivable(RideRouteModel model) {
    if (model.points.length < 2 || model.distanceMeters < 1) {
      throw const ServerException(AppMessage(AppTranslationKeys.errorNoRoute));
    }
    return model.toEntity();
  }

  Future<RideRouteEntity?> _savedRoute(GeoPoint from, GeoPoint to) async {
    final saved = (await _bundled.getDemoRoute()).toEntity();
    final isSameTrip =
        distanceBetween(saved.path.start, from) < _sameTripMeters &&
        distanceBetween(saved.path.end, to) < _sameTripMeters;
    return isSameTrip ? saved : null;
  }
}

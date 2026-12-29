import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/constants/app_assets.dart';
import '../models/landmark_model.dart';
import '../models/ride_route_model.dart';
import 'base_bundled_data_source.dart';

class BundledDataSource implements BaseBundledDataSource {
  const BundledDataSource(this._assets);

  final AssetBundle _assets;

  @override
  Future<List<LandmarkModel>> getLandmarks() async {
    final json = jsonDecode(await _assets.loadString(AppAssets.landmarks));
    return [
      for (final landmark in json as List<dynamic>)
        LandmarkModel.fromJson(landmark as Map<String, dynamic>),
    ];
  }

  @override
  Future<RideRouteModel> getDemoRoute() async {
    final json = jsonDecode(await _assets.loadString(AppAssets.demoRoute));
    return RideRouteModel.fromJson(json as Map<String, dynamic>);
  }
}

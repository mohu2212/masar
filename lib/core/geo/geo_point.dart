import 'package:equatable/equatable.dart';

/// A position on the globe, independent of any map or routing provider.
///
/// The fields are named because providers disagree on the order: OSRM speaks
/// longitude first, Google Maps latitude first.
class GeoPoint extends Equatable {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

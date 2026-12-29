import 'package:equatable/equatable.dart';

import 'saudi_plate_entity.dart';

/// The driver of the trip and the car to look for.
class CaptainEntity extends Equatable {
  const CaptainEntity({
    required this.name,
    required this.rating,
    required this.carModel,
    required this.carColor,
    required this.plate,
  });

  final String name;
  final double rating;
  final String carModel;
  final String carColor;
  final SaudiPlateEntity plate;

  @override
  List<Object?> get props => [name, rating, carModel, carColor, plate];
}

import '../../domain/entities/captain_entity.dart';
import '../../domain/entities/saudi_plate_entity.dart';

/// The captain of every trip: this app has no captains to match with.
const demoCaptain = CaptainEntity(
  name: 'فهد العتيبي',
  rating: 4.9,
  carModel: 'تويوتا كامري',
  carColor: 'أبيض',
  plate: SaudiPlateEntity(
    letters: [PlateLetter.alef, PlateLetter.ba, PlateLetter.hah],
    digits: '1234',
  ),
);

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../domain/entities/place_entity.dart';
import '../../../extensions/place_extensions.dart';
import 'split_line.dart';

/// What is written under the two ends of the road.
class TripEnds extends StatelessWidget {
  /// The pickup and the district it is in. There is no other end yet.
  const TripEnds.pickup({required this.pickup, super.key})
    : destination = null,
      _hasDestination = false;

  const TripEnds.trip({
    required this.pickup,
    required this.destination,
    super.key,
  }) : _hasDestination = true;

  /// Null while the place under the pin is being looked up.
  final PlaceEntity? pickup;
  final PlaceEntity? destination;

  final bool _hasDestination;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final area = pickup?.localizedArea(context);
    if (!_hasDestination) {
      return SplitLine(
        start: _PlaceName(pickup),
        end: area == null ? null : Text(area, style: tokens.text.placeDetail),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.space.md,
      children: [
        Expanded(child: _PlaceName(pickup)),
        Expanded(child: _PlaceName(destination, textAlign: TextAlign.end)),
      ],
    );
  }
}

class _PlaceName extends StatelessWidget {
  const _PlaceName(this.place, {this.textAlign = TextAlign.start});

  final PlaceEntity? place;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final styles = context.tokens.text;
    final place = this.place;
    return Text(
      place?.localizedName(context) ??
          context.tr(AppTranslationKeys.placeSearching),
      style: place == null ? styles.placeDetail : styles.place,
      textAlign: textAlign,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

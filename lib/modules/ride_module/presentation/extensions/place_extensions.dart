import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/constants/app_translation_keys.dart';
import '../../domain/entities/place_entity.dart';

/// A place in words. Resolved while building, so no text is kept in a state.
extension PlaceExtensions on PlaceEntity {
  String localizedName(BuildContext context) => switch (match) {
    PlaceMatch.landmark || PlaceMatch.street => name ?? '',
    PlaceMatch.nearLandmark => context.tr(
      AppTranslationKeys.placeNear,
      namedArgs: {'name': name ?? ''},
    ),
    PlaceMatch.unnamed => context.tr(AppTranslationKeys.placeUnnamed),
  };

  /// The district and the city, or the city alone.
  String localizedArea(BuildContext context) {
    final area = this.area;
    return area == null
        ? context.tr(AppTranslationKeys.placeCity)
        : context.tr(
            AppTranslationKeys.placeAreaInCity,
            namedArgs: {'area': area},
          );
  }
}

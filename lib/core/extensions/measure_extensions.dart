import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../constants/app_translation_keys.dart';
import '../utils/formatters.dart';

/// Measurements as whole phrases, with the right Arabic plural.
extension MeasureExtensions on BuildContext {
  String distanceText(double meters) {
    final (:value, :unitKey) = Formatters.distance(meters);
    return this.tr(
      AppTranslationKeys.measure,
      namedArgs: {'value': value, 'unit': this.tr(unitKey)},
    );
  }

  String minutesText(int minutes) =>
      this.plural(AppTranslationKeys.durationMinutes, minutes);

  /// Seconds up to a minute, then whole minutes.
  String ageText(Duration age) {
    return age.inMinutes < 1
        ? this.plural(AppTranslationKeys.durationSeconds, age.inSeconds)
        : minutesText(age.inMinutes);
  }

  String clockText(DateTime time) {
    final (time: clock, :periodKey) = Formatters.clock(time);
    return this.tr(periodKey, namedArgs: {'time': clock});
  }
}

import '../constants/app_translation_keys.dart';

/// A number and the key of its unit, apart because the design styles them
/// apart.
typedef Measurement = ({String value, String unitKey});

/// Numbers as the app shows them: Western digits, twelve-hour time.
abstract final class Formatters {
  /// `8.7` km, or `850` m on the last stretch.
  static Measurement distance(double meters) {
    // Steps of ten: finer ones only make the number flicker.
    final rounded = (meters / 10).round() * 10;
    if (rounded < 1000) {
      return (value: '$rounded', unitKey: AppTranslationKeys.meterUnit);
    }
    // Always one decimal: a live number that loses a digit makes its unit jump.
    return (
      value: (rounded / 1000).toStringAsFixed(1),
      unitKey: AppTranslationKeys.kilometerUnit,
    );
  }

  /// `4:32` and the key for morning or evening.
  static ({String time, String periodKey}) clock(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = '${time.minute}'.padLeft(2, '0');
    return (
      time: '$hour:$minute',
      periodKey: time.hour < 12
          ? AppTranslationKeys.clockAm
          : AppTranslationKeys.clockPm,
    );
  }
}

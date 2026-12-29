import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/utils/formatters.dart';

void main() {
  group('distance', () {
    const kilometer = AppTranslationKeys.kilometerUnit;
    const meter = AppTranslationKeys.meterUnit;
    const cases = [
      (8680.3, (value: '8.7', unitKey: kilometer)),
      (2000.0, (value: '2.0', unitKey: kilometer)),
      (1000.0, (value: '1.0', unitKey: kilometer)),
      // Rounds up into the next unit instead of showing 1000 m.
      (996.0, (value: '1.0', unitKey: kilometer)),
      (994.0, (value: '990', unitKey: meter)),
      (47.0, (value: '50', unitKey: meter)),
      (3.0, (value: '0', unitKey: meter)),
    ];

    for (final (meters, expected) in cases) {
      test('$meters m is ${expected.value}', () {
        expect(Formatters.distance(meters), expected);
      });
    }
  });

  group('clock', () {
    const am = AppTranslationKeys.clockAm;
    const pm = AppTranslationKeys.clockPm;
    const cases = [
      (0, 5, (time: '12:05', periodKey: am)),
      (9, 30, (time: '9:30', periodKey: am)),
      (12, 0, (time: '12:00', periodKey: pm)),
      (16, 32, (time: '4:32', periodKey: pm)),
      (23, 59, (time: '11:59', periodKey: pm)),
    ];

    for (final (hour, minute, expected) in cases) {
      test('$hour:$minute is ${expected.time}', () {
        final time = DateTime(2026, 12, 28, hour, minute);

        expect(Formatters.clock(time), expected);
      });
    }
  });
}

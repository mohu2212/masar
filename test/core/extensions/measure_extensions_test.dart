import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/extensions/measure_extensions.dart';
import 'package:masar/core/localization/app_localization.dart';

/// Checks the phrases against the text file the app ships.
void main() {
  Future<BuildContext> open(WidgetTester tester) async {
    rootBundle.clear();
    late BuildContext context;
    await tester.pumpWidget(
      AppLocalization(
        child: Builder(
          builder: (inner) => Localizations(
            locale: const Locale('ar'),
            delegates: AppLocalization.delegatesOf(inner),
            child: Builder(
              builder: (inner) {
                context = inner;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return context;
  }

  testWidgets('minutes take the right Arabic plural', (tester) async {
    final context = await open(tester);

    expect(
      {
        for (final minutes in [1, 2, 3, 10, 11, 25, 100])
          minutes: context.minutesText(minutes),
      },
      {
        1: 'دقيقة',
        2: 'دقيقتين',
        3: '3 دقائق',
        10: '10 دقائق',
        11: '11 دقيقة',
        25: '25 دقيقة',
        100: '100 دقيقة',
      },
    );
  });

  testWidgets('an age is in seconds, then in minutes', (tester) async {
    final context = await open(tester);

    expect(
      {
        for (final seconds in [0, 1, 2, 7, 59, 60, 119, 180])
          seconds: context.ageText(Duration(seconds: seconds)),
      },
      {
        0: 'لحظات',
        1: 'ثانية',
        2: 'ثانيتين',
        7: '7 ثوانٍ',
        59: '59 ثانية',
        60: 'دقيقة',
        119: 'دقيقة',
        180: '3 دقائق',
      },
    );
  });

  testWidgets('distance and time carry their units', (tester) async {
    final context = await open(tester);

    expect(context.distanceText(8680), '8.7 كم');
    expect(context.distanceText(850), '850 م');
    expect(context.clockText(DateTime(2026, 12, 28, 16, 32)), '4:32 م');
    expect(context.clockText(DateTime(2026, 12, 28, 8, 5)), '8:05 ص');
  });
}

import 'dart:ui' show BoxHeightStyle;

import 'package:either_dart/either.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/constants/app_translation_keys.dart';
import 'package:masar/core/errors/app_message.dart';
import 'package:masar/core/errors/failures.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/ride_card.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/ticket.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/trip_metrics.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/trip_scene.dart';

import '../../../../../../helpers/ride_fixtures.dart';
import '../../../../../../helpers/ride_robot.dart';

void main() {
  /// Goes through every state of the card, and calls [check] in each one.
  Future<void> visitEveryState(
    RideRobot ride,
    Future<void> Function(String title) check,
  ) async {
    Future<void> expectTitle(String title) async {
      expect(find.text(title), findsOne);
      await check(title);
    }

    await expectTitle('من وين نبدأ؟');
    await ride.tap('تأكيد موقع الانطلاق');
    await expectTitle('وين وجهتك؟');

    ride.routes
      ..delay = const Duration(seconds: 3)
      ..result = const Left(
        ServerFailure(AppMessage(AppTranslationKeys.errorRouteUnavailable)),
      );
    await ride.tap('تأكيد الوجهة');
    await expectTitle('نجهّز مسارك');
    await ride.wait(const Duration(seconds: 3));
    await expectTitle('ما قدرنا نجهّز المسار');

    ride.routes
      ..delay = Duration.zero
      ..result = Right(cornerRoute);
    await ride.tap('إعادة المحاولة');
    await expectTitle('مشوارك جاهز');

    ride.trips.startResult = const Left(NetworkFailure());
    await ride.tap('ابدأ المشوار');
    await expectTitle('ما قدرنا نبدأ المشوار');

    ride.trips.startResult = const Right(null);
    await ride.tap('إعادة المحاولة');
    await ride.report(0.4);
    await expectTitle('في الطريق إلى وجهتك');

    ride.trips.setConnected(false);
    await ride.wait(const Duration(seconds: 1));
    await expectTitle('الاتصال منقطع');

    await ride.arrive();
    await expectTitle('الحمد لله على السلامة');
    await ride.tap('إنهاء المشوار');
  }

  /// Every text of the card is all there, and no line ends inside a word.
  Future<void> expectWholeWords(WidgetTester tester, String title) async {
    final texts = tester.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.byType(RideCard),
        matching: find.byType(RichText),
      ),
    );
    for (final paragraph in texts) {
      final text = paragraph.text.toPlainText();
      expect(paragraph.didExceedMaxLines, isFalse, reason: '$title: $text');
      for (final word in RegExp(r'\S+').allMatches(text)) {
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
          boxHeightStyle: BoxHeightStyle.max,
        );
        expect(
          {for (final box in boxes) box.top.round()},
          hasLength(1),
          reason: '$title: ${word[0]}',
        );
      }
    }
  }

  group('every state fits', () {
    const phones = {
      'the phone of the design': RideRobot.phone,
      'a small phone': Size(320, 568),
    };
    for (final MapEntry(key: name, value: size) in phones.entries) {
      for (final textScale in [1.0, 2.0]) {
        // A row that does not fit fails the test by itself.
        testWidgets('$name, text at $textScale', (tester) async {
          final ride = RideRobot(tester);
          await ride.open(size: size, textScale: textScale);

          await visitEveryState(
            ride,
            (title) => expectWholeWords(tester, title),
          );
        });
      }
    }
  });

  testWidgets('every state can be used with a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    final ride = RideRobot(tester);
    await ride.open();

    await visitEveryState(ride, (title) async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });

    semantics.dispose();
  });

  testWidgets('numbers and pictures have words for a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final ride = RideRobot(tester);
    await ride.open();
    await ride.startTrip();
    await ride.report(0.4);

    for (final label in [
      'لوحة السيارة أ ب ح 1234',
      'قطعنا 40% من المشوار',
      'خريطة الرياض',
      RegExp('تقييم الكابتن 4.9'),
      RegExp('وقت الوصول المتوقع\n6\nدقائق'),
    ]) {
      expect(find.bySemanticsLabel(label), findsOne, reason: '$label');
    }

    semantics.dispose();
  });

  testWidgets('the card is not built while the car moves', (tester) async {
    final ride = RideRobot(tester);
    await ride.open();
    await ride.startTrip();
    await ride.report(0.2);

    final builds = <Type, int>{};
    debugOnRebuildDirtyWidget = (element, _) {
      final type = element.widget.runtimeType;
      builds[type] = (builds[type] ?? 0) + 1;
    };
    final updates = ride.map.markerUpdates;
    ride.trips.report(reportAt(0.24, sequence: 100));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    debugOnRebuildDirtyWidget = null;

    expect(ride.map.markerUpdates - updates, greaterThan(20));
    expect(builds[RideCard], isNull);
    expect(builds[Ticket], isNull);
    // Once for the update itself, not for the movement after it.
    expect(builds[TripMetrics], 1);
    expect(builds[TripScene], 1);
  });

  testWidgets('nothing moves when the route arrives', (tester) async {
    final ride = RideRobot(tester);
    await ride.open();
    ride.routes.delay = const Duration(seconds: 3);
    await ride.chooseTrip();
    expect(find.text('نجهّز مسارك'), findsOne);
    final card = tester.getRect(find.byType(RideCard));
    final road = tester.getRect(find.byType(TripScene));

    await ride.wait(const Duration(seconds: 3));

    expect(find.text('مشوارك جاهز'), findsOne);
    expect(tester.getRect(find.byType(RideCard)), card);
    expect(tester.getRect(find.byType(TripScene)), road);
  });

  testWidgets('only the upper edge of the card moves', (tester) async {
    final ride = RideRobot(tester);
    await ride.open();
    await ride.tap('تأكيد موقع الانطلاق');
    final roads = find.byType(TripScene);
    final road = tester.getRect(roads);

    /// Looks at the card in the middle of a change, and lets it finish.
    Future<void> expectStill(String title) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        for (var i = 0; i < roads.evaluate().length; i++) {
          expect(tester.getRect(roads.at(i)), road, reason: title);
        }
      }
      await ride.wait(const Duration(seconds: 1));
      expect(find.text(title), findsOne);
    }

    await tester.tap(find.text('تأكيد الوجهة'));
    await expectStill('مشوارك جاهز');
    await tester.tap(find.text('ابدأ المشوار'));
    await expectStill('في الطريق إلى وجهتك');
    await ride.report(0.4);
    ride.trips.setConnected(false);
    await expectStill('الاتصال منقطع');
    ride.trips.report(reportAt(0.6, sequence: 100));
    await expectStill('في الطريق إلى وجهتك');
  });

  testWidgets('a road without a name is not named', (tester) async {
    final ride = RideRobot(tester);
    ride.routes.result = Right(cornerRouteLasting(const Duration(minutes: 3)));
    await ride.open();
    await ride.chooseTrip();

    expect(find.text('مدة المشوار'), findsOne);
    expect(find.textContaining('عبر'), findsNothing);
  });

  group('the captain has room', () {
    for (final width in [320.0, 360.0, 375.0, 393.0]) {
      testWidgets('on a phone $width wide', (tester) async {
        final ride = RideRobot(tester);
        await ride.open(size: Size(width, 800));
        await ride.startTrip();

        // The name, and the rating next to it, on one line.
        final name = tester.getRect(find.text('فهد العتيبي'));
        final rating = tester.getRect(find.text('4.9'));
        expect(rating.center.dy, moreOrLessEquals(name.center.dy, epsilon: 2));
        expect(rating.right, lessThan(name.left));
      });
    }
  });

  testWidgets('the plate is laid out like a real one', (tester) async {
    final ride = RideRobot(tester);
    await ride.open();
    await ride.startTrip();

    Offset at(String text) => tester.getCenter(find.text(text));

    // Digits, letters, country, from the left. Arabic above Latin.
    expect(at('١٢٣٤').dx, lessThan(at('ح').dx));
    expect(at('أ').dx, lessThan(at('K').dx));
    expect(at('١٢٣٤').dy, lessThan(at('1234').dy));
    // Arabic starts on the right, and each Latin letter is under its own.
    expect(at('ح').dx, lessThan(at('ب').dx));
    expect(at('ب').dx, lessThan(at('أ').dx));
    expect(at('J').dx, at('ح').dx);
    expect(at('B').dx, at('ب').dx);
  });
}

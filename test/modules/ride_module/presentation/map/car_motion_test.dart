import 'package:flutter_test/flutter_test.dart';
import 'package:masar/core/geo/geo_math.dart';
import 'package:masar/modules/ride_module/presentation/map/car_motion.dart';
import 'package:masar/modules/ride_module/presentation/map/car_pose.dart';

import '../../../../helpers/ride_fixtures.dart';

void main() {
  const frame = Duration(milliseconds: 16);
  final length = cornerPath.length;

  CarMotion create(WidgetTester tester) {
    final motion = CarMotion(vsync: tester);
    addTearDown(motion.dispose);
    return motion;
  }

  /// Every pose the car is drawn in during [time].
  Future<List<CarPose>> watch(
    WidgetTester tester,
    CarMotion motion,
    Duration time,
  ) async {
    final poses = <CarPose>[];
    void record() => poses.add(motion.pose.value!);
    motion.pose.addListener(record);
    // The first frame of a ticker only tells it the time.
    await tester.pump();
    for (var passed = Duration.zero; passed < time; passed += frame) {
      await tester.pump(frame);
    }
    motion.pose.removeListener(record);
    return poses;
  }

  /// The longest step between two poses in a row, in meters.
  double longestStep(double from, List<CarPose> poses) {
    var longest = 0.0;
    var last = from;
    for (final pose in poses) {
      final step = pose.distance - last;
      if (step > longest) longest = step;
      last = pose.distance;
    }
    return longest;
  }

  testWidgets('the first update puts the car on the road at once', (
    tester,
  ) async {
    final motion = create(tester);
    expect(motion.pose.value, isNull);

    motion.driveTo(length * 0.25, path: cornerPath);

    final pose = motion.pose.value!;
    expect(pose.distance, length * 0.25);
    expect(pose.heading, closeTo(180, 1), reason: 'the road goes south');
  });

  testWidgets('it glides from one update to the next', (tester) async {
    final motion = create(tester)
      ..driveTo(400, path: cornerPath)
      ..driveTo(500, path: cornerPath);

    final poses = await watch(tester, motion, CarMotion.glideTime);

    expect(poses.length, greaterThan(25), reason: 'about 30 poses a second');
    expect(poses.last.distance, closeTo(500, 0.5));
    // An even speed: no step is much longer than the average one.
    expect(longestStep(400, poses), lessThan(100 / poses.length * 2));
  });

  testWidgets('it goes through the corner, not across it', (tester) async {
    final corner = cornerPath.points[1];
    final motion = create(tester)
      ..driveTo(length / 2 - 200, path: cornerPath)
      ..driveTo(length / 2 + 200, path: cornerPath);

    final poses = await watch(tester, motion, const Duration(seconds: 2));

    // A straight line between the two updates misses the corner by 140 m.
    final closest = poses
        .map((pose) => distanceBetween(pose.point, corner))
        .reduce((a, b) => a < b ? a : b);
    expect(closest, lessThan(20));
    // From south to east, the short way round.
    for (final pose in poses) {
      expect(pose.heading, inInclusiveRange(89, 181));
    }
    expect(poses.last.heading, closeTo(90, 1));
  });

  testWidgets('it stops where it is when the link is lost', (tester) async {
    final motion = create(tester)
      ..driveTo(400, path: cornerPath)
      ..driveTo(500, path: cornerPath);
    await watch(tester, motion, CarMotion.glideTime ~/ 2);
    final stoppedAt = motion.pose.value!.distance;

    motion.hold();

    expect(await watch(tester, motion, const Duration(seconds: 3)), isEmpty);
    expect(motion.pose.value!.distance, stoppedAt);
    expect(stoppedAt, inExclusiveRange(400, 500));
  });

  testWidgets('it catches up along the route in under two seconds', (
    tester,
  ) async {
    final motion = create(tester)
      ..driveTo(200, path: cornerPath)
      ..hold()
      ..driveTo(1400, path: cornerPath);
    expect(motion.pose.value!.distance, 200, reason: 'it does not jump');

    final poses = await watch(tester, motion, const Duration(seconds: 2));

    expect(poses.last.distance, closeTo(1400, 1));
    expect(
      longestStep(200, poses),
      lessThan(1200 / 10),
      reason: 'a fast drive, not a jump',
    );
    for (final pose in poses) {
      final onRoad = cornerPath.pointAt(pose.distance);
      expect(distanceBetween(pose.point, onRoad), lessThan(0.01));
    }
  });

  testWidgets('updates that arrive while it catches up are not lost', (
    tester,
  ) async {
    final motion = create(tester)
      ..driveTo(200, path: cornerPath)
      ..hold()
      ..driveTo(1000, path: cornerPath);
    final first = await watch(tester, motion, const Duration(seconds: 1));

    motion.driveTo(1100, path: cornerPath);
    final second = await watch(tester, motion, const Duration(seconds: 2));

    var last = 200.0;
    for (final pose in [...first, ...second]) {
      expect(pose.distance, greaterThanOrEqualTo(last), reason: 'no way back');
      last = pose.distance;
    }
    expect(last, closeTo(1100, 1));
  });

  testWidgets('it rests when there is nothing left to drive', (tester) async {
    final motion = create(tester)
      ..driveTo(400, path: cornerPath)
      ..driveTo(500, path: cornerPath);
    await watch(tester, motion, const Duration(seconds: 2));

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a new trip starts from its own first update', (tester) async {
    final motion = create(tester)..driveTo(1500, path: cornerPath);

    motion.clear();
    expect(motion.pose.value, isNull);

    motion.driveTo(0, path: cornerPath);
    expect(motion.pose.value!.distance, 0);
  });
}

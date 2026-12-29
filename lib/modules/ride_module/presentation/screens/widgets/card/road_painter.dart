import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../../../core/resources/tokens/app_dimensions.dart';
import 'trip_road.dart';

/// Draws the road from the pickup to the destination, in the direction the
/// text is read.
class RoadPainter extends CustomPainter {
  RoadPainter({
    required this.look,
    required this.sizes,
    required this.textDirection,
    required this.position,
    required this.carInset,
    required this.endInset,
    required this.isBroken,
    required this.step,
  }) : super(repaint: step);

  final RoadLook look;
  final AppSizes sizes;
  final TextDirection textDirection;

  /// How far the car is along the road, from 0 to 1.
  final double position;

  /// From the middle of the car at the end of its way to the edge.
  final double carInset;

  /// From the end of the road to the edge.
  final double endInset;
  final bool isBroken;

  /// How far the dashes have moved towards the next one, from 0 to 1.
  final Animation<double> step;

  @override
  void paint(Canvas canvas, Size size) {
    if (textDirection == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = sizes.roadWidth
      ..color = look.driven;
    final ground = sizes.sceneGround;
    final radius = sizes.roadStart / 2;
    canvas.drawCircle(
      Offset(radius, ground),
      radius - sizes.roadWidth / 2,
      pen,
    );

    final start = sizes.roadStart;
    final car = start + position * (size.width - carInset - start);
    final end = size.width - endInset;
    if (car > start) {
      canvas.drawLine(Offset(start, ground), Offset(car, ground), pen);
    }

    if (!isBroken) {
      _drawAhead(canvas, car, end, pen..color = look.ahead);
      return;
    }
    final middle = Offset((start + end) / 2, ground);
    final gap = sizes.roadBreak / 2;
    _drawCross(canvas, middle, pen);
    pen.color = look.ahead;
    _drawAhead(canvas, car, middle.dx - gap, pen);
    _drawAhead(canvas, middle.dx + gap, end, pen);
  }

  void _drawAhead(Canvas canvas, double from, double to, Paint pen) {
    final ground = sizes.sceneGround;
    if (look.dash >= sizes.roadStep) {
      canvas.drawLine(Offset(from, ground), Offset(to, ground), pen);
      return;
    }
    var dash = from + (step.value - 1) * sizes.roadStep;
    for (; dash < to; dash += sizes.roadStep) {
      final start = math.max(dash, from);
      final end = math.min(dash + look.dash, to);
      if (end > start) {
        canvas.drawLine(Offset(start, ground), Offset(end, ground), pen);
      }
    }
  }

  void _drawCross(Canvas canvas, Offset center, Paint pen) {
    final arm = sizes.roadCross / 2;
    canvas
      ..drawLine(center.translate(-arm, -arm), center.translate(arm, arm), pen)
      ..drawLine(center.translate(-arm, arm), center.translate(arm, -arm), pen);
  }

  @override
  bool shouldRepaint(RoadPainter old) =>
      look != old.look ||
      position != old.position ||
      carInset != old.carInset ||
      endInset != old.endInset ||
      isBroken != old.isBroken ||
      textDirection != old.textDirection;
}

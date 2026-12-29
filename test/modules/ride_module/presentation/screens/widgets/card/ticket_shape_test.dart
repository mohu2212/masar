import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masar/modules/ride_module/presentation/screens/widgets/card/ticket_shape.dart';

void main() {
  const rect = Rect.fromLTWH(10, 20, 200, 100);
  const upper = TicketShape.upper(notch: 8);
  const lower = TicketShape.lower(notch: 8);

  bool covers(TicketShape shape, Offset point) =>
      shape.getOuterPath(rect).contains(point);

  group('a hole on each side, where the two parts meet', () {
    test('of the upper part', () {
      expect(covers(upper, rect.bottomLeft + const Offset(5, -5)), isFalse);
      expect(covers(upper, rect.bottomRight + const Offset(-5, -5)), isFalse);
      // The hole is a quarter of a circle, not a square.
      expect(covers(upper, rect.bottomLeft + const Offset(7, -7)), isTrue);
      expect(covers(upper, rect.bottomRight + const Offset(-7, -7)), isTrue);
      expect(covers(upper, rect.bottomCenter + const Offset(0, -1)), isTrue);
    });

    test('of the lower part', () {
      expect(covers(lower, rect.topLeft + const Offset(5, 5)), isFalse);
      expect(covers(lower, rect.topRight + const Offset(-5, 5)), isFalse);
      expect(covers(lower, rect.topLeft + const Offset(7, 7)), isTrue);
      expect(covers(lower, rect.topRight + const Offset(-7, 7)), isTrue);
      expect(covers(lower, rect.topCenter + const Offset(0, 1)), isTrue);
    });
  });

  test('each part goes on outside the card, never into the other part', () {
    const beyond = Offset(0, 60);

    expect(covers(upper, rect.topCenter - beyond), isTrue);
    expect(covers(upper, rect.bottomCenter + const Offset(0, 1)), isFalse);
    expect(covers(lower, rect.bottomCenter + beyond), isTrue);
    expect(covers(lower, rect.topCenter - const Offset(0, 1)), isFalse);
  });
}

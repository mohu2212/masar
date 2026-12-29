import 'package:flutter/painting.dart';

/// One of the two parts of a ticket, with a quarter of a circle cut out of it
/// at both ends of the edge it shares with the other part.
///
/// The cuts are real holes, so the map shows through them. The part has no
/// edge on the other side: it goes on outside the card, which clips it and
/// rounds it. A card that is still shrinking to a new content is filled by it.
class TicketShape extends ShapeBorder {
  const TicketShape.upper({required this.notch}) : _isUpper = true;

  const TicketShape.lower({required this.notch}) : _isUpper = false;

  final double notch;
  final bool _isUpper;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    // From far outside the card to the edge the two parts share.
    final (outer, inner, down) = _isUpper
        ? (rect.top - rect.height, rect.bottom, 1.0)
        : (rect.bottom + rect.height, rect.top, -1.0);
    final cut = Radius.circular(notch);
    return Path()
      ..moveTo(rect.left, outer)
      ..lineTo(rect.right, outer)
      ..lineTo(rect.right, inner - notch * down)
      ..arcToPoint(
        Offset(rect.right - notch, inner),
        radius: cut,
        clockwise: !_isUpper,
      )
      ..lineTo(rect.left + notch, inner)
      ..arcToPoint(
        Offset(rect.left, inner - notch * down),
        radius: cut,
        clockwise: !_isUpper,
      )
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  /// There is no line around the parts.
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => _isUpper
      ? TicketShape.upper(notch: notch * t)
      : TicketShape.lower(notch: notch * t);

  @override
  bool operator ==(Object other) =>
      other is TicketShape &&
      notch == other.notch &&
      _isUpper == other._isUpper;

  @override
  int get hashCode => Object.hash(notch, _isUpper);
}

import 'package:material_ui/material_ui.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import 'ticket_shape.dart';

/// The card as a ticket. The trip is printed on the coloured part; the white
/// part under the perforation is what the rider does next.
///
/// Every state fills the same places from the bottom up, so the road stays
/// where it is on the screen while the words above it change.
class Ticket extends StatelessWidget {
  const Ticket({
    required this.heading,
    required this.scene,
    required this.ends,
    required this.stub,
    this.numbers,
    this.isLost = false,
    this.isTorn = false,
    super.key,
  });

  final Widget heading;
  final Widget? numbers;
  final Widget scene;

  /// The names of the two ends of the road.
  final Widget ends;

  /// The content of the white part.
  final Widget stub;

  /// Without a link to the captain the ticket has no colour.
  final bool isLost;

  /// A used ticket: the white part has come off.
  final bool isTorn;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final space = tokens.space;
    final numbers = this.numbers;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: context.motion(tokens.durations.cardSwitch),
          padding: EdgeInsets.fromLTRB(
            space.xl,
            space.ticketEdge,
            space.xl,
            space.lg,
          ),
          decoration: ShapeDecoration(
            color: isLost ? tokens.colors.ticketLost : tokens.colors.ticket,
            shape: TicketShape.upper(notch: tokens.radii.notch),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              if (numbers != null) ...[SizedBox(height: space.md), numbers],
              SizedBox(height: space.md),
              scene,
              SizedBox(height: space.sm),
              ends,
            ],
          ),
        ),
        if (isTorn)
          _TornStub(child: _Stub(child: stub))
        else
          CustomPaint(
            foregroundPainter: _PerforationPainter(
              color: tokens.colors.perforation,
              width: tokens.sizes.perforation,
              dash: tokens.sizes.perforationDash,
              inset: tokens.radii.notch,
            ),
            child: _Stub(child: stub),
          ),
      ],
    );
  }
}

class _Stub extends StatelessWidget {
  const _Stub({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.colors.surface,
        shape: TicketShape.lower(notch: tokens.radii.notch),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.space.xl,
          vertical: tokens.space.ticketEdge,
        ),
        child: child,
      ),
    );
  }
}

/// Comes off once the arrival is on the screen. Its place is there from the
/// start: the height of the card decides what the map shows.
class _TornStub extends StatelessWidget {
  const _TornStub({required this.child});

  /// The card fades in first.
  static const _curve = Interval(0.4, 1, curve: Curves.easeOutCubic);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tear = tokens.space.ticketTear;
    return Padding(
      padding: EdgeInsets.only(top: tear),
      child: TweenAnimationBuilder(
        tween: Tween(begin: Offset(0, -tear), end: Offset.zero),
        duration: context.motion(tokens.durations.ticketTear),
        curve: _curve,
        builder: (context, offset, child) =>
            Transform.translate(offset: offset, child: child),
        child: child,
      ),
    );
  }
}

/// The dashed line along the upper edge of the white part.
class _PerforationPainter extends CustomPainter {
  const _PerforationPainter({
    required this.color,
    required this.width,
    required this.dash,
    required this.inset,
  });

  final Color color;
  final double width;
  final double dash;

  /// Keeps the line out of the holes at the sides.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = width;
    // An odd number of equal pieces, so both sides begin with a gap.
    final length = size.width - inset * 2;
    final pieces = (length / dash).round() | 1;
    final piece = length / pieces;
    for (var i = 1; i < pieces; i += 2) {
      final start = inset + piece * i;
      canvas.drawLine(Offset(start, 0), Offset(start + piece, 0), pen);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) =>
      color != old.color ||
      width != old.width ||
      dash != old.dash ||
      inset != old.inset;
}

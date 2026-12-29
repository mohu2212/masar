import 'package:material_ui/material_ui.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/widgets/measure_height.dart';

/// The outline and the shadow of the card. It grows and shrinks with its
/// content, and fades from one content to the next.
///
/// Only its upper edge moves. What the contents have in common is at the
/// bottom, and stays in its place.
///
/// It has no colour: the content brings its own ticket, and the map shows
/// through the holes in it.
class RideCardFrame extends StatelessWidget {
  const RideCardFrame({
    required this.contentKey,
    required this.onHeightChanged,
    required this.child,
    super.key,
  });

  /// Contents with the same key replace each other without a fade.
  final Key contentKey;

  /// The height the card is on its way to, reported before the animation: the
  /// map can then move once instead of on every frame.
  final ValueChanged<double> onHeightChanged;

  final Widget child;

  /// Two texts on top of each other are hard to read, so the old one is gone
  /// before the card has its new height. A leaving child runs from 1 to 0.
  static const _leaving = Interval(0.4, 1);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radii.card);
    final duration = context.motion(tokens.durations.cardSwitch);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: tokens.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: AnimatedSize(
          duration: duration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: MeasureHeight(
            onChanged: onHeightChanged,
            child: AnimatedSwitcher(
              duration: duration,
              // The new ticket is there at once and the old one fades out over
              // it. With both half visible, the map would show through.
              switchInCurve: const Threshold(0),
              switchOutCurve: _leaving,
              layoutBuilder: _layOut,
              child: SingleChildScrollView(
                key: contentKey,
                // The outline clips it, and the ticket goes on outside of it.
                clipBehavior: Clip.none,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _layOut(Widget? current, List<Widget> previous) {
    return Stack(
      // A leaving content may be higher than the new one.
      clipBehavior: Clip.none,
      children: [
        if (current != null) _layer(current, isLeaving: false),
        for (final child in previous) _layer(child, isLeaving: true),
      ],
    );
  }

  /// The new content alone decides the height. The leaving one can no longer
  /// be tapped or read out.
  ///
  /// Both are wrapped alike, so a content keeps its state when it starts to
  /// leave: a car on the road does not jump.
  static Widget _layer(Widget child, {required bool isLeaving}) {
    final edge = isLeaving ? 0.0 : null;
    return Positioned(
      key: child.key,
      bottom: edge,
      left: edge,
      right: edge,
      child: IgnorePointer(
        ignoring: isLeaving,
        child: ExcludeSemantics(excluding: isLeaving, child: child),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../../../core/extensions/context_extensions.dart';

/// Where the numbers of the trip will be.
class TripMetricsPlaceholder extends StatelessWidget {
  const TripMetricsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final sizes = context.tokens.sizes;
    return SizedBox(
      height: sizes.metrics,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _Bar(width: sizes.pendingTime, height: sizes.pendingTimeHeight),
          _Bar(
            width: sizes.pendingDistance,
            height: sizes.pendingDistanceHeight,
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: width,
      height: height,
      margin: EdgeInsets.only(bottom: tokens.space.xs),
      decoration: BoxDecoration(
        color: tokens.colors.onTicketPending,
        borderRadius: BorderRadius.circular(tokens.radii.bar),
      ),
    );
  }
}

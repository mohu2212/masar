import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/utils/formatters.dart';
import '../../../../domain/entities/trip_progress_entity.dart';

/// Time and distance left: the big number of the ticket and the small one.
class TripMetrics extends StatelessWidget {
  const TripMetrics({
    required this.progress,
    required this.timeLabel,
    required this.distanceLabel,
    super.key,
  });

  final TripProgressEntity progress;
  final String timeLabel;
  final String distanceLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final minutes = progress.minutesLeft;
    final distance = Formatters.distance(progress.remainingMeters);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Side by side, very large text on a narrow phone would break the
        // words of the labels.
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final isStacked =
            constraints.maxWidth < tokens.sizes.metricsRow * textScale;
        final time = _Metric(
          label: timeLabel,
          value: '$minutes',
          valueStyle: tokens.text.time,
          unit: context.plural(AppTranslationKeys.minuteUnit, minutes),
          unitStyle: tokens.text.timeUnit,
        );
        final remaining = _Metric(
          label: distanceLabel,
          value: distance.value,
          valueStyle: tokens.text.distance,
          unit: context.tr(distance.unitKey),
          unitStyle: tokens.text.distanceUnit,
          isAtEnd: !isStacked,
        );
        if (isStacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: tokens.space.sm,
            children: [time, remaining],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: tokens.space.md,
          children: [
            Flexible(flex: 3, child: time),
            Flexible(flex: 2, child: remaining),
          ],
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.valueStyle,
    required this.unit,
    required this.unitStyle,
    this.isAtEnd = false,
  });

  final String label;
  final String value;
  final TextStyle valueStyle;
  final String unit;
  final TextStyle unitStyle;

  /// Lines up with the end of the ticket. The number then stays in its place
  /// when the label changes.
  final bool isAtEnd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: isAtEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: tokens.text.metricLabel,
            textAlign: isAtEnd ? TextAlign.end : TextAlign.start,
          ),
          // A number is never broken in two: it gets smaller when the text is
          // large.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: isAtEnd
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: tokens.space.xs,
              children: [
                Text(value, style: valueStyle),
                Text(unit, style: unitStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

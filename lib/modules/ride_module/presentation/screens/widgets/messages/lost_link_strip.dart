import 'dart:async';

import 'package:clock/clock.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/constants/app_assets.dart';
import '../../../../../../core/constants/app_translation_keys.dart';
import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/extensions/measure_extensions.dart';
import '../../../../../../core/widgets/app_icon.dart';

/// Counts how old the car's position on the map is.
///
/// The count is drawing, not state, so it stays in this widget. It is not
/// announced: a screen reader would speak every second.
class LostLinkStrip extends StatefulWidget {
  const LostLinkStrip({required this.lastUpdateAt, super.key});

  final DateTime lastUpdateAt;

  @override
  State<LostLinkStrip> createState() => _LostLinkStripState();
}

class _LostLinkStripState extends State<LostLinkStrip> {
  Timer? _timer;

  Duration get _age {
    final age = clock.now().difference(widget.lastUpdateAt);
    return age.isNegative ? Duration.zero : age;
  }

  @override
  void initState() {
    super.initState();
    _waitForNextSecond();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Aims at the next whole second of the age. A plain one-second timer
  /// drifts, and sooner or later skips a number.
  void _waitForNextSecond() {
    const second = Duration.millisecondsPerSecond;
    final rest = second - _age.inMilliseconds % second;
    _timer = Timer(Duration(milliseconds: rest), () {
      setState(() {});
      _waitForNextSecond();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      constraints: BoxConstraints(minHeight: tokens.sizes.strip),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.space.md,
        vertical: tokens.space.sm,
      ),
      decoration: BoxDecoration(
        color: tokens.colors.warning,
        borderRadius: BorderRadius.circular(tokens.radii.strip),
      ),
      child: Row(
        spacing: tokens.space.sm,
        children: [
          AppIcon(
            AppAssets.wifiOffIcon,
            size: tokens.sizes.smallIcon,
            color: tokens.colors.onWarning,
          ),
          Expanded(
            child: Text(
              context.tr(
                AppTranslationKeys.lostSince,
                namedArgs: {'duration': context.ageText(_age)},
              ),
              style: tokens.text.warning,
            ),
          ),
        ],
      ),
    );
  }
}

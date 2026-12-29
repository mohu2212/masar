import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/widgets/app_icon.dart';

/// The pin that stays in the middle while the map moves under it.
///
/// Its box is centred on the tip, because the tip is what points at the map,
/// and square, because every icon is drawn inside a square.
class SelectionPin extends StatelessWidget {
  const SelectionPin({
    required this.isPickup,
    required this.isMapMoving,
    super.key,
  });

  final bool isPickup;
  final ValueListenable<bool> isMapMoving;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final sizes = tokens.sizes;
    return IgnorePointer(
      child: SizedBox(
        width: sizes.pinHeight,
        height: sizes.pinTip * 2,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const _TipShadow(),
            Positioned(
              top: 0,
              child: ValueListenableBuilder(
                valueListenable: isMapMoving,
                builder: (context, isMoving, pin) => AnimatedSlide(
                  duration: tokens.durations.pinLift,
                  curve: Curves.easeOut,
                  offset: Offset(
                    0,
                    isMoving ? -sizes.pinLift / sizes.pinHeight : 0,
                  ),
                  child: pin,
                ),
                child: AppIcon(
                  isPickup ? AppAssets.pickupPin : AppAssets.destinationPin,
                  size: sizes.pinHeight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Marks the exact spot, which matters most while the pin is in the air.
class _TipShadow extends StatelessWidget {
  const _TipShadow();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      width: tokens.sizes.pinShadowWidth,
      height: tokens.sizes.pinShadowHeight,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: tokens.colors.markerShadow,
          shape: const OvalBorder(),
        ),
      ),
    );
  }
}

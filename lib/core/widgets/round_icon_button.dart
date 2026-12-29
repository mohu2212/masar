import 'package:material_ui/material_ui.dart';

import '../extensions/context_extensions.dart';
import 'app_icon.dart';

/// A white round button that floats over the map.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.iconSize,
    super.key,
  });

  final String icon;

  /// Read by screen readers and shown on a long press.
  final String label;
  final VoidCallback onPressed;
  final Color? color;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: tokens.controlShadow,
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: label,
        style: IconButton.styleFrom(
          fixedSize: Size.square(tokens.sizes.mapButton),
          backgroundColor: tokens.colors.surface,
        ),
        icon: AppIcon(
          icon,
          size: iconSize ?? tokens.sizes.mapButtonIcon,
          color: color ?? tokens.colors.ink,
        ),
      ),
    );
  }
}

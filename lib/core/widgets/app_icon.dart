import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One of the bundled line icons. Decorative: the label belongs to the
/// element around it.
class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, {required this.size, this.color, super.key});

  final String asset;
  final double size;

  /// Replaces every colour of the icon. Null keeps its own.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

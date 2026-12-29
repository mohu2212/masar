import 'package:material_ui/material_ui.dart';

import '../../../../../../core/extensions/context_extensions.dart';

/// Two texts at the two ends of a line.
///
/// When they do not fit next to each other, because one is long or the text is
/// large, the second moves under the first instead of squeezing it.
class SplitLine extends StatelessWidget {
  const SplitLine({required this.start, this.end, super.key});

  final Widget start;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: context.tokens.space.md,
      children: [start, ?end],
    );
  }
}

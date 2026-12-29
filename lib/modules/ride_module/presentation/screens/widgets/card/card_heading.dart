import 'package:material_ui/material_ui.dart';

import '../../../../../../core/extensions/context_extensions.dart';

/// The title of a card and the line that explains it.
///
/// Read out loud whenever it changes: it is the only sign a screen reader
/// gets that the trip moved to another state.
class CardHeading extends StatelessWidget {
  const CardHeading({
    required this.title,
    this.helper,
    this.isError = false,
    super.key,
  });

  final String title;
  final String? helper;

  /// The helper asks the rider to fix something, and stands out for it.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final helper = this.helper;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.space.xs,
        children: [
          Text(title, style: tokens.text.title),
          if (helper != null)
            Text(
              helper,
              style: isError ? tokens.text.helperError : tokens.text.helper,
            ),
        ],
      ),
    );
  }
}

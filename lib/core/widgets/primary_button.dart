import 'package:material_ui/material_ui.dart';

import '../extensions/context_extensions.dart';

/// The one action of a card.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;

  /// Null while the action is not possible yet.
  final VoidCallback? onPressed;

  /// Keeps the label and ignores taps.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(tokens.sizes.button),
        padding: EdgeInsets.symmetric(
          horizontal: tokens.space.lg,
          vertical: tokens.space.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radii.control),
        ),
        backgroundColor: tokens.colors.primary,
        foregroundColor: tokens.colors.onPrimary,
        disabledBackgroundColor: isLoading
            ? tokens.colors.primary
            : tokens.colors.primaryDisabled,
        disabledForegroundColor: tokens.colors.onPrimary,
        textStyle: tokens.text.button,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: tokens.space.md,
        children: [
          if (isLoading)
            SizedBox.square(
              dimension: tokens.sizes.spinner,
              child: CircularProgressIndicator(
                strokeWidth: tokens.sizes.spinnerStroke,
                color: tokens.colors.onPrimary,
              ),
            ),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

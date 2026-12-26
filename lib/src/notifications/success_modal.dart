import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A modal that shows a success message and a button to continue.
///
/// [message] is the message to show.
/// [isDismissible] is whether the modal is dismissible.
/// [enableDrag] is whether the modal can be dragged.
/// [onPressed] is the callback to call when the button is pressed.
/// [buttonLabel] is the label of the button.
/// [assetPath] is the path to the asset to show.
///
/// Example:
/// ```dart
/// SuccessModal.show(
///   context,
///   message: 'Operation Successful',
///   onPressed: () {
///     Navigator.pop(context);
///   },
/// );
/// ```
class SuccessModal {
  /// Opens the success sheet with [message] and a button labelled [buttonLabel]
  /// that calls [onPressed]. A tap outside closes the sheet only if
  /// [isDismissible] is true. A drag on the sheet body closes it only if
  /// [enableDrag] is true. The drag handle and the system back button always
  /// close it.
  static void show(
    BuildContext context, {
    String? message,
    bool isDismissible = false,
    bool enableDrag = false,
    required VoidCallback onPressed,
    required String buttonLabel,
  }) {
    final colors = Theme.of(context).coreColors;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      enableDrag: enableDrag,
      isDismissible: isDismissible,
      backgroundColor: colors.pageBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final typography = Theme.of(context).coreTypography;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // TODO: Update success.png image to use an animated checkmark(https://ripplearc.youtrack.cloud/issue/CA-56/TODO-Animate-success-bottom-sheet-check-mark?preview=CA-56).
              Image.asset('assets/icons/success.png', width: 90, height: 90, package: 'ripplearc_coreui'),
              const SizedBox(height: 16),
              Text(
                '$message',
                textAlign: TextAlign.center,
                style: typography.titleLargeMedium,
              ),
              const SizedBox(height: 24),
              CoreButton(
                onPressed: onPressed,
                label: buttonLabel,
                centerAlign: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

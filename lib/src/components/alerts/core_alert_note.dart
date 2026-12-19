import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';

/// The look of a [CoreAlertNote].
enum CoreAlertNoteVariant {
  /// Orange light fill, 1 dp orange border and dark text, e.g. "Not your own
  /// rates. Anything you pick is tagged Sample rate until you save it as your
  /// default."
  warning,
}

/// A note that sits in the page under a heading: a rounded, tinted box with
/// one message and no icon, button or close control (Figma Alert ·
/// Size=Note).
///
/// It is part of the page, not a status change, so a screen reader reads it
/// in order and does not announce it when it appears. The box fills the width
/// its parent allows, even for a short message, and grows in height with the
/// message; the caller sets the space around it. Its width must be bounded,
/// so inside a [Row] wrap it in [Expanded].
///
/// ```dart
/// CoreAlertNote(message: l10n.materialLookupSampleNotice)
/// ```
class CoreAlertNote extends StatelessWidget {
  /// The text, already localised. Wraps onto more lines when long.
  final String message;

  /// The look. Defaults to [CoreAlertNoteVariant.warning].
  final CoreAlertNoteVariant variant;

  /// Key of the tinted box, for widget-test finders.
  static const Key boxKey = Key('core_alert_note_box');

  /// Creates an alert note.
  const CoreAlertNote({
    super.key,
    required this.message,
    this.variant = CoreAlertNoteVariant.warning,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final (fill, border) = switch (variant) {
      CoreAlertNoteVariant.warning => (
          colors.backgroundOrangeLight,
          colors.lineOrange,
        ),
    };

    return Semantics(
      container: true,
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          key: boxKey,
          decoration: BoxDecoration(
            color: fill,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(CoreRadius.radius12),
          ),
          // The storyboard's 11/15 dp padding plus its 1 dp border
          // (CUJ 4 "4 · Look up a rate", .cat-note).
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CoreSpacing.space4,
              vertical: CoreSpacing.space3,
            ),
            child: Text(
              message,
              style: typography.bodySmallRegular.copyWith(
                color: colors.textDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

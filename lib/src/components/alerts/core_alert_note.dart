import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';

/// The look of a [CoreAlertNote].
enum CoreAlertNoteVariant {
  /// Orange light fill, 1 dp orange border and dark text, e.g. "Not your own
  /// rates. Anything you pick is tagged Sample rate until you save it as your
  /// default."
  warning,

  /// Blue light fill, the info icon before the message and dark text, e.g.
  /// "Judy gets no prices or markup here. Your 15% markup is still saved."
  info,
}

/// A note that sits in the page: a rounded, tinted box with one message and
/// no button or close control (Figma Alert · Size=Note). The
/// [CoreAlertNoteVariant.info] look puts the info icon before the message;
/// the [CoreAlertNoteVariant.warning] look has no icon.
///
/// It is part of the page, not a status change, so a screen reader reads it
/// in order and does not announce it when it appears. The box fills the width
/// its parent allows, even for a short message, and grows in height with the
/// message; the caller sets the space around it. Its width must be bounded,
/// so inside a [Row] wrap it in [Expanded].
///
/// ```dart
/// CoreAlertNote(message: l10n.materialLookupSampleNotice)
///
/// CoreAlertNote(
///   message: l10n.previewQuantitiesNote,
///   variant: CoreAlertNoteVariant.info,
/// )
/// ```
class CoreAlertNote extends StatelessWidget {
  /// The text, already localised. Wraps onto more lines when long.
  final String message;

  /// The look. Defaults to [CoreAlertNoteVariant.warning].
  final CoreAlertNoteVariant variant;

  /// Key of the tinted box, for widget-test finders.
  static const Key boxKey = Key('core_alert_note_box');

  /// Key of the info icon, for widget-test finders. Only the
  /// [CoreAlertNoteVariant.info] look draws it.
  static const Key iconKey = Key('core_alert_note_icon');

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
    final (:fill, :border, :radius, :style, :hasIcon) = switch (variant) {
      CoreAlertNoteVariant.warning => (
          fill: colors.backgroundOrangeLight,
          border: Border.all(color: colors.lineOrange),
          radius: CoreRadius.radius12,
          style: typography.bodySmallRegular,
          hasIcon: false,
        ),
      CoreAlertNoteVariant.info => (
          fill: colors.backgroundBlueLight,
          border: null,
          radius: CoreRadius.radius8,
          style: typography.bodyMediumRegular,
          hasIcon: true,
        ),
    };
    final text = Text(message, style: style.copyWith(color: colors.textDark));

    return Semantics(
      container: true,
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          key: boxKey,
          decoration: BoxDecoration(
            color: fill,
            border: border,
            borderRadius: BorderRadius.circular(radius),
          ),
          // 16 dp at the sides and 12 dp above and below: the warning note's
          // 15/11 dp plus its 1 dp border (CUJ 4 "4 · Look up a rate",
          // .cat-note), and the info note's 16/12 dp with no border (CUJ 7
          // Sub-flow E screen 2, frame cuj8-f6b).
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CoreSpacing.space4,
              vertical: CoreSpacing.space3,
            ),
            // Its own Material gives the text the theme's default style, so
            // the note does not fall back to Flutter's warning style (a
            // yellow double underline) when no Material is above it.
            child: Material(
              type: MaterialType.transparency,
              child: hasIcon
                  ? _withInfoIcon(context, colors.iconDark, style, text)
                  : text,
            ),
          ),
        ),
      ),
    );
  }

  Widget _withInfoIcon(
    BuildContext context,
    Color iconColor,
    TextStyle style,
    Widget text,
  ) {
    // The icon is centred on the first line. At text size 1.0 the line and
    // the icon are both 20 dp, so both start 12 dp down, as in frame
    // cuj8-f6b. A line shorter than the icon keeps the icon at its top.
    // The line is the scaled font size times the style's height factor
    // (20/14), as Flutter lays it out: Android 14 and later grow big text
    // less than small text.
    final firstLineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 0) *
            (style.height ?? 1);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: math.max(0.0, (firstLineHeight - CoreIconSize.size20) / 2),
          ),
          child: CoreIconWidget(
            key: iconKey,
            icon: CoreIcons.info,
            size: CoreIconSize.size20,
            color: iconColor,
          ),
        ),
        const SizedBox(width: CoreSpacing.space3),
        Expanded(child: text),
      ],
    );
  }
}

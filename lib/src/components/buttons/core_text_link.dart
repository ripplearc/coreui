import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';

/// A text-only button in the link colour, such as "Save as my default" or
/// "Try again" (Figma Buttons · Type=Text, Size=Large).
///
/// The label is `bodyLargeSemiBold` in `textLink`, with no fill and no border.
/// Pressed, it turns `buttonPress`; focused by Tab, a 3 dp ring is painted
/// around the label without moving the layout; disabled, it turns
/// `textDisable` and ignores taps. The tap box is at least 48 dp square and as
/// wide as the label, so a 48 dp row holds it without growing. The label wraps
/// when the parent is narrower than it, and the box grows with large text.
class CoreTextLink extends StatefulWidget {
  /// The visible text, already localised. Also the screen-reader label unless
  /// [semanticsLabel] is set. It must not be empty or only whitespace: that
  /// would be a tap box with nothing to see or hear, so it fails an assert.
  final String label;

  /// Called on tap, Enter or Space. Null disables the link.
  final VoidCallback? onPressed;

  /// Screen-reader label; null reads [label]. Like [label], it must not be
  /// empty or only whitespace, or it fails an assert: a screen reader would
  /// read the link as nothing.
  final String? semanticsLabel;

  /// Key of the focus ring, for widget-test finders.
  static const Key focusRingKey = Key('core_text_link_focus_ring');

  /// Creates a text link.
  const CoreTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
  });

  @override
  State<CoreTextLink> createState() => _CoreTextLinkState();
}

class _CoreTextLinkState extends State<CoreTextLink> {
  static const double _ringWidth = 3;
  static const double _ringRadius = 17;
  static const double _ringOutsetX = CoreSpacing.space3;
  static const double _ringOutsetY = 5;

  bool _focused = false;
  bool _pressed = false;

  bool get _isEnabled => widget.onPressed != null;

  Color _labelColor(AppColorsExtension colors) {
    if (!_isEnabled) return colors.textDisable;
    return _pressed ? colors.buttonPress : colors.textLink;
  }

  void _onHighlightChanged(bool pressed) {
    if (!_isEnabled) {
      // Disabling a held link cancels the press during the rebuild, where
      // setState throws. The disabled colour does not read the flag.
      _pressed = false;
      return;
    }
    setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    // Here, not in the constructor: a const constructor's assert can't call
    // trim().
    assert(
      widget.label.trim().isNotEmpty,
      'CoreTextLink.label is empty or only whitespace',
    );
    assert(
      widget.semanticsLabel?.trim().isNotEmpty ?? true,
      'CoreTextLink.semanticsLabel is empty or only whitespace',
    );
    final theme = Theme.of(context);
    final colors = theme.coreColors;
    final typography = theme.coreTypography;

    return Semantics(
      container: true,
      button: true,
      enabled: _isEnabled,
      label: widget.semanticsLabel ?? widget.label,
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: CoreSpacing.space12,
            minHeight: CoreSpacing.space12,
          ),
          child: InkWell(
            onTap: widget.onPressed,
            onFocusChange: (focused) => setState(() => _focused = focused),
            onHighlightChanged: _onHighlightChanged,
            overlayColor: WidgetStatePropertyAll(colors.transparent),
            splashFactory: NoSplash.splashFactory,
            child: ExcludeSemantics(
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      widget.label,
                      style: typography.bodyLargeSemiBold.copyWith(
                        color: _labelColor(colors),
                      ),
                    ),
                    if (_focused)
                      Positioned(
                        key: CoreTextLink.focusRingKey,
                        left: -_ringOutsetX,
                        right: -_ringOutsetX,
                        top: -_ringOutsetY,
                        bottom: -_ringOutsetY,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                              borderRadius: const BorderRadius.all(
                                Radius.circular(_ringRadius),
                              ),
                              side: BorderSide(
                                color: colors.outlineFocus,
                                width: _ringWidth,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

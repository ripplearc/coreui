import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import '../pressed_layer.dart';

/// An icon button with no fill and no edge: the Type=Standard icon of the
/// Buttons set, e.g. History at the end of the calculator display's top row.
///
/// A 24 dp icon is centred in a 48 dp square that takes the taps. It is
/// [AppColorsExtension.iconDark], or [AppColorsExtension.textDisable] when
/// disabled. While it is pressed a round layer of 8%
/// [AppColorsExtension.backgroundDarkGray] fills the square behind it, as on
/// the calculator's Settings gear; the dark theme uses 8%
/// [AppColorsExtension.textHeadline], since dark grey does not show there.
/// Keyboard focus draws the set's 3 dp [AppColorsExtension.outlineFocus] ring,
/// here inside the 48 dp square, so a parent that clips never cuts it; a touch
/// draws none.
///
/// A long press, or a mouse over the button, shows [semanticLabel] as a
/// tooltip, since the button has no visible text.
class CoreStandardIconButton extends StatefulWidget {
  /// The icon, drawn at 24 dp.
  final CoreIconData icon;

  /// Called when the button is tapped, or activated from a keyboard. When
  /// null the button is disabled.
  final VoidCallback? onTap;

  /// What the button does, e.g. "History": the name a screen reader reads and
  /// the text of the tooltip.
  ///
  /// It must not be empty (asserted).
  final String semanticLabel;

  /// Focus node for the button, for an app that moves the focus back to it.
  /// When null the button makes and disposes its own.
  final FocusNode? focusNode;

  /// The side of the square that takes taps.
  static const double tapTargetSize = CoreSpacing.space12;

  /// Key of the focus ring, for widget-test finders.
  static const Key focusRingKey = Key('core_standard_icon_button_focus_ring');

  /// Key of the round layer behind a pressed icon, for widget-test finders. It
  /// is in the tree only while the button is pressed.
  static const Key pressedLayerKey =
      Key('core_standard_icon_button_pressed_layer');

  /// Creates a standard icon button.
  const CoreStandardIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.focusNode,
  }) : assert(
          semanticLabel != '',
          'CoreStandardIconButton: semanticLabel is the only name of the '
          'button, so it must not be empty.',
        );

  @override
  State<CoreStandardIconButton> createState() => _CoreStandardIconButtonState();
}

class _CoreStandardIconButtonState extends State<CoreStandardIconButton> {
  bool _isPressed = false;
  bool _showsFocus = false;

  bool get _isEnabled => widget.onTap != null;

  void _setPressed(bool isPressed) {
    // A button disabled while it is pressed gets its cancel during a build.
    if (isPressed == _isPressed) return;
    setState(() => _isPressed = isPressed);
  }

  @override
  void didUpdateWidget(CoreStandardIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEnabled) _isPressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    return Tooltip(
      message: widget.semanticLabel,
      excludeFromSemantics: true,
      padding: const EdgeInsets.symmetric(
        vertical: CoreSpacing.space1,
        horizontal: CoreSpacing.space2,
      ),
      decoration: BoxDecoration(
        color: colors.backgroundDarkGray,
        borderRadius: BorderRadius.circular(CoreSpacing.space1),
      ),
      textStyle:
          typography.bodySmallRegular.copyWith(color: colors.textInverse),
      child: Semantics(
        container: true,
        button: true,
        enabled: _isEnabled,
        label: widget.semanticLabel,
        child: FocusableActionDetector(
          enabled: _isEnabled,
          focusNode: widget.focusNode,
          onShowFocusHighlight: (showsFocus) =>
              setState(() => _showsFocus = showsFocus),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => widget.onTap?.call(),
            ),
            // On the web Enter sends this one, not ActivateIntent.
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) => widget.onTap?.call(),
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: _isEnabled ? (_) => _setPressed(true) : null,
            onTapUp: _isEnabled ? (_) => _setPressed(false) : null,
            onTapCancel: _isEnabled ? () => _setPressed(false) : null,
            child: ExcludeSemantics(
              child: SizedBox.square(
                dimension: CoreStandardIconButton.tapTargetSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isPressed)
                      Positioned.fill(
                        key: CoreStandardIconButton.pressedLayerKey,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: pressedLayer(context),
                          ),
                        ),
                      ),
                    CoreIconWidget(
                      icon: widget.icon,
                      size: CoreIconSize.size24,
                      color: _isEnabled ? colors.iconDark : colors.textDisable,
                    ),
                    if (_showsFocus && _isEnabled)
                      Positioned.fill(
                        key: CoreStandardIconButton.focusRingKey,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.outlineFocus,
                              width: CoreButton.focusRingWidth,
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

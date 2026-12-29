import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import '../pressed_layer.dart';

/// A dependent key drawn as text with an icon, with no box and no border:
/// [CoreDependentKeyLook.textLabel].
///
/// The label is at least 44 dp tall with 4 dp at each side, in a tap box that
/// is at least 48 dp tall and wide. Pressed, it shows an 8% layer; focused by
/// the keyboard, a ring inside its edge, so a row that scrolls does not cut
/// it. Large text makes it taller.
class DependentKeyLabel extends StatefulWidget {
  /// Key of the layer a pressed label shows, for widget-test finders.
  static const Key pressedLayerKey = Key('dependent_key_label_pressed_layer');

  /// Key of the focus ring, for widget-test finders.
  static const Key focusRingKey = Key('dependent_key_label_focus_ring');

  /// The text before [value], with the colon and the space between them. May
  /// be empty.
  final String label;

  /// The bold text after [label]. May be empty.
  final String value;

  /// The icon after the text; null draws none.
  final CoreIconData? icon;

  /// Called on tap, Enter or Space. Null disables the label.
  final VoidCallback? onPressed;

  /// What a screen reader reads.
  final String semanticsLabel;

  /// What a tap does, read after [semanticsLabel]; null reads nothing.
  final String? semanticsHint;

  /// Creates a dependent key drawn as text.
  const DependentKeyLabel({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onPressed,
    required this.semanticsLabel,
    required this.semanticsHint,
  });

  @override
  State<DependentKeyLabel> createState() => _DependentKeyLabelState();
}

class _DependentKeyLabelState extends State<DependentKeyLabel> {
  static const double _labelHeight = 44;

  bool _isPressed = false;
  bool _showsFocus = false;

  bool get _isEnabled => widget.onPressed != null;

  void _setPressed(bool isPressed) {
    // A label disabled while it is pressed gets its cancel during a build.
    if (isPressed == _isPressed) return;
    setState(() => _isPressed = isPressed);
  }

  void _activate() => widget.onPressed?.call();

  @override
  void didUpdateWidget(DependentKeyLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEnabled) _isPressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final textColor = _isEnabled ? colors.textHeadline : colors.textDisable;
    final icon = widget.icon;

    return Semantics(
      container: true,
      button: true,
      enabled: _isEnabled,
      label: widget.semanticsLabel,
      hint: widget.semanticsHint,
      child: FocusableActionDetector(
        enabled: _isEnabled,
        onShowFocusHighlight: (showsFocus) =>
            setState(() => _showsFocus = showsFocus),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
          // On the web Enter sends this one, not ActivateIntent.
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          onTapDown: _isEnabled ? (_) => _setPressed(true) : null,
          onTapUp: _isEnabled ? (_) => _setPressed(false) : null,
          onTapCancel: _isEnabled ? () => _setPressed(false) : null,
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: CoreSpacing.space12,
                minHeight: CoreSpacing.space12,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Stack(
                  children: [
                    if (_isPressed)
                      Positioned.fill(
                        key: DependentKeyLabel.pressedLayerKey,
                        child: ColoredBox(color: pressedLayer(context)),
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: _labelHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CoreSpacing.space1,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text.rich(
                              TextSpan(
                                style: typography.bodyMediumRegular
                                    .copyWith(color: textColor),
                                children: [
                                  TextSpan(text: widget.label),
                                  TextSpan(
                                    text: widget.value,
                                    style: typography.bodyMediumSemiBold
                                        .copyWith(color: textColor),
                                  ),
                                ],
                              ),
                            ),
                            if (icon != null) ...[
                              const SizedBox(width: CoreSpacing.space1),
                              CoreIconWidget(
                                icon: icon,
                                size: CoreIconSize.size20,
                                color: _isEnabled
                                    ? colors.iconDark
                                    : colors.iconGrayLight,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_showsFocus)
                      Positioned.fill(
                        key: DependentKeyLabel.focusRingKey,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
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

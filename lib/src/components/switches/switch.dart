import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';

/// Defines the type and behavior of the switch component.
/// - [normal]: Standard switch with grey colors (width: 71px with labels, 32px compact).
/// - [lock]: Security-focused switch with red colors for lock/unlock states (width: 71px).
/// - [imperial]: Unit system switch with green colors for imperial/metric toggle (width: 77px).
/// - [showHide]: Visibility switch labelled "Hide" / "Show" (72 x 32px).
enum CoreSwitchType {
  /// Standard switch with grey colors.
  normal,

  /// Security-focused switch with red colors for lock/unlock states.
  lock,

  /// Unit system switch with green colors for imperial/metric toggle.
  imperial,

  /// Visibility switch; the label names the current state, "Hide" or "Show".
  showHide,
}

/// Internal constants for switch component dimensions and sizing.
/// These values define the visual appearance and behavior of different switch types.
class _SwitchConstants {
  static const double widthNormal = 71.0; // Normal and lock switch width
  static const double widthImperial = 77.0; // Imperial switch width
  static const double widthCompact = 32.0; // Compact switch width (no labels)
  static const double heightLabeled = 24.0; // Labeled switch height
  static const double heightCompact = 18.0; // Compact switch height
  static const double widthShowHide = 72.0;
  static const double heightShowHide = 32.0;
  static const double thumbSizeShowHide = 14.0;
  static const double thumbPaddingShowHide = 8.0;
  static const double thumbSizeLargeActive = 18.0; // Large thumb when active
  static const double thumbSizeLargeInactive =
      14.0; // Large thumb when inactive
  static const double thumbSizeSmallActive = 14.0; // Small thumb when active
  static const double thumbSizeSmallInactive =
      10.0; // Small thumb when inactive
  static const double thumbPaddingLargeActive =
      3.0; // Large thumb padding when active
  static const double thumbPaddingLargeInactive =
      5.0; // Large thumb padding when inactive
  static const double thumbPaddingSmallActive =
      2.0; // Small thumb padding when active
  static const double thumbPaddingSmallInactive =
      4.0; // Small thumb padding when inactive
}

/// A customizable switch widget that supports different types, labels, and colors.
///
/// The CoreSwitch provides four distinct types:
/// - Normal: Standard toggle switch with grey styling
/// - Lock: Security switch with red styling for lock/unlock states
/// - Imperial: Unit system switch with green styling for imperial/metric toggle
/// - Show Hide: Visibility switch, "Hide" on a light track and "Show" on a
///   filled track
///
/// Tab reaches the switch and Enter or Space toggles it. Keyboard focus draws
/// a 2 px `outlineFocus` ring 2 px clear of the track.
///
/// ## Basic Usage
///
/// ```dart
/// // Simple switch without labels
/// CoreSwitch(
///   value: isEnabled,
///   onChanged: (value) => setState(() => isEnabled = value),
/// )
/// ```
///
/// ## Switch with Labels
///
/// ```dart
/// // Normal switch with custom labels
/// CoreSwitch(
///   type: CoreSwitchType.normal,
///   value: isPrivate,
///   onChanged: (value) => setState(() => isPrivate = value),
///   activeLabel: 'Public',
///   inactiveLabel: 'Private',
/// )
/// ```
///
/// ## Lock Switch
///
/// ```dart
/// // Security lock switch
/// CoreSwitch(
///   type: CoreSwitchType.lock,
///   value: isLocked,
///   onChanged: (value) => setState(() => isLocked = value),
///   activeLabel: 'Lock',
///   inactiveLabel: 'Unlock',
/// )
/// ```
///
/// ## Imperial Switch
///
/// ```dart
/// // Unit system toggle
/// CoreSwitch(
///   type: CoreSwitchType.imperial,
///   value: useImperial,
///   onChanged: (value) => setState(() => useImperial = value),
///   activeLabel: 'Metric',
///   inactiveLabel: 'Imperial',
/// )
/// ```
///
/// ## Show Hide Switch
///
/// ```dart
/// // Labels default to "Hide" (off) and "Show" (on)
/// CoreSwitch(
///   type: CoreSwitchType.showHide,
///   value: isShown,
///   onChanged: (value) => setState(() => isShown = value),
/// )
/// ```
///
/// ## Disabled Switch
///
/// Pass a null [onChanged] to disable the switch. It ignores taps, Tab skips
/// it, it is read as disabled by screen readers and it draws the same
/// disabled colours for every type. The thumb keeps the side and size of its
/// On or Off state.
///
/// ## Custom Colors
///
/// ```dart
/// // Switch with custom inactive color
/// CoreSwitch(
///   value: isCustom,
///   onChanged: (value) => setState(() => isCustom = value),
///   inactiveColor: Colors.purple,
/// )
/// ```
class CoreSwitch extends StatelessWidget {
  /// Whether the switch is on. The caller keeps it and updates it from
  /// [onChanged].
  final bool value;

  /// Called with the new value on a tap, Enter or Space. Null disables the
  /// switch: it ignores taps, Tab skips it and it draws the disabled colours.
  final ValueChanged<bool>? onChanged;

  /// Colours of the switch, and the width of a labelled one: 71 px for
  /// [CoreSwitchType.normal] and [CoreSwitchType.lock], 77 px for
  /// [CoreSwitchType.imperial], and 72 by 32 px for
  /// [CoreSwitchType.showHide]. Defaults to [CoreSwitchType.normal].
  final CoreSwitchType type;

  /// Text inside the track while [value] is true. Null shows none, except on
  /// a [CoreSwitchType.showHide] switch, which shows "Show". When neither
  /// label is set, a switch other than Show Hide is the compact 32 px one.
  final String? activeLabel;

  /// Text inside the track while [value] is false. Null shows none, except
  /// on a [CoreSwitchType.showHide] switch, which shows "Hide". The Show Hide
  /// defaults are English; pass both labels in a localized app.
  final String? inactiveLabel;

  /// Replaces the [type]'s colour for the off thumb, border and text of an
  /// enabled switch. Null keeps the [type]'s colours.
  final Color? inactiveColor;

  /// The name a screen reader reads. Without it a labelled switch reads its
  /// current label and a compact switch has no name.
  final String? semanticLabel;

  /// Creates a switch that the caller turns on and off through [value].
  const CoreSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.type = CoreSwitchType.normal,
    this.activeLabel,
    this.inactiveLabel,
    this.inactiveColor,
    this.semanticLabel,
  });

  bool get _isEnabled => onChanged != null;

  bool get _isShowHide => type == CoreSwitchType.showHide;

  String? get _activeLabel => activeLabel ?? (_isShowHide ? 'Show' : null);

  String? get _inactiveLabel => inactiveLabel ?? (_isShowHide ? 'Hide' : null);

  /// Returns true if the switch has any labels (active or inactive).
  bool get _hasLabels =>
      (_activeLabel?.isNotEmpty ?? false) ||
      (_inactiveLabel?.isNotEmpty ?? false);

  Color _getInactiveThumbColor(AppColorsExtension colors) {
    return inactiveColor ??
        (switch (type) {
          CoreSwitchType.lock => colors.statusError,
          CoreSwitchType.imperial => colors.textSuccess,
          CoreSwitchType.normal => colors.iconGrayMid,
          CoreSwitchType.showHide => colors.iconGrayMid,
        });
  }

  Color _getInactiveTextColor(AppColorsExtension colors) {
    return inactiveColor ??
        (switch (type) {
          CoreSwitchType.lock => colors.textError,
          CoreSwitchType.imperial => colors.textSuccess,
          CoreSwitchType.normal => colors.textBody,
          CoreSwitchType.showHide => colors.textDark,
        });
  }

  Color _getBorderColor(AppColorsExtension colors) {
    return inactiveColor ??
        (switch (type) {
          CoreSwitchType.lock => colors.iconRed,
          CoreSwitchType.imperial => colors.textSuccess,
          CoreSwitchType.normal => colors.iconGrayMid,
          CoreSwitchType.showHide => colors.lineMid,
        });
  }

  double get _getSwitchWidth {
    if (!_hasLabels && !_isShowHide) return _SwitchConstants.widthCompact;
    switch (type) {
      case CoreSwitchType.lock:
      case CoreSwitchType.normal:
        return _SwitchConstants.widthNormal;
      case CoreSwitchType.imperial:
        return _SwitchConstants.widthImperial;
      case CoreSwitchType.showHide:
        return _SwitchConstants.widthShowHide;
    }
  }

  double get _getSwitchHeight {
    if (_isShowHide) return _SwitchConstants.heightShowHide;
    return _hasLabels
        ? _SwitchConstants.heightLabeled
        : _SwitchConstants.heightCompact;
  }

  double get _thumbSize {
    if (_isShowHide) return _SwitchConstants.thumbSizeShowHide;
    if (_hasLabels) {
      return value
          ? _SwitchConstants.thumbSizeLargeActive
          : _SwitchConstants.thumbSizeLargeInactive;
    }
    return value
        ? _SwitchConstants.thumbSizeSmallActive
        : _SwitchConstants.thumbSizeSmallInactive;
  }

  double get _thumbPadding {
    if (_isShowHide) return _SwitchConstants.thumbPaddingShowHide;
    if (_hasLabels) {
      return value
          ? _SwitchConstants.thumbPaddingLargeActive
          : _SwitchConstants.thumbPaddingLargeInactive;
    }
    return value
        ? _SwitchConstants.thumbPaddingSmallActive
        : _SwitchConstants.thumbPaddingSmallInactive;
  }

  @override
  Widget build(BuildContext context) {
    final double switchHeight = _getSwitchHeight;
    final double switchWidth = _getSwitchWidth;
    final double thumbSize = _thumbSize;
    final double thumbPadding = _thumbPadding;

    final colors = Theme.of(context).coreColors;

    final Color effectiveActiveColor =
        _isShowHide ? colors.buttonSurface : colors.iconDark;
    final Color effectiveInactiveThumbColor = _getInactiveThumbColor(colors);
    final Color effectiveInactiveTextColor = _getInactiveTextColor(colors);

    // Background and border colors based on state. A disabled switch uses one
    // set of colours for every type and keeps its border in both states.
    final typography = Theme.of(context).coreTypography;
    final labelStyle = _isShowHide
        ? typography.bodySmallSemiBold
        : typography.bodySmallRegular;
    final Color backgroundColor = !_isEnabled
        ? colors.pageBackground
        : value
            ? effectiveActiveColor
            : colors.backgroundGrayLight;
    final Color borderColor = !_isEnabled
        ? colors.lineMid
        : value
            ? effectiveActiveColor
            : _getBorderColor(colors);
    final bool showBorder = !_isEnabled || !value;
    final Color labelColor = !_isEnabled
        ? colors.textDisable
        : value
            ? colors.textInverse
            : effectiveInactiveTextColor;
    final Color thumbColor = !_isEnabled
        ? colors.iconGrayLight
        : (value ? colors.textInverse : effectiveInactiveThumbColor);

    final double effectiveWidth = switchWidth < 48.0 ? 48.0 : switchWidth;
    final double effectiveHeight = switchHeight < 48.0 ? 48.0 : switchHeight;

    final onChangedCallback = onChanged;
    final String currentLabel =
        value ? (_activeLabel ?? '') : (_inactiveLabel ?? '');
    final control = Semantics(
      label: semanticLabel ?? (_hasLabels ? currentLabel : null),
      toggled: value,
      enabled: _isEnabled,
      onTap: onChangedCallback == null ? null : () => onChangedCallback(!value),
      excludeSemantics: true,
      child: GestureDetector(
        onTap:
            onChangedCallback == null ? null : () => onChangedCallback(!value),
        behavior: HitTestBehavior.translucent,
        child: Container(
          width: effectiveWidth,
          height: effectiveHeight,
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: switchHeight,
            width: switchWidth,
            decoration: BoxDecoration(
              color: backgroundColor,
              border: showBorder
                  ? Border.all(
                      color: borderColor,
                      width: CoreStrokes.hairline,
                    )
                  : null,
              borderRadius: BorderRadius.circular(CoreSpacing.space6),
            ),
            child: Stack(
              children: [
                if (_hasLabels)
                  Positioned(
                      right:
                          value ? thumbSize + thumbPadding * 1.4 : thumbPadding,
                      left:
                          value ? thumbPadding : thumbSize + thumbPadding * 1.4,
                      top: 0,
                      bottom: 0,
                      // A large label scales down; the track keeps its size.
                      // Show Hide puts its word against the far padding.
                      child: Align(
                        alignment: !_isShowHide
                            ? Alignment.center
                            : (value
                                ? Alignment.centerLeft
                                : Alignment.centerRight),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            currentLabel,
                            style: labelStyle.copyWith(color: labelColor),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )),

                // Animated thumb
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  // The border takes 1 px from each side of the Stack.
                  left: value
                      ? switchWidth -
                          thumbSize -
                          thumbPadding -
                          (showBorder ? CoreStrokes.hairline : 0)
                      : thumbPadding,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: thumbSize,
                    decoration: BoxDecoration(
                      color: thumbColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // One node for the screen reader: the label, state and tap action of
    // the switch together with its keyboard focus.
    return MergeSemantics(
      child: _SwitchFocus(
        trackSize: Size(switchWidth, switchHeight),
        onActivate:
            onChangedCallback == null ? null : () => onChangedCallback(!value),
        child: control,
      ),
    );
  }
}

class _SwitchFocus extends StatefulWidget {
  const _SwitchFocus({
    required this.trackSize,
    required this.onActivate,
    required this.child,
  });

  final Size trackSize;
  final VoidCallback? onActivate;
  final Widget child;

  @override
  State<_SwitchFocus> createState() => _SwitchFocusState();
}

class _SwitchFocusState extends State<_SwitchFocus> {
  static const double _ringWidth = 2;
  static const double _ringGap = 2;

  bool _showsRing = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).coreColors;

    // Tab reaches the switch and Enter or Space toggles it. The ring shows
    // for keyboard focus only; the library draws no press look.
    return FocusableActionDetector(
      enabled: widget.onActivate != null,
      onShowFocusHighlight: (showsRing) =>
          setState(() => _showsRing = showsRing),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onActivate?.call();
            return null;
          },
        ),
      },
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          widget.child,
          if (_showsRing)
            // Outside the track, so the switch keeps its size and look.
            IgnorePointer(
              child: Container(
                width: widget.trackSize.width,
                height: widget.trackSize.height,
                foregroundDecoration: BoxDecoration(
                  border: Border.all(
                    color: colors.outlineFocus,
                    width: _ringWidth,
                    // Clear of the On track, which is outlineFocus in light;
                    // a foregroundDecoration may draw past its box.
                    strokeAlign: 1 + 2 * _ringGap / _ringWidth,
                  ),
                  borderRadius: BorderRadius.circular(CoreSpacing.space6),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

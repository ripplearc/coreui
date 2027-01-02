import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import 'parts/word_fit.dart';

/// One choice out of a group laid out in a grid, such as the markup presets
/// "10%" and "20%" (Figma Choice Chips).
///
/// A one-line chip is a 44 dp pill in a 48 dp tap box. With a [detail] line,
/// such as a rate under a category name, the pill is 52 dp. The pill takes the
/// width it is given, so the grid cell sets it, and large text grows it.
///
/// The screen owns [selected]; a tap only calls [onTap], also on a selected
/// chip. A null [onTap] draws the disabled look.
///
/// ```dart
/// CoreChoiceChip(
///   label: 'Materials',
///   detail: '20%',
///   selected: true,
///   onTap: () => openRate(materials),
/// )
/// ```
class CoreChoiceChip extends StatefulWidget {
  /// Key of the pill, for widget-test finders.
  static const Key pillKey = Key('core_choice_chip_pill');

  /// Key of the keyboard focus ring, for widget-test finders.
  static const Key focusRingKey = Key('core_choice_chip_focus_ring');

  /// The first line, already localised. It must not be empty or only
  /// whitespace.
  final String label;

  /// An optional second line, such as the rate under a category name. Null,
  /// empty or only whitespace draws the one-line chip.
  final String? detail;

  /// Whether this chip is the chosen one.
  final bool selected;

  /// Called on tap, Enter or Space. Null disables the chip.
  final VoidCallback? onTap;

  /// Screen-reader label; null reads [label], then [detail]. It must not be
  /// empty or only whitespace.
  final String? semanticLabel;

  /// Focus node, so a screen can move focus to the chip.
  final FocusNode? focusNode;

  /// Creates a choice chip.
  const CoreChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.semanticLabel,
    this.focusNode,
  });

  @override
  State<CoreChoiceChip> createState() => _CoreChoiceChipState();
}

class _CoreChoiceChipState extends State<CoreChoiceChip> {
  static const double _ringWidth = 2;
  static const double _ringGap = 2;
  static const double _minWordFontSize = 10;
  static final RegExp _digit = RegExp(r'\p{Nd}', unicode: true);

  bool _isPressed = false;
  bool _isFocused = false;

  bool get _isEnabled => widget.onTap != null;

  bool get _showsFocusRing =>
      _isFocused &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
    FocusManager.instance.addListener(_syncFocus);
    // A new chip can take a node that already has focus.
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFocus());
  }

  @override
  void didUpdateWidget(CoreChoiceChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A node that moves between chips raises no focus change.
    if (widget.focusNode != oldWidget.focusNode) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncFocus());
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_syncFocus);
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    super.dispose();
  }

  void _syncFocus() {
    if (!mounted) return;
    final focused = FocusManager.instance.primaryFocus?.context;
    final isFocused = focused != null &&
        focused.mounted &&
        focused.findAncestorStateOfType<_CoreChoiceChipState>() == this;
    if (isFocused != _isFocused) setState(() => _isFocused = isFocused);
  }

  void _onHighlightModeChanged(FocusHighlightMode mode) {
    if (_isFocused) setState(() {});
  }

  void _onHighlightChanged(bool isPressed) {
    if (!_isEnabled) {
      // Disabling a held chip cancels the press while it rebuilds, where
      // setState throws. A disabled chip does not draw the press anyway.
      _isPressed = false;
      return;
    }
    setState(() => _isPressed = isPressed);
  }

  Widget _buildLine(String text, TextStyle style) {
    // Words stop shrinking at a size that can still be read, and fade. A text
    // with a digit keeps shrinking: CUJ 7 never cuts money.
    final fontSize = style.fontSize;
    final minScale = fontSize == null || text.contains(_digit)
        ? 0.0
        : math.min(
            1.0,
            _minWordFontSize / MediaQuery.textScalerOf(context).scale(fontSize),
          );
    return WordFit(
      minScale: minScale,
      child: Text(text, textAlign: TextAlign.center, style: style),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Here, not in the constructor: a const constructor's assert can't call
    // trim().
    assert(
      widget.label.trim().isNotEmpty,
      'CoreChoiceChip.label is empty or only whitespace',
    );
    assert(
      widget.semanticLabel?.trim().isNotEmpty ?? true,
      'CoreChoiceChip.semanticLabel is empty or only whitespace',
    );
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final secondLine = widget.detail;
    final detail =
        secondLine == null || secondLine.trim().isEmpty ? null : secondLine;
    final selected = widget.selected;
    // CUJ 7 frames cuj8-f1 and cuj8-f1cr: 44 dp on one line, 52 dp with a
    // rate under the name, and a 2 dp border on the selected chip.
    final double height = detail == null ? 44 : 52;
    final borderRadius = BorderRadius.circular(height / 2);
    final textColor = !_isEnabled
        ? colors.textDisable
        : selected
            ? colors.textLink
            : colors.textDark;
    final borderColor = !_isEnabled
        ? colors.lineLight
        : selected
            ? colors.textLink
            : colors.lineMid;
    // A press greys the pill even when it is selected, as the Markup sheet's
    // chip in the app does.
    final fill = _isEnabled && _isPressed
        ? colors.backgroundGrayMid
        : selected
            ? colors.chipBlue
            : colors.pageBackground;

    Widget pill = DecoratedBox(
      key: CoreChoiceChip.pillKey,
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: borderColor, width: selected ? 2 : 1),
        borderRadius: borderRadius,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Center(
          heightFactor: 1,
          child: Padding(
            // 8 dp at the sides: a 200 % "$ amount" wraps between its words
            // in a 121 dp grid cell. With a rate, 4 dp above and below keeps
            // the 20 and 24 dp lines inside 52 dp.
            padding: EdgeInsets.symmetric(
              horizontal: CoreSpacing.space2,
              vertical:
                  detail == null ? CoreSpacing.space2 : CoreSpacing.space1,
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLine(
                    widget.label,
                    (selected && detail == null
                            ? typography.bodyMediumSemiBold
                            : typography.bodyMediumRegular)
                        .copyWith(color: textColor),
                  ),
                  // 16 dp, as on the Markup sheet's chip in the app. The CUJ 7
                  // frames draw the rate at 14 dp.
                  if (detail != null)
                    _buildLine(
                      detail,
                      typography.bodyLargeSemiBold.copyWith(color: textColor),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (_showsFocusRing) {
      pill = DecoratedBox(
        key: CoreChoiceChip.focusRingKey,
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          // The ring CoreSwitch draws, painted outside the chip's size. It
          // sits clear of the pill because the light theme's selected border
          // has the ring's colour.
          border: Border.all(
            color: colors.outlineFocus,
            width: _ringWidth,
            strokeAlign: 1 + 2 * _ringGap / _ringWidth,
          ),
        ),
        child: pill,
      );
    }

    return Semantics(
      container: true,
      button: true,
      enabled: _isEnabled,
      selected: selected,
      label: widget.semanticLabel ??
          (detail == null ? widget.label : '${widget.label} $detail'),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          focusNode: widget.focusNode,
          onHighlightChanged: _onHighlightChanged,
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(colors.transparent),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: CoreSpacing.space12,
              minHeight: CoreSpacing.space12,
            ),
            child: Center(heightFactor: 1, child: pill),
          ),
        ),
      ),
    );
  }
}

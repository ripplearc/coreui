import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../ripplearc_coreui.dart';
import '../pressed_layer.dart';

/// One unit of a [CoreUnitSwitch]: the answer written in that unit.
@immutable
class CoreUnitOption {
  /// Creates a [CoreUnitOption].
  const CoreUnitOption({required this.label, required this.semanticsLabel});

  /// The value with its unit, as drawn: `240ft²`. A unit with an empty label
  /// is left out of the switch.
  final String label;

  /// What a screen reader says for the unit, in words: `240 square feet`.
  ///
  /// Required: localisation is the consumer's responsibility, and a unit sign
  /// such as `ft²` does not read well aloud. When it is empty, [label] is read.
  final String semanticsLabel;

  @override
  bool operator ==(Object other) =>
      other is CoreUnitOption &&
      other.label == label &&
      other.semanticsLabel == semanticsLabel;

  @override
  int get hashCode => Object.hash(label, semanticsLabel);
}

/// One answer in two or more units, side by side on a grey track. The unit
/// the answer is shown in is checked: a white shape, a ✓ and a teal value. A
/// tap on another unit asks to show the answer in it.
///
/// This is a **controlled** widget: a tap reports the unit through
/// [onChanged], and the check moves once the parent passes the new
/// [selectedIndex]. It is its own part of the design library, not a form of
/// [CoreSelectButton].
///
/// The switch is as wide as its units. When they do not fit it takes the
/// width it is given and scrolls sideways, and it scrolls by itself so that
/// the checked unit is whole: when it first shows, when the check moves, and
/// when its width changes. New [units] start again from the first one.
///
/// Every unit keeps the room for the ✓, so moving the check moves no unit.
/// There is no disabled look: an answer that has no other unit has no switch,
/// and fewer than two [units] with a label draw nothing.
///
/// Place it beside the result title with [CoreDisplayArea.labelTrailing]:
/// ```dart
/// CoreDisplayArea(
///   label: 'Volume',
///   value: '2.96yd³',
///   labelTrailing: CoreUnitSwitch(
///     semanticsLabel: l10n.showTheAnswerIn,
///     units: const [
///       CoreUnitOption(label: '80ft³', semanticsLabel: '80 cubic feet'),
///       CoreUnitOption(label: '2.96yd³', semanticsLabel: '2.96 cubic yards'),
///     ],
///     selectedIndex: 1,
///     onChanged: (index) => bloc.add(UnitPicked(index)),
///   ),
/// )
/// ```
class CoreUnitSwitch extends StatefulWidget {
  /// Creates a unit switch.
  const CoreUnitSwitch({
    super.key,
    required this.units,
    required this.selectedIndex,
    required this.onChanged,
    required this.semanticsLabel,
  });

  /// The units, in the order they are drawn. One with an empty label is left
  /// out, and the others keep their index.
  final List<CoreUnitOption> units;

  /// The index in [units] of the unit the answer is shown in, or null when
  /// none of them is. An index that names no drawn unit checks none.
  final int? selectedIndex;

  /// Called with the index of a unit that is not checked when it is tapped.
  /// A tap on the checked unit does not call it.
  final ValueChanged<int> onChanged;

  /// The name of the group of units for screen readers: "Show the answer in".
  ///
  /// Required: localisation is the consumer's responsibility. When it is empty
  /// the group has no name, and the units are read as before.
  final String semanticsLabel;

  /// The [Key] of the tap area of the unit at [index], at least 48 x 48 dp:
  /// `calc_unit_<index>`.
  static Key unitTestKey(int index) => ValueKey('calc_unit_$index');

  /// Key of the 36 dp face of the unit at [index], where the white shape of a
  /// checked unit, the pressed layer and the focus ring are drawn.
  static Key faceKey(int index) => Key('core_unit_switch_face_$index');

  /// Key of the grey track behind the units.
  static const Key trackKey = Key('core_unit_switch_track');

  /// Key of the white shape while it slides from one unit to another. It is
  /// in the tree only then.
  static const Key slidingShapeKey = Key('core_unit_switch_sliding_shape');

  int? get _checkedIndex {
    final index = selectedIndex;
    if (index == null || index < 0 || index >= units.length) return null;
    return index;
  }

  @override
  State<CoreUnitSwitch> createState() => _CoreUnitSwitchState();
}

class _CoreUnitSwitchState extends State<CoreUnitSwitch>
    with SingleTickerProviderStateMixin {
  static const Duration _moveDuration = Duration(milliseconds: 180);
  static const Curve _moveCurve = Curves.ease;
  static const double _trackInset =
      (CoreSpacing.space12 - CoreSpacing.space10 - CoreSpacing.space1) / 2;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _rowKey = GlobalKey();
  late final AnimationController _slide;
  late List<GlobalKey> _boxKeys;
  RectTween? _slidePath;
  double? _viewportWidth;
  double? _maxScroll;

  @override
  void initState() {
    super.initState();
    _boxKeys = _newBoxKeys();
    _slide = AnimationController(vsync: this, duration: _moveDuration)
      ..addStatusListener((status) {
        if (status.isCompleted) setState(() => _slidePath = null);
      });
  }

  @override
  void didUpdateWidget(CoreUnitSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasNewUnits = !listEquals(oldWidget.units, widget.units);
    if (!hasNewUnits && oldWidget.selectedIndex == widget.selectedIndex) return;

    if (hasNewUnits) {
      _slidePath = null;
      _boxKeys = _newBoxKeys();
    } else {
      _slideFrom(oldWidget._checkedIndex);
    }
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _revealSelected(fromStart: hasNewUnits, animate: !hasNewUnits),
    );
  }

  @override
  void dispose() {
    _slide.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<GlobalKey> _newBoxKeys() =>
      List.generate(widget.units.length, (_) => GlobalKey());

  RenderBox? _faceBox(int? index) {
    if (index == null) return null;
    final box = _boxKeys[index].currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  Rect? _faceRect(int? index) {
    final box = _faceBox(index);
    final row = _rowKey.currentContext?.findRenderObject();
    if (box == null || row == null) return null;
    return box.localToGlobal(Offset.zero, ancestor: row) & box.size;
  }

  void _slideFrom(int? oldIndex) {
    final begin = _slidePath?.transform(_moveCurve.transform(_slide.value)) ??
        _faceRect(oldIndex);
    final end = _faceRect(widget._checkedIndex);
    if (begin == null ||
        end == null ||
        MediaQuery.disableAnimationsOf(context)) {
      _slidePath = null;
      return;
    }
    _slidePath = RectTween(begin: begin, end: end);
    _slide.forward(from: 0);
  }

  void _revealSelected({required bool fromStart, required bool animate}) {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    var target = fromStart ? position.minScrollExtent : position.pixels;
    final face = _faceBox(widget._checkedIndex);
    if (face != null) {
      final viewport = RenderAbstractViewport.of(face);
      final withTrackPadding = const EdgeInsets.symmetric(
        horizontal: CoreSpacing.space1,
      ).inflateRect(Offset.zero & face.size);
      double offsetAt(double alignment) => viewport
          .getOffsetToReveal(face, alignment, rect: withTrackPadding)
          .offset;
      // The start edge wins for a unit wider than the row, so that its first
      // digits show.
      target = math.min(math.max(target, offsetAt(1)), offsetAt(0));
    }
    target = target.clamp(position.minScrollExtent, position.maxScrollExtent);
    if (target == position.pixels) return;
    if (animate && !MediaQuery.disableAnimationsOf(context)) {
      position.animateTo(target, duration: _moveDuration, curve: _moveCurve);
    } else {
      position.jumpTo(target);
    }
  }

  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;
    if (metrics.viewportDimension != _viewportWidth ||
        metrics.maxScrollExtent != _maxScroll) {
      _viewportWidth = metrics.viewportDimension;
      _maxScroll = metrics.maxScrollExtent;
      _revealSelected(fromStart: false, animate: false);
    }
    return true;
  }

  void _onUnitTap(int index) {
    if (index == widget.selectedIndex) {
      _revealSelected(fromStart: false, animate: true);
    } else {
      widget.onChanged(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final drawnUnits =
        widget.units.indexed.where((entry) => entry.$2.label.isNotEmpty);
    if (drawnUnits.length < 2) return const SizedBox.shrink();

    final colors = AppColorsExtension.of(context);
    final slidePath = _slidePath;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: widget.semanticsLabel,
      child: Stack(
        children: [
          Positioned.fill(
            top: _trackInset,
            bottom: _trackInset,
            child: DecoratedBox(
              key: CoreUnitSwitch.trackKey,
              decoration: BoxDecoration(
                color: colors.lineLight,
                borderRadius: _Unit.roundEnds,
              ),
            ),
          ),
          ClipRRect(
            borderRadius: _Unit.roundEnds,
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: _onMetricsChanged,
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: CoreSpacing.space1,
                ),
                child: Stack(
                  children: [
                    if (slidePath != null)
                      AnimatedBuilder(
                        animation: _slide,
                        builder: (context, child) => Positioned.fromRect(
                          rect: slidePath.transform(
                                _moveCurve.transform(_slide.value),
                              ) ??
                              Rect.zero,
                          child: DecoratedBox(
                            key: CoreUnitSwitch.slidingShapeKey,
                            decoration: _Unit.checkedShape(colors),
                          ),
                        ),
                      ),
                    Row(
                      key: _rowKey,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (index, unit) in drawnUnits)
                          _Unit(
                            key: CoreUnitSwitch.unitTestKey(index),
                            boxKey: _boxKeys[index],
                            faceKey: CoreUnitSwitch.faceKey(index),
                            unit: unit,
                            isSelected: index == widget.selectedIndex,
                            isShapeSliding: slidePath != null,
                            onTap: () => _onUnitTap(index),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Unit extends StatefulWidget {
  const _Unit({
    super.key,
    required this.boxKey,
    required this.faceKey,
    required this.unit,
    required this.isSelected,
    required this.isShapeSliding,
    required this.onTap,
  });

  static const BorderRadius roundEnds =
      BorderRadius.all(Radius.circular(CoreSpacing.space64));

  static BoxDecoration checkedShape(AppColorsExtension colors) => BoxDecoration(
        color: colors.pageBackground,
        borderRadius: roundEnds,
        boxShadow: CoreShadows.small,
      );

  final GlobalKey boxKey;
  final Key faceKey;
  final CoreUnitOption unit;
  final bool isSelected;
  final bool isShapeSliding;
  final VoidCallback onTap;

  @override
  State<_Unit> createState() => _UnitState();
}

class _UnitState extends State<_Unit> {
  static const double _faceHeight = CoreSpacing.space9;
  static const double _focusWidth = 2;

  bool _isPressed = false;
  bool _showsFocus = false;

  void _setPressed(bool isPressed) => setState(() => _isPressed = isPressed);

  Object? _activate(Intent _) {
    widget.onTap();
    return null;
  }

  BoxDecoration _faceDecoration(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    if (widget.isSelected) {
      return widget.isShapeSliding
          ? const BoxDecoration()
          : _Unit.checkedShape(colors);
    }
    return BoxDecoration(
      color: _isPressed ? pressedLayer(context) : null,
      borderRadius: _Unit.roundEnds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    final unit = widget.unit;
    return Semantics(
      container: true,
      checked: widget.isSelected,
      inMutuallyExclusiveGroup: true,
      label: unit.semanticsLabel.isEmpty ? unit.label : unit.semanticsLabel,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (showsFocus) =>
            setState(() => _showsFocus = showsFocus),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
          ButtonActivateIntent:
              CallbackAction<ButtonActivateIntent>(onInvoke: _activate),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: (CoreSpacing.space12 - _faceHeight) / 2,
            ),
            child: KeyedSubtree(
              key: widget.boxKey,
              child: Container(
                key: widget.faceKey,
                constraints: const BoxConstraints(
                  // The design draws a unit at least 44 wide, but a tap area
                  // needs 48.
                  minWidth: CoreSpacing.space12,
                  minHeight: _faceHeight,
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: CoreSpacing.space2),
                decoration: _faceDecoration(context),
                foregroundDecoration: _showsFocus
                    ? BoxDecoration(
                        borderRadius: _Unit.roundEnds,
                        border: Border.all(
                          color: colors.lineHighlight,
                          width: _focusWidth,
                        ),
                      )
                    : null,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: CoreIconSize.size12,
                      child: widget.isSelected
                          ? CoreIconWidget(
                              icon: CoreIcons.check12,
                              size: CoreIconSize.size12,
                              color: colors.iconDark,
                            )
                          : null,
                    ),
                    const SizedBox(width: CoreSpacing.space1),
                    ExcludeSemantics(
                      child: Text(
                        unit.label,
                        maxLines: 1,
                        softWrap: false,
                        style: typography.bodyMediumSemiBold.copyWith(
                          color: widget.isSelected
                              ? colors.textLink
                              : colors.textHeadline,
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

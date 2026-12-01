import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A comprehensive keyboard widget for calculator input with unit selection, operators, and function keys.
///
/// ## Group swipe
/// A horizontal swipe on the function-key strip selects the previous (swipe
/// right) or next (swipe left) group in [allGroups] through [onGroupSelected],
/// wrapping at either end. One gesture selects one group, a drag shorter than
/// [groupSwipeThreshold] is ignored, and a tap on a key never counts as a
/// swipe. The "View all" sheet stays the non-gesture equivalent, and the
/// keyboard holds no group order of its own: a reorder made in that sheet
/// reaches the consumer through [onGroupsReordered].
///
/// ## Test keys
/// Every key carries a stable [Key] for Patrol and widget tests. Digits,
/// operators, units and controls take `calc_key_<enum name>` from
/// [DigitTypeX.testKey], [OperatorTypeX.testKey], [UnitTypeX.testKey] and
/// [ControlActionX.testKey]; the result button carries
/// [CoreResultButton.testKey]; a function key carries
/// [KeyType.resolvedTestKey] — `calc_key_<id>` unless [KeyType.testKey] is
/// set — on the strip and in the "View all" sheet alike.
class CoreKeyboard extends StatefulWidget {
  /// Creates the calculator keyboard. The caller keeps [currentGroup] and
  /// [currentUnitSystem] and updates them from their callbacks.
  const CoreKeyboard({
    super.key,
    required this.currentGroup,
    required this.allGroups,
    required this.onDigitPressed,
    required this.onUnitSelected,
    required this.onOperatorPressed,
    required this.onControlAction,
    required this.onResultTapped,
    required this.onGroupSelected,
    required this.onKeyTapped,
    required this.onUnitSystemChanged,
    this.result = const ResultType(label: '='),
    this.currentUnitSystem = UnitSystem.imperial,
    this.groupAccentColors = const {},
    this.customResultLabel,
    this.semantics = CoreKeyboardSemantics.english,
    this.labels = CoreKeyboardLabels.english,
    this.parenEnabled = true,
    this.resultEnabled = true,
    this.parenSemanticLabel,
    this.parenSemanticHint,
    this.onCollapseChanged,
    this.onGroupsReordered,
    this.reorderSemanticsLabelBuilder,
  });

  /// Minimum horizontal travel for a drag on the function-key strip to count
  /// as a group swipe; anything shorter is ignored so a wobbly tap never
  /// changes the group.
  static const double groupSwipeThreshold = CoreSpacing.space16;

  /// The group whose keys fill the function-key strip. When it is not in
  /// [allGroups] the strip shows the first group.
  final GroupNameType currentGroup;

  /// Every function group, in the order the swipe and the "View all" sheet
  /// use.
  final List<FunctionGroup> allGroups;

  /// Called with the digit when a digit key is tapped.
  final ValueChanged<DigitType> onDigitPressed;

  /// Called with the unit when a unit key is tapped.
  final ValueChanged<UnitType> onUnitSelected;

  /// Called with the operator when an operator key is tapped.
  final ValueChanged<OperatorType> onOperatorPressed;

  /// Called with the action when clear all, delete or `( )` is tapped.
  /// The keyboard draws no more-options key.
  final ValueChanged<ControlAction> onControlAction;

  /// Called when the result key is tapped.
  final VoidCallback onResultTapped;

  /// Called with a group's name after a swipe on the strip or a tap on a
  /// group in the "View all" sheet, which then closes.
  final ValueChanged<GroupNameType> onGroupSelected;

  /// Called with the key when a function key is tapped, on the strip or in
  /// the "View all" sheet, which then closes. The key's own
  /// [KeyType.action] runs right after.
  final ValueChanged<KeyType> onKeyTapped;

  /// Names the result; the result key shows that name in capitals. The
  /// keyboard computes nothing; the caller does that in [onResultTapped].
  /// Defaults to `=`.
  final ResultType result;

  /// Picks the unit keys: Yards, Feet and Inch for imperial (the default),
  /// or M, CM and MM for metric. The `/` key shows in both.
  final UnitSystem currentUnitSystem;

  /// Called with the new system when the switch in the "View all" sheet is
  /// flipped.
  final ValueChanged<UnitSystem> onUnitSystemChanged;

  /// Colour of each group's dot. A group with no entry gets
  /// `keyboardFunctions` on the strip and `keyboardUnits` in the sheet.
  final Map<GroupNameType, Color> groupAccentColors;

  /// Replaces [result]'s label on the result key and is shown as written,
  /// such as "Update". An empty string counts as null.
  final String? customResultLabel;

  /// The screen-reader strings of every key, the drag handle, the "View all"
  /// button and the sheet it opens. Defaults to
  /// [CoreKeyboardSemantics.english]; an app passes its own localised set.
  final CoreKeyboardSemantics semantics;

  /// The visible words of the strip and the sheet it opens that are not a
  /// key's face. Defaults to [CoreKeyboardLabels.english]; an app passes its
  /// own localised set.
  final CoreKeyboardLabels labels;

  /// Whether the `( )` key bottom-left answers taps. `false` dims it and drops
  /// its tap action, which is how the value editor keeps a bracket out of a
  /// single number. The key's face never changes either way.
  final bool parenEnabled;

  /// Whether the result key answers taps. `false` dims it, drops its tap
  /// action and reads it as disabled, which is how the value editor holds its
  /// commit key while the app is still answering a commit. The key's face
  /// never changes either way.
  final bool resultEnabled;

  /// Screen-reader label of the `( )` key, in place of the one
  /// [CoreKeyboardSemantics.controlLabel] builds for [ControlAction.paren].
  final String? parenSemanticLabel;

  /// Screen-reader hint of the `( )` key, in place of the one
  /// [CoreKeyboardSemantics.controlHint] builds for [ControlAction.paren].
  /// Withheld while the key is disabled.
  final String? parenSemanticHint;

  /// Called with true when a drag or tap on the handle hides the keys, and
  /// with false when one shows them again.
  final ValueChanged<bool>? onCollapseChanged;

  /// Called when the user drags a group to a new position in the "View all"
  /// sheet, with its old index and its final index; both are in range for
  /// [allGroups]. The consumer reorders [allGroups] — in place or as a new
  /// list — and rebuilds; the sheet re-renders while open whenever
  /// [allGroups] or the order of its groups changes.
  final void Function(int oldIndex, int newIndex)? onGroupsReordered;

  /// Builds the screen-reader label of a group's drag handle in the "View
  /// all" sheet from the group label, in place of
  /// [CoreKeyboardSemantics.reorderHandle].
  final String Function(String groupLabel)? reorderSemanticsLabelBuilder;

  @override
  State<CoreKeyboard> createState() => _CoreKeyboardState();
}

class _CoreKeyboardState extends State<CoreKeyboard>
    with SingleTickerProviderStateMixin {
  static const double _dragIndicatorHeight = CoreSpacing.space2;
  static const double _dragIndicatorWidth = CoreSpacing.space8;

  bool _isCollapsed = false;
  double _groupSwipeDistance = 0;
  _FunctionsSheetHostState? _openFunctionsSheet;
  List<GroupNameType> _groupOrder = const [];

  late final AnimationController _controller;
  final GlobalKey _contentKey = GlobalKey();
  double _contentHeight = 300.0;

  @override
  void initState() {
    super.initState();
    _groupOrder = _orderOf(widget.allGroups);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CoreKeyboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final order = _orderOf(widget.allGroups);
    final groupsChanged = !identical(widget.allGroups, oldWidget.allGroups) ||
        !listEquals(order, _groupOrder);
    _groupOrder = order;
    final sheet = _openFunctionsSheet;
    if (groupsChanged && sheet != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => sheet.refresh());
    }
  }

  static List<GroupNameType> _orderOf(List<FunctionGroup> groups) =>
      [for (final group in groups) group.name];

  void _handleGroupSwipeUpdate(DragUpdateDetails details) {
    _groupSwipeDistance += details.delta.dx;
  }

  void _handleGroupSwipeEnd(DragEndDetails details) {
    final distance = _groupSwipeDistance;
    _groupSwipeDistance = 0;
    if (distance.abs() < CoreKeyboard.groupSwipeThreshold) return;
    _selectNeighborGroup(forward: distance < 0);
  }

  void _handleGroupSwipeCancel() {
    _groupSwipeDistance = 0;
  }

  void _selectNeighborGroup({required bool forward}) {
    final groups = widget.allGroups;
    if (groups.length < 2) return;
    final current = groups.indexWhere((g) => g.name == widget.currentGroup);
    final step = forward ? 1 : groups.length - 1;
    final next = ((current < 0 ? 0 : current) + step) % groups.length;
    widget.onGroupSelected(groups[next].name);
  }

  void _updateContentHeight() {
    final RenderBox? renderBox =
        _contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.size.height > 0) {
      _contentHeight = renderBox.size.height;
    }
  }

  void _collapse() {
    _controller.animateTo(0.0, curve: Curves.easeOutCubic);
    if (!_isCollapsed) {
      setState(() => _isCollapsed = true);
      widget.onCollapseChanged?.call(true);
    }
  }

  void _expand() {
    _controller.animateTo(1.0, curve: Curves.easeOutCubic);
    if (_isCollapsed) {
      setState(() => _isCollapsed = false);
      widget.onCollapseChanged?.call(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.allGroups.firstWhere(
      (g) => g.name == widget.currentGroup,
      orElse: () => widget.allGroups.isNotEmpty
          ? widget.allGroups.first
          : const FunctionGroup(
              name: GroupNameType(
                id: "Basic Geometry",
                label: "Basic Geometry",
              ),
              keys: []),
    );
    final colors = Theme.of(context).coreColors;
    final accent = widget.groupAccentColors[widget.currentGroup] ??
        colors.keyboardFunctions;

    return Container(
      decoration: BoxDecoration(
          color: colors.pageBackground,
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(CoreSpacing.space8)),
          boxShadow: CoreShadows.sticky),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final functionStripSpacing = CoreSpacing.space3;
            const double horizontalPadding = CoreSpacing.space3;
            const double verticalPadding = CoreSpacing.space3;
            final double maxHeightSpacing = CoreSpacing.space2;
            const int columnCount = 5;
            const double maxButtonSize = CoreSpacing.space20;
            const double minButtonSize = CoreSpacing.space10;
            const double minSpacing = CoreSpacing.space1;
            final availableWidth = constraints.maxWidth;
            final widthForContent = availableWidth - (horizontalPadding * 2);

            final double idealTotalWidth = (maxButtonSize * columnCount) +
                (minSpacing * (columnCount - 1));

            double finalButtonWidth;
            double finalSpacing;

            if (widthForContent > idealTotalWidth) {
              finalButtonWidth = maxButtonSize;
              finalSpacing =
                  (widthForContent - (finalButtonWidth * columnCount)) /
                      (columnCount - 1);
            } else {
              finalSpacing = minSpacing;
              finalButtonWidth =
                  (widthForContent - (finalSpacing * (columnCount - 1))) /
                      columnCount;

              if (finalButtonWidth < minButtonSize) {
                finalButtonWidth = minButtonSize;
              }
            }

            // Fixed at design-token value until PR-116 makes height dynamic.
            final double finalButtonHeight = CoreSpacing.space14;

            return Container(
              padding: const EdgeInsets.fromLTRB(horizontalPadding,
                  verticalPadding, horizontalPadding, verticalPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: widget.semantics.dragHandle,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragStart: (details) {
                        _updateContentHeight();
                      },
                      onVerticalDragUpdate: (details) {
                        _controller.value -= details.delta.dy / _contentHeight;
                      },
                      onVerticalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity > 300) {
                          _collapse();
                        } else if (velocity < -300) {
                          _expand();
                        } else if (_controller.value < 0.5) {
                          _collapse();
                        } else {
                          _expand();
                        }
                      },
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: () {
                            if (_isCollapsed) {
                              _expand();
                            } else {
                              _collapse();
                            }
                          },
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              return Container(
                                width: double.infinity,
                                padding: EdgeInsets.only(
                                    top: CoreSpacing.space1,
                                    bottom: CoreSpacing.space1 *
                                        (1.0 - _controller.value)),
                                child: Center(
                                  child: CustomPaint(
                                    size: const Size(_dragIndicatorWidth,
                                        _dragIndicatorHeight),
                                    painter: _CurvedDragHandlePainter(
                                      color: colors.lineDarkOutline,
                                      collapseProgress: 1.0 - _controller.value,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizeTransition(
                    sizeFactor: _controller,
                    alignment: AlignmentDirectional.topStart,
                    child: Container(
                      key: _contentKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onHorizontalDragUpdate: _handleGroupSwipeUpdate,
                            onHorizontalDragEnd: _handleGroupSwipeEnd,
                            onHorizontalDragCancel: _handleGroupSwipeCancel,
                            child: _FunctionKeyStrip(
                              group: group,
                              onKeyTapped: widget.onKeyTapped,
                              accentColor: accent,
                              semantics: widget.semantics,
                              labels: widget.labels,
                              onViewAll: () => _showFunctionsSheet(context),
                            ),
                          ),
                          SizedBox(height: functionStripSpacing),
                          _buildColumnLayout(
                            context,
                            buttonWidth: finalButtonWidth,
                            buttonHeight: finalButtonHeight,
                            buttonSpacing: finalSpacing,
                            heightSpacing: min(finalSpacing, maxHeightSpacing),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildColumnLayout(
    BuildContext context, {
    required double buttonWidth,
    required double buttonHeight,
    required double buttonSpacing,
    required double heightSpacing,
  }) {
    const imperialUnitsOrder = [UnitType.yards, UnitType.feet, UnitType.inch];
    const metricUnitsOrder = [
      UnitType.meter,
      UnitType.centimeter,
      UnitType.millimeter
    ];
    final activeUnits = widget.currentUnitSystem == UnitSystem.imperial
        ? imperialUnitsOrder
        : metricUnitsOrder;

    return Column(
      children: [
        _buildGridRow(
          children: [
            CoreControlButton(
              action: ControlAction.clearAll,
              onControlAction: widget.onControlAction,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreUnitButton(
              unit: UnitType.divideSymbol,
              onUnitSelected: widget.onUnitSelected,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreOperatorButton(
              operatorType: OperatorType.percent,
              onOperatorPressed: widget.onOperatorPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreOperatorButton(
              operatorType: OperatorType.divide,
              onOperatorPressed: widget.onOperatorPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreControlButton(
              action: ControlAction.delete,
              onControlAction: widget.onControlAction,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
          ],
          spacing: buttonSpacing,
        ),
        SizedBox(height: heightSpacing),
        _buildGridRow(
          children: [
            CoreUnitButton(
              unit: activeUnits[0],
              onUnitSelected: widget.onUnitSelected,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.seven,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.eight,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.nine,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreOperatorButton(
              operatorType: OperatorType.multiply,
              onOperatorPressed: widget.onOperatorPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
          ],
          spacing: buttonSpacing,
        ),
        SizedBox(height: heightSpacing),
        _buildGridRow(
          children: [
            CoreUnitButton(
              unit: activeUnits[1],
              onUnitSelected: widget.onUnitSelected,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.four,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.five,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.six,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreOperatorButton(
              operatorType: OperatorType.subtract,
              onOperatorPressed: widget.onOperatorPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
          ],
          spacing: buttonSpacing,
        ),
        SizedBox(height: heightSpacing),
        _buildGridRow(
          children: [
            CoreUnitButton(
              unit: activeUnits[2],
              onUnitSelected: widget.onUnitSelected,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.one,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.two,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreDigitInput(
              digit: DigitType.three,
              onDigitPressed: widget.onDigitPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
            CoreOperatorButton(
              operatorType: OperatorType.add,
              onOperatorPressed: widget.onOperatorPressed,
              semantics: widget.semantics,
              width: buttonWidth,
              height: buttonHeight,
            ),
          ],
          spacing: buttonSpacing,
        ),
        SizedBox(height: heightSpacing),
        _buildBottomRow(
          buttonWidth: buttonWidth,
          buttonHeight: buttonHeight,
          buttonSpacing: buttonSpacing,
        ),
      ],
    );
  }

  Widget _buildGridRow({
    required List<Widget> children,
    required double spacing,
  }) {
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i < children.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }

  Widget _buildBottomRow({
    required double buttonWidth,
    required double buttonHeight,
    required double buttonSpacing,
  }) {
    return Row(
      children: [
        CoreControlButton(
          action: ControlAction.paren,
          onControlAction: widget.onControlAction,
          enabled: widget.parenEnabled,
          semanticLabel: widget.parenSemanticLabel,
          semanticHint: widget.parenSemanticHint,
          semantics: widget.semantics,
          width: buttonWidth,
          height: buttonHeight,
        ),
        SizedBox(width: buttonSpacing),
        CoreDigitInput(
          digit: DigitType.zero,
          onDigitPressed: widget.onDigitPressed,
          semantics: widget.semantics,
          width: buttonWidth,
          height: buttonHeight,
        ),
        SizedBox(width: buttonSpacing),
        CoreDigitInput(
          digit: DigitType.decimal,
          onDigitPressed: widget.onDigitPressed,
          semantics: widget.semantics,
          width: buttonWidth,
          height: buttonHeight,
        ),
        SizedBox(width: buttonSpacing),
        CoreResultButton(
          resultType: widget.result,
          customLabel: widget.customResultLabel,
          onTap: widget.onResultTapped,
          enabled: widget.resultEnabled,
          semantics: widget.semantics,
          width: buttonWidth + buttonWidth + buttonSpacing,
          height: buttonHeight,
        ),
      ],
    );
  }

  void _showFunctionsSheet(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.pageBackground,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(CoreSpacing.space6)),
      ),
      builder: (context) {
        return _FunctionsSheetHost(
          onAttach: (sheet) => _openFunctionsSheet = sheet,
          onDetach: () => _openFunctionsSheet = null,
          builder: (context) => CoreFunctionKeyBottomSheet(
            groups: widget.allGroups,
            groupAccentColors: widget.groupAccentColors,
            selectedGroup: widget.currentGroup,
            onGroupSelected: (groupName) {
              widget.onGroupSelected(groupName);
              Navigator.of(context).pop();
            },
            onKeyTapped: (key) {
              widget.onKeyTapped(key);
              Navigator.of(context).pop();
            },
            onGroupsReordered: widget.onGroupsReordered,
            reorderSemanticsLabelBuilder: widget.reorderSemanticsLabelBuilder,
            semantics: widget.semantics,
            labels: widget.labels,
            currentUnitSystem: widget.currentUnitSystem,
            onUnitSystemChanged: (system) {
              widget.onUnitSystemChanged(system);
            },
          ),
        );
      },
    );
  }
}

class _FunctionsSheetHost extends StatefulWidget {
  const _FunctionsSheetHost({
    required this.onAttach,
    required this.onDetach,
    required this.builder,
  });

  final ValueChanged<_FunctionsSheetHostState> onAttach;
  final VoidCallback onDetach;
  final WidgetBuilder builder;

  @override
  State<_FunctionsSheetHost> createState() => _FunctionsSheetHostState();
}

class _FunctionsSheetHostState extends State<_FunctionsSheetHost> {
  @override
  void initState() {
    super.initState();
    widget.onAttach(this);
  }

  @override
  void dispose() {
    widget.onDetach();
    super.dispose();
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

class _FunctionKeyStrip extends StatelessWidget {
  final FunctionGroup group;
  final ValueChanged<KeyType> onKeyTapped;
  final Color accentColor;
  final CoreKeyboardSemantics semantics;
  final CoreKeyboardLabels labels;
  final VoidCallback onViewAll;

  const _FunctionKeyStrip({
    required this.group,
    required this.onKeyTapped,
    required this.accentColor,
    required this.semantics,
    required this.labels,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    if (group.keys.isEmpty) {
      return const SizedBox.shrink();
    }
    final typography = AppTypographyExtension.of(context);
    final colors = AppColorsExtension.of(context);

    return LayoutBuilder(builder: (context, constraints) {
      const int columnCount = 4;
      const double horizontalPadding = CoreSpacing.space3;

      final availableWidth = constraints.maxWidth;
      final widthForContent = availableWidth - (horizontalPadding * 2);

      const double targetKeyHeight = 48.0;
      const double spacing = CoreSpacing.space1;

      final double columnWidth =
          (widthForContent - (spacing * (columnCount - 1))) / columnCount;
      final double finalAspectRatio = columnWidth / targetKeyHeight;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        labels.groupHeader(group.name.label),
                        style: typography.bodySmallMedium.copyWith(
                          color: colors.textHeadline,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: CoreSpacing.space2),
                    Container(
                      width: CoreSpacing.space2,
                      height: CoreSpacing.space2,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  minimumSize:
                      const Size(CoreSpacing.space10, CoreSpacing.space12),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                // Inside the button, so its node keeps the enabled and
                // focusable flags; excluded, so the visible "View all" does
                // not join the label the app supplied.
                child: Semantics(
                  excludeSemantics: true,
                  label: semantics.viewAllLabel,
                  hint: semantics.viewAllHint,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        labels.viewAll,
                        style: typography.bodySmallMedium
                            .copyWith(color: colors.buttonSurface),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(width: CoreSpacing.space1),
                      Icon(
                        Icons.chevron_right,
                        size: CoreSpacing.space4,
                        color: colors.buttonSurface,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: 4,
            crossAxisSpacing: CoreSpacing.space1,
            mainAxisSpacing: CoreSpacing.space1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: finalAspectRatio,
            children: group.keys.map((key) {
              return FunctionKeyTile(
                keyType: key,
                onTap: () {
                  onKeyTapped(key);
                  key.action?.call();
                },
                hasPadding: true,
              );
            }).toList(),
          ),
        ],
      );
    });
  }
}

class _CurvedDragHandlePainter extends CustomPainter {
  final Color color;
  final double collapseProgress;

  _CurvedDragHandlePainter({
    required this.color,
    this.collapseProgress = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final path = Path();

    final startY = size.height * 0.2 + (size.height * 0.6 * collapseProgress);
    final controlY = size.height - (size.height * collapseProgress);

    path.moveTo(0, startY);
    path.quadraticBezierTo(
      size.width / 2,
      controlY,
      size.width,
      startY,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CurvedDragHandlePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.collapseProgress != collapseProgress;
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// A horizontal tab selection component that displays multiple options
/// with smooth animated transitions between selections.
///
/// This is a **controlled** widget — the parent is responsible for tracking
/// the selected index and passing it via [selectedIndex]. When the user taps
/// a tab, [onChanged] is called with the new index, and the parent should
/// update [selectedIndex] accordingly to reflect the change visually.
///
/// The control is as wide as its labels unless [fullWidth] is true. Pass
/// [groupSemanticsLabel] when the tabs are a choice of one, so that screen
/// readers report them as one radio group.
///
/// Example:
/// ```dart
/// CoreSelectButton(
///   tabs: ['Tab 1', 'Tab 2', 'Tab 3'],
///   selectedIndex: _selectedIndex,
///   onChanged: (index) => setState(() => _selectedIndex = index),
/// )
/// ```
class CoreSelectButton extends StatelessWidget {
  /// The list of tab labels to display.
  final List<String> tabs;

  /// The index of the currently selected tab (0-based).
  ///
  /// This is a controlled property — the parent must update this value
  /// in response to [onChanged] to reflect the new selection visually.
  final int selectedIndex;

  /// Called when the user taps a tab. The tapped tab's index is passed
  /// as the argument. If null, taps are still registered but have no effect.
  final ValueChanged<int>? onChanged;

  /// Whether the control takes the width it is given, with every tab as wide as
  /// the others. When a label does not fit its share, every tab takes the width
  /// of the longest one and the row scrolls sideways, showing the chosen tab
  /// when the control first appears, and again when the choice, the width, the
  /// text size, the tab labels or the text direction change. Defaults to false.
  ///
  /// A full-width control measures with a [LayoutBuilder], so it cannot be
  /// placed inside an intrinsic-size parent such as [IntrinsicHeight],
  /// [AlertDialog], [SimpleDialog] or a [SliverFillRemaining] whose
  /// `hasScrollBody` is false.
  final bool fullWidth;

  /// The name screen readers give the tabs as one radio group, such as
  /// "How much detail to send". Each tab is then a radio button, checked or
  /// not, with its place in the group. Must not be blank. When null, each tab
  /// is a button that is selected or not.
  final String? groupSemanticsLabel;

  /// Builds the words screen readers say for a tab's place in the radio group,
  /// from its 1-based position and the number of tabs. Pass it to localise the
  /// default, "1 of 3". Needs [groupSemanticsLabel] and must not return blank
  /// text.
  final String Function(int position, int count)? positionSemanticsLabelBuilder;

  /// Creates a segmented selector. [selectedIndex] must be 0 or more and,
  /// when [tabs] is not empty, less than its length.
  const CoreSelectButton({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    this.onChanged,
    this.fullWidth = false,
    this.groupSemanticsLabel,
    this.positionSemanticsLabelBuilder,
  })  : assert(selectedIndex >= 0, 'selectedIndex must be >= 0'),
        assert(tabs.length == 0 || selectedIndex < tabs.length,
            'selectedIndex must be < tabs.length'),
        assert(
            positionSemanticsLabelBuilder == null ||
                groupSemanticsLabel != null,
            'positionSemanticsLabelBuilder needs groupSemanticsLabel');

  /// Key of the tap target of the segment at [index], at least 48 x 48 dp.
  static Key tapTargetKey(int index) =>
      Key('core_select_button_tap_target_$index');

  @override
  Widget build(BuildContext context) {
    final groupLabel = groupSemanticsLabel;
    assert(groupLabel == null || groupLabel.trim().isNotEmpty,
        'groupSemanticsLabel must not be blank');
    final colors = AppColorsExtension.of(context);
    const trackInset = (CoreSpacing.space12 - CoreSpacing.space10) / 2;

    Row row(Object? layout) => Row(
          children: List.generate(
            tabs.isEmpty ? 0 : tabs.length * 2 - 1,
            (index) {
              if (index.isOdd) {
                return const SizedBox(width: CoreSpacing.space1);
              }
              final tabIndex = index ~/ 2;
              final segment = _Segment(
                index: tabIndex,
                label: tabs[tabIndex],
                positionLabel:
                    groupLabel == null ? null : _positionLabel(tabIndex),
                selected: tabIndex == selectedIndex,
                isExpanded: fullWidth,
                layout: layout,
                onTap: () {
                  if (tabIndex != selectedIndex) {
                    onChanged?.call(tabIndex);
                  }
                },
              );
              return fullWidth ? Expanded(child: segment) : segment;
            },
          ),
        );

    final control = Stack(
      children: [
        Positioned.fill(
          top: trackInset,
          bottom: trackInset,
          child: Container(
            key: const Key('core_select_button_outer'),
            decoration: BoxDecoration(
              color: colors.pageBackground,
              borderRadius: BorderRadius.circular(CoreSpacing.space12),
              boxShadow: CoreShadows.small,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CoreSpacing.space1),
          child: fullWidth ? _buildFullWidth(row) : _buildScrollView(row(null)),
        ),
      ],
    );

    if (groupLabel == null) {
      return control;
    }
    return Semantics(
      container: true,
      role: SemanticsRole.radioGroup,
      label: groupLabel,
      child: control,
    );
  }

  String _positionLabel(int tabIndex) {
    final label =
        positionSemanticsLabelBuilder?.call(tabIndex + 1, tabs.length) ??
            '${tabIndex + 1} of ${tabs.length}';
    assert(label.trim().isNotEmpty,
        'positionSemanticsLabelBuilder must not return blank text');
    return label;
  }

  Widget _buildScrollView(Widget child) =>
      SingleChildScrollView(scrollDirection: Axis.horizontal, child: child);

  Widget _buildFullWidth(Row Function(Object? layout) row) {
    return LayoutBuilder(
      builder: (context, constraints) => _buildScrollView(
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.hasBoundedWidth ? constraints.maxWidth : 0,
          ),
          child: IntrinsicWidth(
            child: row(
              (
                constraints.maxWidth,
                MediaQuery.textScalerOf(context),
                Directionality.of(context),
                tabs.join('\n'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatefulWidget {
  const _Segment({
    required this.index,
    required this.label,
    required this.positionLabel,
    required this.selected,
    required this.isExpanded,
    required this.layout,
    required this.onTap,
  });

  final int index;
  final String label;
  final String? positionLabel;
  final bool selected;
  final bool isExpanded;
  final Object? layout;
  final VoidCallback onTap;

  @override
  State<_Segment> createState() => _SegmentState();
}

class _SegmentState extends State<_Segment> {
  static const Duration _transitionDuration = Duration(milliseconds: 200);
  static const double _segmentHeight = CoreSpacing.space8;
  static const double _focusWidth = 2;

  bool _isPressed = false;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    if (widget.selected) _scrollIntoView();
  }

  @override
  void didUpdateWidget(_Segment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected &&
        (!oldWidget.selected || widget.layout != oldWidget.layout)) {
      _scrollIntoView();
    }
  }

  void _scrollIntoView() {
    if (!widget.isExpanded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final segment = context.findRenderObject();
      final row = Scrollable.maybeOf(context)?.position;
      if (segment == null || row == null) return;
      // Only the row moves: Scrollable.ensureVisible would also scroll the
      // page around the control.
      row.ensureVisible(
        segment,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      row.ensureVisible(
        segment,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  Color _fill(AppColorsExtension colors) {
    if (widget.selected) return colors.tabsHighlight;
    return _isPressed ? colors.backgroundGrayMid : colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final focusInset = _isFocused ? _focusWidth : 0.0;
    // In full width the share sets the segment's size, so a narrower side
    // padding leaves the label more room before the row has to scroll.
    final sidePadding =
        widget.isExpanded ? CoreSpacing.space2 : CoreSpacing.space4;
    final positionLabel = widget.positionLabel;

    final target = Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: CoreSelectButton.tapTargetKey(widget.index),
        onTap: widget.onTap,
        onHighlightChanged: (isPressed) =>
            setState(() => _isPressed = isPressed),
        onFocusChange: (isFocused) => setState(() => _isFocused = isFocused),
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(colors.transparent),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: CoreSpacing.space12,
            minHeight: CoreSpacing.space12,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              // At very large text this keeps the pill inside the track, which
              // is this much shorter than the control above and below.
              padding: EdgeInsets.symmetric(
                vertical: widget.isExpanded ? CoreSpacing.space1 : 0,
              ),
              child: SizedBox(
                width: widget.isExpanded ? double.infinity : null,
                child: AnimatedContainer(
                  key: Key('core_select_button_segment_${widget.index}'),
                  duration: _transitionDuration,
                  curve: Curves.easeOut,
                  constraints: const BoxConstraints(minHeight: _segmentHeight),
                  padding: EdgeInsets.symmetric(
                    horizontal: sidePadding - focusInset,
                  ),
                  decoration: BoxDecoration(
                    color: _fill(colors),
                    borderRadius: BorderRadius.circular(CoreSpacing.space12),
                    border: _isFocused
                        ? Border.all(
                            color: colors.outlineFocus,
                            width: _focusWidth,
                          )
                        : null,
                    boxShadow: widget.selected ? CoreShadows.medium : null,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: ExcludeSemantics(
                      excluding: positionLabel != null,
                      child: Text(
                        widget.label,
                        style: widget.selected
                            ? typography.bodyMediumSemiBold.copyWith(
                                // tabsHighlight is bright cyan in both modes; use
                                // dark text in dark mode (textInverse = gray900)
                                // so it passes contrast.
                                color: isDark
                                    ? colors.textInverse
                                    : colors.textHeadline,
                              )
                            : typography.bodyMediumRegular.copyWith(
                                color: colors.textBody,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (positionLabel == null) {
      return Semantics(
        selected: widget.selected,
        button: true,
        child: target,
      );
    }
    return _buildRadio(positionLabel, target);
  }

  Widget _buildRadio(String positionLabel, Widget target) {
    final platform = defaultTargetPlatform;
    final isApple =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    // As Flutter's RawRadio does: iOS and macOS get the selected flag and, on
    // an unchecked tab, a hint that says so. TalkBack says "checked" or "not
    // checked" by itself.
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: widget.selected,
      selected: isApple ? widget.selected : null,
      hint: isApple && !widget.selected
          ? WidgetsLocalizations.of(context).radioButtonUnselectedLabel
          : null,
      label: '${widget.label}\n$positionLabel',
      child: target,
    );
  }
}

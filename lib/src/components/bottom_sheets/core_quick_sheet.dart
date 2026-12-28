import 'dart:math';

import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/src/components/bottom_sheets/core_drag_handle.dart';
import 'package:ripplearc_coreui/src/theme/theme_extensions.dart';

/// A standardized bottom sheet component with consistent styling and behavior.
///
/// [CoreQuickSheet] provides a reusable bottom sheet with:
/// - Automatic height sizing based on content (up to 90% of screen height, or
///   up to a set gap below the top of the screen)
/// - Optional fixed height that does not change with the content
/// - The shared [CoreDragHandle] at the top
/// - Configurable dismiss behavior, with a handle swipe that can ask first
/// - Theme-aware background color
///
/// Example usage:
/// ```dart
/// CoreQuickSheet.show(
///   context: context,
///   child: YourContentWidget(),
/// );
/// ```
class CoreQuickSheet {
  CoreQuickSheet._();

  /// Maximum height ratio of the screen (90%)
  static const double _maxHeightRatio = 0.9;

  /// Border radius for the top corners
  static const double _borderRadius = 28.0;

  /// Shows a bottom sheet with the provided [child] widget.
  ///
  /// Parameters:
  /// - [context]: The build context
  /// - [child]: The content widget to display in the bottom sheet. By default the
  ///   child is wrapped in a [Flexible] widget. If [isFixedHeight] is true, it is
  ///   wrapped in an [Expanded] widget instead. In the default mode:
  ///   - For small content: Use `Column(mainAxisSize: MainAxisSize.min)` to wrap content
  ///   - For scrollable content: You can use `Column` with `Expanded` children or
  ///     `ListView` directly, as the [Flexible] wrapper provides flex constraints
  ///   - The sheet automatically sizes up to 90% of screen height, or up to
  ///     [topGap] below the top of the screen
  /// - [isDismissible]: Whether tapping outside closes the sheet (default: true)
  /// - [enableDrag]: Whether dragging down closes the sheet (default: true).
  ///   This closes it without asking a [PopScope] in the [child].
  /// - [enableHandleSwipe]: Whether a swipe down on the drag handle asks the
  ///   sheet to close (default: false). It goes through [Navigator.maybePop],
  ///   so a [PopScope] in the [child] can ask first, for example "Discard this
  ///   line?". The swipe starts in the top 48 dp of the sheet, over its full
  ///   width; a list or a button there keeps its own drags and taps. A fast
  ///   swipe counts, and so does a slow one let go past half the sheet's
  ///   height. The sheet does not follow the finger. Set [enableDrag] to false
  ///   with it.
  /// - [useSafeArea]: Whether to respect safe area insets (default: false)
  /// - [backgroundColor]: Optional custom background color (defaults to theme's pageBackground)
  /// - [isFixedHeight]: Whether the sheet keeps one height (default: false).
  ///   When true the sheet is always [fixedHeightRatio] of the screen height,
  ///   so it does not grow or shrink when the content changes and the controls
  ///   at the top stay where they are. The [child] gets the full height below
  ///   the drag handle as tight constraints, so a caller can wrap a part in
  ///   [Expanded] to fill the spare height and keep a footer at the bottom.
  ///   Content that does not fit does not scroll by itself: put the scrollable
  ///   part in an [Expanded], for example
  ///   `Column(children: [Expanded(child: ListView()), footer])`. If the child
  ///   has a footer, also set [useSafeArea] to true, so the footer stays above
  ///   the home bar. When false the sheet sizes to its content as before.
  /// - [fixedHeightRatio]: The height of a fixed sheet as a share of the screen
  ///   height, for example 0.64 for 64% (default: 0.9). Values above 0.9 are
  ///   capped at 0.9. Only used when [isFixedHeight] is true.
  /// - [topGap]: How far below the top of the screen a tall sheet stops, for
  ///   example 44, in place of the 90% cap. With a status bar taller than this,
  ///   the sheet stops below the status bar. Not used with [isFixedHeight].
  ///
  /// Returns a [Future] that resolves when the bottom sheet is dismissed.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
    bool enableHandleSwipe = false,
    bool useSafeArea = false,
    Color? backgroundColor,
    bool isFixedHeight = false,
    double? fixedHeightRatio,
    double? topGap,
  }) {
    assert(
      !enableHandleSwipe || !enableDrag,
      'enableHandleSwipe needs enableDrag: false, because enableDrag closes '
      'the sheet without asking',
    );
    assert(
      fixedHeightRatio == null || isFixedHeight,
      'fixedHeightRatio is only used when isFixedHeight is true',
    );
    assert(
      fixedHeightRatio == null || fixedHeightRatio > 0,
      'fixedHeightRatio must be greater than 0',
    );
    assert(
      topGap == null || !isFixedHeight,
      'topGap is only used when isFixedHeight is false',
    );
    assert(topGap == null || topGap >= 0, 'topGap must not be negative');
    final colorTheme = AppColorsExtension.of(context);

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: colorTheme.transparent,
      builder: (context) => _CoreQuickSheetContent(
        useSafeArea: useSafeArea,
        isFixedHeight: isFixedHeight,
        fixedHeightRatio: min(
          fixedHeightRatio ?? CoreQuickSheet._maxHeightRatio,
          CoreQuickSheet._maxHeightRatio,
        ),
        topGap: topGap,
        enableHandleSwipe: enableHandleSwipe,
        backgroundColor: backgroundColor ?? colorTheme.pageBackground,
        child: child,
      ),
    );
  }
}

/// Internal widget that builds the bottom sheet content with handle and styling.
class _CoreQuickSheetContent extends StatelessWidget {
  const _CoreQuickSheetContent({
    required this.child,
    required this.useSafeArea,
    required this.backgroundColor,
    required this.isFixedHeight,
    required this.fixedHeightRatio,
    required this.topGap,
    required this.enableHandleSwipe,
  });

  final Widget child;
  final bool useSafeArea;
  final Color backgroundColor;
  final bool isFixedHeight;
  final double fixedHeightRatio;
  final double? topGap;
  final bool enableHandleSwipe;

  double _maxHeight(BuildContext context, double availableHeight) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topGap = this.topGap;
    if (topGap == null) return screenHeight * CoreQuickSheet._maxHeightRatio;
    // showModalBottomSheet removes the top padding from the sheet's
    // MediaQuery, so the status bar height is read from the view.
    final statusBarHeight =
        MediaQueryData.fromView(View.of(context)).viewPadding.top;
    final heightUnderGap = availableHeight - max(topGap, statusBarHeight);
    return max(heightUnderGap, CoreDragHandle.height);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomInset =
        useSafeArea ? MediaQuery.of(context).padding.bottom : 0.0;

    Widget content = Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(CoreQuickSheet._borderRadius),
        ),
      ),
      child: Column(
        mainAxisSize: isFixedHeight ? MainAxisSize.max : MainAxisSize.min,
        children: [
          const CoreDragHandle(),
          if (isFixedHeight)
            Expanded(child: child)
          else
            Flexible(child: child),
        ],
      ),
    );

    final sheet = content;
    content = isFixedHeight
        ? SizedBox(
            height: screenHeight * fixedHeightRatio - bottomInset,
            child: content,
          )
        : LayoutBuilder(
            builder: (context, constraints) => ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: _maxHeight(context, constraints.maxHeight),
              ),
              child: sheet,
            ),
          );

    if (useSafeArea) {
      content = ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(CoreQuickSheet._borderRadius),
        ),
        child: ColoredBox(
          color: backgroundColor,
          child: SafeArea(top: false, child: content),
        ),
      );
    }

    return enableHandleSwipe ? _HandleSwipeArea(child: content) : content;
  }
}

class _HandleSwipeArea extends StatefulWidget {
  const _HandleSwipeArea({required this.child});

  final Widget child;

  @override
  State<_HandleSwipeArea> createState() => _HandleSwipeAreaState();
}

class _HandleSwipeAreaState extends State<_HandleSwipeArea> {
  static const double _minSwipeVelocity = 700;
  static const double _slowDragCloseRatio = 0.5;

  double _draggedDown = 0;

  void _onDragStart(DragStartDetails details) => _draggedDown = 0;

  void _onDragUpdate(DragUpdateDetails details) =>
      _draggedDown = max(0.0, _draggedDown + details.delta.dy);

  void _onDragEnd(DragEndDetails details) {
    final sheetHeight = context.size?.height ?? double.infinity;
    final isFastSwipe = details.velocity.pixelsPerSecond.dy > _minSwipeVelocity;
    final isLongDrag = _draggedDown > sheetHeight * _slowDragCloseRatio;
    if (!isFastSwipe && !isLongDrag) return;
    // The sheet can close, or open a dialog, while the finger is still down.
    // maybePop would then close the page under it, or the dialog.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return CoreDragHandleArea(
      tapAreaWidth: double.infinity,
      onVerticalDragStart: _onDragStart,
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      child: widget.child,
    );
  }
}

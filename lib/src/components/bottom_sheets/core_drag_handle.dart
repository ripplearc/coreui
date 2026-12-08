import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../ripplearc_coreui.dart';

/// The drag handle at the top of every coreui sheet and of [CoreKeyboard]:
/// one flat bar, 32 x 4, radius 2, in `iconGrayLight`, with 8 dp above and
/// 8 dp below it.
///
/// It draws only the bar. A sheet that closes or a keypad that collapses on
/// a tap wraps the handle and its content in [CoreDragHandleArea] to get a
/// tap area at least [CoreDragHandleArea.minTapTargetSize] high.
///
/// ```dart
/// Column(
///   children: [
///     const CoreDragHandle(),
///     // the sheet's content
///   ],
/// )
/// ```
class CoreDragHandle extends StatelessWidget {
  /// The width of the bar.
  static const double barWidth = CoreSpacing.space8;

  /// The height of the bar.
  static const double barHeight = CoreSpacing.space1;

  /// The corner radius of the bar, half its height, so the ends are round.
  static const double barRadius = barHeight / 2;

  /// The space above and below the bar.
  static const double verticalPadding = CoreSpacing.space2;

  /// The full height the handle takes: the bar and the space around it.
  static const double height = verticalPadding * 2 + barHeight;

  /// Finds the bar.
  static const Key barKey = ValueKey('core_drag_handle_bar');

  /// Finds the focus ring drawn while [focused] is true.
  static const Key focusRingKey = ValueKey('core_drag_handle_focus_ring');

  /// Whether keyboard focus is on the handle. Draws an `outlineFocus` ring
  /// around the bar, the same width and gap as [CoreButton]'s.
  final bool focused;

  /// Creates the drag handle bar.
  const CoreDragHandle({super.key, this.focused = false});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).coreColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: verticalPadding),
      child: Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              key: barKey,
              width: barWidth,
              height: barHeight,
              decoration: BoxDecoration(
                color: colors.iconGrayLight,
                borderRadius: BorderRadius.circular(barRadius),
              ),
            ),
            if (focused)
              Positioned.fill(
                key: focusRingKey,
                left: -CoreButton.focusRingOffset,
                top: -CoreButton.focusRingOffset,
                right: -CoreButton.focusRingOffset,
                bottom: -CoreButton.focusRingOffset,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        barRadius + CoreButton.focusRingOffset,
                      ),
                      border: Border.all(
                        color: colors.outlineFocus,
                        width: CoreButton.focusRingWidth,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Gives a [CoreDragHandle] a tap area of [minTapTargetSize] without making
/// the handle taller.
///
/// Put the handle as the first thing in [child]. The top
/// [minTapTargetSize] of [child], [tapAreaWidth] wide and centred, then
/// takes the handle's tap and vertical drag. The handle row is only
/// [CoreDragHandle.height] high, so this area reaches into the content under
/// it. There the content goes first: a button, a key or a scrolling list
/// under the area keeps its own taps and drags, and the handle only gets the
/// gestures nobody under it wants.
///
/// [child] is at least [minTapTargetSize] high, so a collapsed keypad still
/// has the whole area.
class CoreDragHandleArea extends StatefulWidget {
  /// The smallest height of the tap area, and the default [tapAreaWidth].
  static const double minTapTargetSize = CoreSpacing.space12;

  /// The handle and the content under it.
  final Widget child;

  /// Called on a tap in the area that the content does not take.
  final VoidCallback? onTap;

  /// Called when a vertical drag starts in the area.
  final GestureDragStartCallback? onVerticalDragStart;

  /// Called as a vertical drag that started in the area moves.
  final GestureDragUpdateCallback? onVerticalDragUpdate;

  /// Called when a vertical drag that started in the area ends.
  final GestureDragEndCallback? onVerticalDragEnd;

  /// The width of the area, centred. Pass `double.infinity` for the full
  /// width of [child].
  final double tapAreaWidth;

  /// Creates the tap area around a handle and its content.
  const CoreDragHandleArea({
    super.key,
    required this.child,
    this.onTap,
    this.onVerticalDragStart,
    this.onVerticalDragUpdate,
    this.onVerticalDragEnd,
    this.tapAreaWidth = minTapTargetSize,
  });

  @override
  State<CoreDragHandleArea> createState() => _CoreDragHandleAreaState();
}

class _CoreDragHandleAreaState extends State<CoreDragHandleArea> {
  late final TapGestureRecognizer _tap = TapGestureRecognizer(debugOwner: this);
  late final VerticalDragGestureRecognizer _drag =
      VerticalDragGestureRecognizer(debugOwner: this);

  @override
  void dispose() {
    _tap.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _handlePointerDown(PointerDownEvent event) {
    _tap.onTap = widget.onTap;
    _drag
      ..onStart = widget.onVerticalDragStart
      ..onUpdate = widget.onVerticalDragUpdate
      ..onEnd = widget.onVerticalDragEnd;
    if (widget.onTap != null) _tap.addPointer(event);
    if (widget.onVerticalDragStart != null ||
        widget.onVerticalDragUpdate != null ||
        widget.onVerticalDragEnd != null) {
      _drag.addPointer(event);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: CoreDragHandleArea.minTapTargetSize,
      ),
      child: _TapArea(
        width: widget.tapAreaWidth,
        onPointerDown: _handlePointerDown,
        child: widget.child,
      ),
    );
  }
}

class _TapArea extends SingleChildRenderObjectWidget {
  const _TapArea({
    required this.width,
    required this.onPointerDown,
    required super.child,
  });

  final double width;
  final PointerDownEventListener onPointerDown;

  @override
  _RenderTapArea createRenderObject(BuildContext context) =>
      _RenderTapArea(width: width, onPointerDown: onPointerDown);

  @override
  void updateRenderObject(BuildContext context, _RenderTapArea renderObject) {
    renderObject
      ..width = width
      ..onPointerDown = onPointerDown;
  }
}

class _RenderTapArea extends RenderProxyBox {
  _RenderTapArea({required this.width, required this.onPointerDown});

  double width;
  PointerDownEventListener onPointerDown;

  Rect get _area {
    final areaWidth = width.clamp(0.0, size.width);
    return Rect.fromLTWH(
      (size.width - areaWidth) / 2,
      0,
      areaWidth,
      CoreDragHandleArea.minTapTargetSize,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    // The content is hit first, so its recognizers join the gesture arena
    // before this area's and win a tap both want.
    final hitContent = hitTestChildren(result, position: position);
    if (_area.contains(position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return hitContent;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent) onPointerDown(event);
  }
}

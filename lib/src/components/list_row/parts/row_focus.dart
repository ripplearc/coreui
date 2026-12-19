import 'package:flutter/material.dart';

import '../../../../ripplearc_coreui.dart';

/// The keyboard focus of a list row: Tab reaches the row, Enter or Space
/// calls [onActivate], and keyboard focus draws a 2 dp `outlineFocus` ring
/// inside the row, as on the other coreui parts.
///
/// The ring shows only in keyboard mode; a touch tap clears it. A null
/// [onActivate] takes the row out of the Tab order.
///
/// Shared by [CoreCheckRowItem] and [CoreOptionRow]. Internal to coreui —
/// not exported from the package barrel.
class RowFocus extends StatefulWidget {
  /// Creates the focus handling for one row.
  const RowFocus({
    super.key,
    required this.onActivate,
    required this.radius,
    required this.child,
  });

  /// Called when Enter or Space activates the focused row. Null disables it.
  final VoidCallback? onActivate;

  /// Corner radius of the ring, the same as the row's own shape.
  final BorderRadius radius;

  /// The row's content.
  final Widget child;

  @override
  State<RowFocus> createState() => _RowFocusState();
}

class _RowFocusState extends State<RowFocus> {
  static const double _ringWidth = 2;

  bool _showsRing = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final onActivate = widget.onActivate;

    return FocusableActionDetector(
      enabled: onActivate != null,
      onShowFocusHighlight: (showsRing) =>
          setState(() => _showsRing = showsRing),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            onActivate?.call();
            return null;
          },
        ),
      },
      child: Stack(
        children: [
          widget.child,
          if (_showsRing)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: colors.outlineFocus,
                      width: _ringWidth,
                    ),
                    borderRadius: widget.radius,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

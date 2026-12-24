import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';

/// A thin bar across the full width that says "working on it" without
/// hiding what is under it. Use it where a search runs while the last
/// results stay on screen, instead of a [CoreLoadingIndicator] that would
/// cover or replace them:
///
/// ```dart
/// Column(
///   children: [
///     searchBox,
///     if (searching) CoreProgressBar(semanticLabel: l10n.searching),
///     ...rowsFromTheLastSearch,
///   ],
/// )
/// ```
///
/// The bar is indeterminate: a segment 40% of the bar wide sweeps from the
/// reading start to the end, again and again, until the bar is removed. It
/// fills the width it is given and is 4 dp high, Material 3's linear bar
/// height: the design library has no progress bar part, so the look was
/// chosen for CA-1482. It takes its colours from the theme, the segment in
/// `buttonSurface` on a `lineLight` track, and takes no taps and no focus.
///
/// When the platform asks for less motion
/// ([MediaQuery.disableAnimationsOf]), the segment stands still in the middle
/// of the bar, so it does not read as a percent. Sizes, colours and contrast: `core_progress_bar.md`.
class CoreProgressBar extends StatefulWidget {
  /// What a screen reader says while the bar shows, e.g. "Searching".
  /// Pass translated words; it must not be blank.
  final String semanticLabel;

  /// Creates an indeterminate progress bar.
  const CoreProgressBar({super.key, required this.semanticLabel});

  /// Key on the painted bar, the 4 dp strip the track and segment are drawn
  /// in. Use it in tests to measure or read the bar:
  /// `tester.getSize(find.byKey(CoreProgressBar.barKey))`.
  static const Key barKey = Key('core_progress_bar_bar');

  @override
  State<CoreProgressBar> createState() => _CoreProgressBarState();
}

class _CoreProgressBarState extends State<CoreProgressBar>
    with SingleTickerProviderStateMixin {
  static const double _barHeight = CoreSpacing.space1;
  static const Duration _sweepDuration = Duration(milliseconds: 1500);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _sweepDuration,
  );
  late final CurvedAnimation _sweep = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.semanticLabel.trim().isNotEmpty,
      'CoreProgressBar needs a semanticLabel a screen reader can say.',
    );
    final colors = AppColorsExtension.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: SizedBox(
        width: double.infinity,
        height: _barHeight,
        child: CustomPaint(
          key: CoreProgressBar.barKey,
          painter: _ProgressBarPainter(
            sweep: still ? null : _sweep,
            trackColor: colors.lineLight,
            segmentColor: colors.buttonSurface,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _ProgressBarPainter extends CustomPainter {
  final Animation<double>? sweep;
  final Color trackColor;
  final Color segmentColor;
  final TextDirection textDirection;

  _ProgressBarPainter({
    required this.sweep,
    required this.trackColor,
    required this.segmentColor,
    required this.textDirection,
  }) : super(repaint: sweep);

  static const double _segmentWidthFactor = 0.4;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final track = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(track, Paint()..color = trackColor);

    final segmentWidth = size.width * _segmentWidthFactor;
    final progress = sweep?.value;
    // Less motion: a still segment in the middle, so it does not read as a
    // percent. With motion: at 0 the segment sits just before the start, at 1
    // just past the end.
    final fromStart = progress == null
        ? (size.width - segmentWidth) / 2
        : -segmentWidth + (size.width + segmentWidth) * progress;
    final left = textDirection == TextDirection.ltr
        ? fromStart
        : size.width - fromStart - segmentWidth;

    canvas.save();
    canvas.clipRRect(track);
    canvas.drawRRect(
      RRect.fromLTRBR(left, 0, left + segmentWidth, size.height, radius),
      Paint()..color = segmentColor,
    );
    canvas.restore();
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ProgressBarPainter oldDelegate) =>
      oldDelegate.sweep != sweep ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.segmentColor != segmentColor ||
      oldDelegate.textDirection != textDirection;
}

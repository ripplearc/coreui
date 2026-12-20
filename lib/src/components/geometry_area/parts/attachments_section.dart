part of '../core_geometry_area.dart';

class _AttachmentsSection extends StatelessWidget {
  const _AttachmentsSection({
    required this.attachmentsTitleLabel,
    required this.viewAllAttachmentsLabel,
    required this.mediaButtonLabel,
    required this.documentButtonLabel,
    this.onMediaButtonPressed,
    this.onDocumentButtonPressed,
    this.onViewAllAttachmentsPressed,
  });

  final String attachmentsTitleLabel;
  final String viewAllAttachmentsLabel;
  final String mediaButtonLabel;
  final String documentButtonLabel;
  final VoidCallback? onMediaButtonPressed;
  final VoidCallback? onDocumentButtonPressed;
  final VoidCallback? onViewAllAttachmentsPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    final mediaPressed = onMediaButtonPressed;
    final documentPressed = onDocumentButtonPressed;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: CoreSpacing.space4,
        vertical: CoreSpacing.space1,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                attachmentsTitleLabel,
                style: typography.bodyLargeSemiBold.copyWith(
                  color: colors.textHeadline,
                ),
              ),
              if (onViewAllAttachmentsPressed case final onViewAll?)
                _HeaderAction(
                  label: viewAllAttachmentsLabel,
                  onTap: onViewAll,
                  children: [
                    Text(
                      viewAllAttachmentsLabel,
                      style: typography.bodySmallMedium.copyWith(
                        color: colors.textLink,
                      ),
                    ),
                    CoreIconWidget(
                      icon: CoreIcons.arrowRight,
                      color: colors.iconDark,
                      size: CoreIconSize.size24,
                    ),
                  ],
                ),
            ],
          ),
          if (mediaPressed != null || documentPressed != null) ...[
            const SizedBox(height: CoreSpacing.space4),
            // Side by side at equal width while both labels fit; stacked, each
            // full width, when either would be cut (large text, long labels).
            _SideBySideOrStacked(
              gap: CoreSpacing.space4,
              children: [
                if (mediaPressed != null)
                  CoreButton(
                    label: mediaButtonLabel,
                    variant: CoreButtonVariant.secondary,
                    icon: const CoreIconWidget(
                      icon: CoreIcons.image,
                    ),
                    onPressed: mediaPressed,
                  ),
                if (documentPressed != null)
                  CoreButton(
                    label: documentButtonLabel,
                    variant: CoreButtonVariant.secondary,
                    icon: const CoreIconWidget(
                      icon: CoreIcons.file,
                    ),
                    onPressed: documentPressed,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SideBySideOrStacked extends MultiChildRenderObjectWidget {
  const _SideBySideOrStacked({required this.gap, super.children});

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSideBySideOrStacked(gap: gap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSideBySideOrStacked renderObject,
  ) {
    renderObject.gap = gap;
  }
}

class _SideBySideOrStackedParentData
    extends ContainerBoxParentData<RenderBox> {}

class _RenderSideBySideOrStacked extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SideBySideOrStackedParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox,
            _SideBySideOrStackedParentData> {
  _RenderSideBySideOrStacked({required double gap}) : _gap = gap;

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  List<RenderBox> get _children {
    final children = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      children.add(child);
      child = childAfter(child);
    }
    return children;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SideBySideOrStackedParentData) {
      child.parentData = _SideBySideOrStackedParentData();
    }
  }

  double _slotWidth(double width, int count) =>
      count < 2 ? width : (width - _gap * (count - 1)) / count;

  bool _fitsSideBySide(double width) {
    final children = _children;
    final slot = _slotWidth(width, children.length);
    return children.every(
      (child) => child.getMaxIntrinsicWidth(double.infinity) <= slot,
    );
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final children = _children;
    final width = constraints.maxWidth;
    final sideBySide = _fitsSideBySide(width);
    final childWidth = sideBySide ? _slotWidth(width, children.length) : width;
    final childConstraints = BoxConstraints.tightFor(width: childWidth);
    var x = 0.0;
    var y = 0.0;
    var rowHeight = 0.0;
    for (final child in children) {
      final size = dry
          ? child.getDryLayout(childConstraints)
          : (child..layout(childConstraints, parentUsesSize: true)).size;
      if (!dry) {
        (child.parentData as _SideBySideOrStackedParentData).offset =
            Offset(x, y);
      }
      if (sideBySide) {
        x += childWidth + _gap;
        rowHeight = math.max(rowHeight, size.height);
      } else {
        y += size.height + _gap;
      }
    }
    final height = sideBySide
        ? rowHeight
        : math.max(0.0, y - (children.isEmpty ? 0 : _gap));
    return constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);

  @override
  void performLayout() {
    size = _layout(constraints, dry: false);
  }

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold(
        0.0,
        (widest, child) => math.max(widest, child.getMinIntrinsicWidth(height)),
      );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final children = _children;
    final widest = children.fold(
      0.0,
      (widest, child) => math.max(widest, child.getMaxIntrinsicWidth(height)),
    );
    return widest * children.length + _gap * math.max(0, children.length - 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _layout(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

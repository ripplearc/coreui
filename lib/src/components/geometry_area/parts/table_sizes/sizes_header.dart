part of '../../core_geometry_area.dart';

class _SizesHeader extends StatelessWidget {
  const _SizesHeader({
    required this.titleLabel,
    required this.addSizeLabel,
    this.onAddTap,
  });

  final String titleLabel;
  final String? addSizeLabel;
  final VoidCallback? onAddTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final showsAddButton = addSizeLabel != null && onAddTap != null;

    return Padding(
      // The add button's 48 dp tap box sets the header's height, so the 4 dp
      // above and below are only kept for a header without it.
      padding: EdgeInsets.symmetric(
        horizontal: CoreSpacing.space4,
        vertical: showsAddButton ? 0 : CoreSpacing.space1,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              titleLabel,
              style: typography.bodyLargeSemiBold.copyWith(
                color: colors.textHeadline,
              ),
            ),
          ),
          if (addSizeLabel case final addLabel? when onAddTap != null) ...[
            const SizedBox(width: CoreSpacing.space1),
            Semantics(
              button: true,
              label: addLabel,
              // excludeSemantics drops the InkWell's tap action, so the node
              // needs its own.
              onTap: onAddTap,
              excludeSemantics: true,
              // Its own Material and an InkWell, so a press and keyboard
              // focus show on the 48 dp box, whatever the table sits on.
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onAddTap,
                  borderRadius: BorderRadius.circular(CoreRadius.radius8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: CoreSpacing.space12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: CoreIconWidget(
                            icon: CoreIcons.add,
                            color: colors.iconDark,
                            size: CoreIconSize.size24,
                          ),
                        ),
                        Text(
                          addLabel,
                          style: typography.bodyMediumSemiBold.copyWith(
                            color: colors.textLink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

part of '../core_geometry_area.dart';

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.label,
    required this.onTap,
    required this.children,
  });

  final String label;
  final VoidCallback onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      // excludeSemantics drops the InkWell's tap action, so the node needs
      // its own.
      onTap: onTap,
      excludeSemantics: true,
      // Its own Material and an InkWell, so a press and keyboard focus show
      // on the 48 dp box, whatever the area sits on.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CoreRadius.radius8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: CoreSpacing.space12,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

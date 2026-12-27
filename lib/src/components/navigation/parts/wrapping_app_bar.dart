import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_typography_extension.dart';
import '../../../theme/spacing.dart';
import '../../../theme/theme_extensions.dart';
import 'title_and_actions_layout.dart';

/// The bar `CoreAppBar` builds when its title wraps.
///
/// Material's app bar lays its content out at a fixed toolbar height, so this
/// one lays it out itself, at least [height] tall, and copies the rest: the
/// status-bar style, the icon colour, the elevation, the shape, the title's
/// base text style and its semantics.
class WrappingAppBar extends StatelessWidget {
  /// The title, wrapped onto as many lines as it needs.
  final String? titleText;

  /// The widget before the title, centred on it.
  final Widget? leading;

  /// The widgets after the title, centred on it, or under it.
  final List<Widget> actions;

  /// The least height of the content box.
  final double height;

  /// The gap on each side of the title.
  final double? titleSpacing;

  /// The padding the caller draws around the content box.
  final EdgeInsetsGeometry outerPadding;

  /// The colour of the bar and of the status bar area.
  final Color barColor;

  /// The Material elevation.
  final double elevation;

  /// The colour of the Material shadow.
  final Color? shadowColor;

  /// Creates the bar.
  const WrappingAppBar({
    super.key,
    required this.titleText,
    required this.leading,
    required this.actions,
    required this.height,
    required this.titleSpacing,
    required this.outerPadding,
    required this.barColor,
    required this.elevation,
    required this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBarTheme = AppBarTheme.of(context);
    final colors = theme.coreColors;
    final spacing = titleSpacing ??
        appBarTheme.titleSpacing ??
        NavigationToolbar.kMiddleSpacing;
    final outer = outerPadding.resolve(Directionality.of(context));
    // A wrapped title keeps 8 dp of the bar above and below it, counting the
    // bar's own padding.
    final titleInsets = EdgeInsets.only(
      top: math.max(0.0, CoreSpacing.space2 - outer.top),
      bottom: math.max(0.0, CoreSpacing.space2 - outer.bottom),
    );
    final iconStyle = IconButton.styleFrom(foregroundColor: colors.iconDark);

    return Semantics(
      container: true,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: appBarTheme.systemOverlayStyle ??
            _overlayStyle(theme, colors.transparent),
        child: Material(
          color: barColor,
          elevation: elevation,
          shadowColor: shadowColor,
          surfaceTintColor: colors.transparent,
          shape: appBarTheme.shape,
          child: Semantics(
            explicitChildNodes: true,
            child: SafeArea(
              bottom: false,
              child: IconButtonTheme(
                data: IconButtonThemeData(
                  style: IconButtonTheme.of(context).style?.copyWith(
                        foregroundColor: iconStyle.foregroundColor,
                        overlayColor: iconStyle.overlayColor,
                      ),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: colors.iconDark),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: height),
                    child: TitleAndActionsLayout(
                      titleRow:
                          _titleRow(theme, appBarTheme, spacing, titleInsets),
                      // Wrap, not Row: an action gets at most the bar's width,
                      // so a wide pill at large text cannot overflow it.
                      actions: Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: actions,
                      ),
                      // The title's bottom inset is already part of the 8 dp
                      // between the title and the actions under it.
                      stackedPadding: EdgeInsets.only(
                        top: CoreSpacing.space2 - titleInsets.bottom,
                        bottom: titleInsets.bottom,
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
  }

  Widget _titleRow(
    ThemeData theme,
    AppBarThemeData appBarTheme,
    double spacing,
    EdgeInsets titleInsets,
  ) {
    final leading = this.leading;
    final titleText = this.titleText;
    return Row(
      children: [
        if (leading != null)
          SizedBox(
            width: appBarTheme.leadingWidth ?? kToolbarHeight,
            height: height,
            child: leading is IconButton ? Center(child: leading) : leading,
          ),
        SizedBox(width: spacing),
        Expanded(
          child: titleText == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: titleInsets,
                  child: Semantics(
                    header: true,
                    namesRoute: switch (defaultTargetPlatform) {
                      TargetPlatform.iOS || TargetPlatform.macOS => null,
                      _ => true,
                    },
                    // The Material above sets bodyMedium, which would add its
                    // letter spacing to the title.
                    child: DefaultTextStyle(
                      style: appBarTheme.titleTextStyle ??
                          theme.textTheme.titleLarge ??
                          const TextStyle(),
                      child: Text(
                        titleText,
                        style: theme.coreTypography.titleMediumSemiBold
                            .copyWith(color: theme.coreColors.textHeadline),
                      ),
                    ),
                  ),
                ),
        ),
        SizedBox(width: spacing),
      ],
    );
  }

  SystemUiOverlayStyle _overlayStyle(ThemeData theme, Color transparent) {
    final style =
        ThemeData.estimateBrightnessForColor(barColor) == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;
    return SystemUiOverlayStyle(
      statusBarColor: theme.useMaterial3 ? transparent : null,
      statusBarBrightness: style.statusBarBrightness,
      statusBarIconBrightness: style.statusBarIconBrightness,
      systemStatusBarContrastEnforced: style.systemStatusBarContrastEnforced,
    );
  }
}

import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';

/// A one-line error under or inside a form or list: a red error icon, the
/// message in the error colour and, optionally, a link-style action such as
/// "Try again".
///
/// The icon, the optional title and the message are one live region, so a
/// screen reader announces them when the row appears. The action is its own
/// button; its tap zone is at least 48 dp square. The row knows nothing about
/// what failed: the caller passes the already localised [message] and decides
/// what [onAction] does.
class CoreInlineErrorRow extends StatelessWidget {
  /// The error text, already localised. Wraps onto more lines when long.
  final String message;

  /// A bold first line above [message] that names what failed, already
  /// localised, such as "Size not added". The icon then sits on its first
  /// line. Null, empty or only whitespace shows [message] alone.
  final String? title;

  /// Link-style text after the message, e.g. "Try again"; given with
  /// [onAction] or not at all. Must not be empty or only whitespace.
  final String? actionLabel;

  /// Called when [actionLabel] is tapped.
  final VoidCallback? onAction;

  /// Key of the action's tap zone, so a test can find the action.
  final Key? actionKey;

  /// Whether the action shows its disabled look and ignores taps, for example
  /// while the retry it starts is running. The label stays, the tap zone keeps
  /// its size, Tab skips it and a screen reader reads it as disabled. Only
  /// valid together with [actionLabel].
  final bool isActionDisabled;

  /// Creates an inline error row.
  const CoreInlineErrorRow({
    super.key,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.isActionDisabled = false,
  })  : assert((actionLabel == null) == (onAction == null)),
        assert(!isActionDisabled || actionLabel != null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.coreColors;
    final typography = theme.coreTypography;
    final action = actionLabel;
    final messageStyle = typography.bodySmallRegular.copyWith(
      color: colors.textError,
    );
    final titleStyle = typography.bodyMediumSemiBold.copyWith(
      color: colors.textError,
    );
    final title = switch (this.title) {
      final String text when text.trim().isNotEmpty => text,
      _ => null,
    };
    final leadStyle = title == null ? messageStyle : titleStyle;
    final firstLineHeight = MediaQuery.textScalerOf(context)
        .scale((leadStyle.fontSize ?? 0) * (leadStyle.height ?? 1));

    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: firstLineHeight,
                    child: Center(
                      child: CoreIconWidget(
                        icon: CoreIcons.error,
                        size: CoreIconSize.size16,
                        color: colors.iconRed,
                      ),
                    ),
                  ),
                  const SizedBox(width: CoreSpacing.space2),
                  Expanded(
                    // Its own Material gives the text the theme's default
                    // style, so the text does not fall back to Flutter's
                    // error style (a yellow double underline) when no
                    // Material is above the row.
                    child: Material(
                      type: MaterialType.transparency,
                      child: title == null
                          ? Text(message, style: messageStyle)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: titleStyle),
                                Text(message, style: messageStyle),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: CoreSpacing.space3),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: CoreTextLink(
                key: actionKey,
                label: action,
                onPressed: isActionDisabled ? null : onAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

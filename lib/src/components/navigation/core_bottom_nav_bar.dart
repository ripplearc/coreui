import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../drawn_text_style.dart';

/// Describes a single bottom navigation tab.
///
/// Each tab has an [icon] and a text [label]. The label is shown only for the
/// active tab; inactive tabs show the icon only.
///
/// ### Example
/// ```dart
/// // 2-tab variant
/// const tabs = [
///   BottomNavTab(icon: CoreIcons.calculation, label: 'Calculations'),
///   BottomNavTab(icon: CoreIcons.cost,        label: 'Estimates'),
/// ];
///
/// // 4-tab variant
/// const tabs = [
///   BottomNavTab(icon: CoreIcons.home,      label: 'Home'),
///   BottomNavTab(icon: CoreIcons.calculate, label: 'Calculations'),
///   BottomNavTab(icon: CoreIcons.cost,      label: 'Estimation'),
///   BottomNavTab(icon: CoreIcons.members,   label: 'Members'),
/// ];
/// ```
class BottomNavTab {
  /// The icon displayed for this tab.
  final CoreIconData icon;

  /// The text label displayed when the tab is active.
  final String label;

  /// Creates a tab with an [icon] and a [label].
  const BottomNavTab({
    required this.icon,
    required this.label,
  });
}

/// Bottom navigation bar with 2–4 tabs and an optional trailing circular
/// action button (e.g., a calculator shortcut).
///
/// This is a fully controlled widget:
/// - The parent owns selection via [selectedIndex].
/// - User interactions are reported via [onTabSelected].
/// - [tabs] must contain between 2 and 4 items (enforced by assert).
///
/// ### Behavior
/// - A sliding “pill” animates beneath the active tab.
/// - Active tab shows icon + label; inactive tabs show the icon only.
/// - Animations use [animationDuration] and `Curves.easeOut`.
///
/// ### Theming
/// If an [AppColorsExtension] is present in the theme, its colors are used
/// (text, icons, borders, backgrounds). Otherwise CoreUI fallbacks are applied
/// (e.g., [CoreTextColors], [CoreIconColors], [CoreBackgroundColors]).
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: [
///       AppColorsExtension(
///         // define your palette here...
///       ),
///     ],
///   ),
///   home: const HomeScreen(),
/// );
/// ```
///
/// ### Layout & Responsiveness
/// The bar scales its paddings, icon/label sizes, and pill dimensions from
/// design ratios. Wrap in padding/margins that fit your app’s layout.
/// An inactive tab is never narrower than 48 dp; on narrow screens the gaps
/// and side padding shrink first, then the active pill. A tab's whole slot
/// takes the touch, and its press is drawn at the pill's height on every tab.
///
/// ### Accessibility
/// - Labels are text and respect text scaling. The active label takes the
///   text size while it fits its tab; past that it is drawn at the largest
///   size that fits, but not below 10 dp: a very long label is drawn at 10 dp
///   and can fade at its end. This holds with bold text too.
/// - Use concise, descriptive [BottomNavTab.label]s.
/// - Pass [actionButtonSemanticLabel] to announce the trailing action button to screen readers.
/// - A screen reader double tap selects a tab or presses the action button.
///   Without [actionButtonSemanticLabel] the action button has no name.
///
/// ### Debug note
/// During the selection animation, you might briefly see a debug-only
/// `RenderFlex overflow` warning as the label fades in while the container
/// expands. This resolves within the same frame and does not appear or hide
/// content in release/profile builds.
///
/// ---
/// ## Examples
///
/// ### 1) Basic usage
/// ```dart
/// class HomeScreen extends StatefulWidget {
///   const HomeScreen({super.key});
///   @override
///   State<HomeScreen> createState() => _HomeScreenState();
/// }
///
/// class _HomeScreenState extends State<HomeScreen> {
///   int _index = 0;
///
///   static const _tabs = [
///     BottomNavTab(icon: CoreIcons.home,      label: 'Home'),
///     BottomNavTab(icon: CoreIcons.calculate, label: 'Calculations'),
///     BottomNavTab(icon: CoreIcons.cost,      label: 'Estimation'),
///     BottomNavTab(icon: CoreIcons.members,   label: 'Members'),
///   ];
///
///   @override
///   Widget build(BuildContext context) {
///     return Scaffold(
///       body: Center(child: Text('Tab: ${_tabs[_index].label}')),
///       bottomNavigationBar: SafeArea(
///         minimum: const EdgeInsets.all(16),
///         child: CoreBottomNavBar(
///           tabs: _tabs,
///           selectedIndex: _index,
///           onTabSelected: (i) => setState(() => _index = i),
///         ),
///       ),
///     );
///   }
/// }
/// ```
///
/// ### 2) With trailing action button
/// ```dart
/// CoreBottomNavBar(
///   tabs: _tabs,
///   selectedIndex: _index,
///   onTabSelected: (i) => setState(() => _index = i),
///   onActionButtonPressed: () {
///     // e.g., open quick calculator
///     Navigator.of(context).pushNamed('/quick-calc');
///   },
/// )
/// ```
///
/// ### 3) External state (BLoC)
/// ```dart
/// CoreBottomNavBar(
///   tabs: _tabs,
///   selectedIndex: context.select((BottomNavBloc b) => b.state.index),
///   onTabSelected: (i) =>
///       context.read<BottomNavBloc>().add(BottomNavTabSelectedEvent(i)),
/// )
/// ```

class CoreBottomNavBar extends StatefulWidget {
  /// Finds the layer the tab at [index] draws its pressed ink on. It sits
  /// above the dark bar and the active pill, so the ink can be seen.
  static Key tabInkLayerKey(int index) =>
      ValueKey('core_bottom_nav_bar_tab_ink_layer_$index');

  /// The tabs rendered by the navigation bar.
  ///
  /// Must contain between 2 and 4 items; otherwise the widget asserts.
  final List<BottomNavTab> tabs;

  /// The index of the currently selected tab.
  ///
  /// This value is owned by the parent and should be updated when
  /// [onTabSelected] is invoked.
  final int selectedIndex;

  /// Called when the user selects a tab by tapping it.
  ///
  /// Update [selectedIndex] in the parent to reflect the new value.
  final ValueChanged<int> onTabSelected;

  /// The duration for the pill slide, width, and label fade animations.
  ///
  /// Defaults to 600ms to match CoreUI motion guidelines.
  final Duration animationDuration;

  /// If provided, displays a trailing circular action button and invokes this
  /// callback when the button is tapped.
  ///
  /// If null, no trailing button is shown.
  final VoidCallback? onActionButtonPressed;

  /// Semantic label announced by screen readers for the trailing action button.
  ///
  /// Should be a localized string provided by the caller. When null, the
  /// trailing button renders without a semantic label (backward compatible).
  final String? actionButtonSemanticLabel;

  /// Creates a bar with 2 to 4 [tabs]; any other count fails an assert.
  const CoreBottomNavBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    this.animationDuration = const Duration(milliseconds: 600),
    this.onActionButtonPressed,
    this.actionButtonSemanticLabel,
  }) : assert(
          tabs.length >= 2 && tabs.length <= 4,
          'CoreBottomNavBar requires between 2 and 4 tabs',
        );

  @override
  State<CoreBottomNavBar> createState() => _CoreBottomNavBarState();
}

class _CoreBottomNavBarState extends State<CoreBottomNavBar> {
  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).coreColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _computeLayout(constraints.maxWidth - 16);
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: appColors.pageBackground,
            borderRadius: BorderRadius.circular(layout.actionButtonSize),
            boxShadow: [
              BoxShadow(
                color: appColors.shadowGrey6,
                offset: const Offset(0, 2),
                blurRadius: 4,
                spreadRadius: -2,
              ),
              BoxShadow(
                color: appColors.shadowGrey10,
                offset: const Offset(0, 4),
                blurRadius: 8,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Row(
            children: [
              _buildNavTabRow(appColors, layout),
              SizedBox(width: layout.tabRowTrailingIconGap),
              _buildTrailingICon(appColors, layout),
            ],
          ),
        );
      },
    );
  }

  // --- Layout Computation ---

  _NavLayout _computeLayout(double maxWidth) {
    final n = widget.tabs.length;

    // Sizing scale: always uses the canonical 4-tab base width so that
    // actionButtonSize, tabHeight, iconSize, and font stay constant for a
    // given screen width regardless of tab count.
    final scale = maxWidth / _BaseBottomNavBarDimensions.baseNavBarWidth4;

    final actionButtonSize =
        _BaseBottomNavBarDimensions.baseActionButton * scale;
    final tabRowTrailingIconGap =
        _BaseBottomNavBarDimensions.baseTabRowTrailingIconGap * scale;
    final tabRowBarWidth = maxWidth - actionButtonSize - tabRowTrailingIconGap;
    final tabHeight = actionButtonSize;

    // Row scale: lets tab widths and gaps flex with tab count while keeping
    // actionButtonSize/tabHeight/iconSize/font fixed.
    final baseTabRowWidth =
        2 * _BaseBottomNavBarDimensions.baseTabRowBarHorizontalPad +
            _BaseBottomNavBarDimensions.baseActiveTabWidth +
            (n - 1) * _BaseBottomNavBarDimensions.baseInactiveTabWidth +
            (n - 1) * _BaseBottomNavBarDimensions.baseTabGap;
    final rowScale = tabRowBarWidth / baseTabRowWidth;

    // An inactive tab never drops below the 48 dp tap target. On narrow
    // screens the gaps and side padding give up the extra width first, so the
    // active label keeps its room; the active pill shrinks only after that.
    final scaledInactiveTabWidth =
        _BaseBottomNavBarDimensions.baseInactiveTabWidth * rowScale;
    final inactiveTabWidth =
        math.max(kMinInteractiveDimension, scaledInactiveTabWidth);
    final scaledPad =
        _BaseBottomNavBarDimensions.baseTabRowBarHorizontalPad * rowScale;
    final scaledGap = _BaseBottomNavBarDimensions.baseTabGap * rowScale;
    final spacingScale = math.max(
        0.0,
        1 -
            (n - 1) *
                (inactiveTabWidth - scaledInactiveTabWidth) /
                (2 * scaledPad + (n - 1) * scaledGap));
    final barHorizontalPad = scaledPad * spacingScale;
    final tabGap = scaledGap * spacingScale;
    final activeTabWidth = tabRowBarWidth -
        2 * barHorizontalPad -
        (n - 1) * (inactiveTabWidth + tabGap);

    final pillHeight = tabHeight * _BottomNavBarRatios.pillHeight;
    final pillRadius = tabHeight / 2;
    final iconSize = tabHeight * _BottomNavBarRatios.iconSize;
    final labelFontSize = tabHeight * _BottomNavBarRatios.labelFontSize;
    final tabInnerPad = tabHeight * _BottomNavBarRatios.tabInnerPad;
    final iconLabelGap = tabHeight * _BottomNavBarRatios.iconLabelGap;

    final pillLeft = widget.selectedIndex * (inactiveTabWidth + tabGap);

    return _NavLayout(
      bottomNavBarWidth: maxWidth,
      tabRowBarWidth: tabRowBarWidth,
      tabRowTrailingIconGap: tabRowTrailingIconGap,
      actionButtonSize: actionButtonSize,
      barHorizontalPad: barHorizontalPad,
      tabGap: tabGap,
      inactiveTabWidth: inactiveTabWidth,
      activeTabWidth: activeTabWidth,
      tabHeight: tabHeight,
      pillHeight: pillHeight,
      pillRadius: pillRadius,
      iconSize: iconSize,
      labelFontSize: labelFontSize,
      tabInnerPad: tabInnerPad,
      iconLabelGap: iconLabelGap,
      pillLeft: pillLeft,
    );
  }

  Widget _buildNavTabRow(AppColorsExtension colors, _NavLayout layout) {
    return Container(
      width: layout.tabRowBarWidth,
      padding: EdgeInsets.symmetric(horizontal: layout.barHorizontalPad),
      decoration: BoxDecoration(
        color: colors.backgroundDarkGray,
        borderRadius: BorderRadius.circular(layout.pillRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          _buildSlidingPill(colors, layout),
          _buildTabs(colors, layout),
        ],
      ),
    );
  }

  Widget _buildSlidingPill(AppColorsExtension colors, _NavLayout layout) {
    return AnimatedPositioned(
      duration: widget.animationDuration,
      curve: Curves.easeOut,
      left: layout.pillLeft,
      width: layout.activeTabWidth,
      height: layout.pillHeight,
      child: Container(
        decoration: BoxDecoration(
          color: colors.pageBackground,
          border: Border.all(
              color: colors.lineMid, width: 2),
          borderRadius: BorderRadius.circular(layout.pillRadius),
        ),
      ),
    );
  }

  Widget _buildTabs(AppColorsExtension colors, _NavLayout layout) {
    return Row(
      children: [
        for (var index = 0; index < widget.tabs.length; index++) ...[
          _buildTab(colors, layout, index),
          if (index != widget.tabs.length - 1) SizedBox(width: layout.tabGap),
        ],
      ],
    );
  }

  static const _labelFitSteps = 12;
  static const _minLabelFontSize = 10.0;

  TextScaler _labelTextScaler(
      String label, TextStyle style, _NavLayout layout) {
    final room = layout.activeTabWidth -
        2 * layout.tabInnerPad -
        layout.iconSize -
        layout.iconLabelGap;
    final fontSize = style.fontSize ?? layout.labelFontSize;
    final painter = TextPainter(
      text: TextSpan(text: label, style: context.drawnTextStyle(style)),
      textDirection: Directionality.of(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    );
    final textScaler = MediaQuery.textScalerOf(context);
    painter
      ..textScaler = textScaler
      ..layout();
    if (painter.width <= room || room <= 0) {
      painter.dispose();
      return textScaler;
    }
    // Letter and word spacing do not grow with the font, so the width is not
    // in proportion to the font size: halve the gap between a size that fits
    // and one that is too wide instead.
    var fitting = 0.0;
    var tooWide = textScaler.scale(fontSize);
    for (var step = 0; step < _labelFitSteps; step++) {
      final size = (fitting + tooWide) / 2;
      painter
        ..textScaler = TextScaler.linear(size / fontSize)
        ..layout();
      if (painter.width <= room) {
        fitting = size;
      } else {
        tooWide = size;
      }
    }
    painter.dispose();
    // No size fits when the spacing alone is wider than the tab; the label
    // then keeps the text size and its end fades, as it did before.
    if (fitting == 0) return textScaler;
    // The minimum keeps a long label readable, but never draws it larger than
    // the text size the user chose.
    return TextScaler.linear(
      math.max(
            fitting,
            math.min(_minLabelFontSize, textScaler.scale(fontSize)),
          ) /
          fontSize,
    );
  }

  Widget _buildTab(AppColorsExtension colors, _NavLayout layout, int index) {
    final typography = Theme.of(context).coreTypography;

    final isActive = index == widget.selectedIndex;
    final width = isActive ? layout.activeTabWidth : layout.inactiveTabWidth;
    final labelStyle = typography.bodySmallMedium.copyWith(
      fontSize: layout.labelFontSize,
      color: colors.textLink,
    );

    return Semantics(
      label: widget.tabs[index].label,
      button: true,
      container: true,
      onTap: () => widget.onTabSelected(index),
      // One node per tab that carries the label and the tap, so the icon and
      // the active label below are not read again.
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: widget.animationDuration,
        curve: Curves.easeOut,
        width: width,
        height: layout.tabHeight,
        // On top of the dark bar and the pill, so the press can be seen.
        child: Material(
          key: CoreBottomNavBar.tabInkLayerKey(index),
          type: MaterialType.transparency,
          // The padding sits inside the InkWell, so the whole slot, at least
          // 48 dp wide, takes the touch; the press is drawn at the pill's
          // height, inside the bar, on every tab.
          child: _PillHeightInkWell(
            pillHeight: layout.pillHeight,
            borderRadius: BorderRadius.circular(layout.pillRadius),
            onTap: () => widget.onTabSelected(index),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: layout.tabInnerPad),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CoreIconWidget(
                    icon: widget.tabs[index].icon,
                    size: layout.iconSize,
                    color: isActive ? colors.iconDark : colors.iconGrayMid,
                  ),
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: widget.animationDuration,
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeOut,
                      layoutBuilder: (currentChild, previousChildren) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          for (final prev in previousChildren)
                            Opacity(opacity: 0.2, child: prev),
                          if (currentChild != null) currentChild,
                        ],
                      ),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: isActive
                          ? Padding(
                              key: ValueKey('active-$index'),
                              padding:
                                  EdgeInsets.only(left: layout.iconLabelGap),
                              child: Text(
                                widget.tabs[index].label,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: labelStyle,
                                // The label takes the text size while it fits
                                // the active tab, and past that the largest
                                // size that fits, down to 10 dp. The fade is
                                // seen while the tab widens, and at the end
                                // of a very long label.
                                textScaler: _labelTextScaler(
                                  widget.tabs[index].label,
                                  labelStyle,
                                  layout,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(key: ValueKey('inactive')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrailingICon(AppColorsExtension colors, _NavLayout layout) {
    final icon = CoreIconWidget(
      icon: CoreIcons.calculator,
      color: colors.iconWhite,
      size: layout.actionButtonSize *
          (_BaseBottomNavBarDimensions.baseIconSize /
              _BaseBottomNavBarDimensions.baseActionButton),
      onTap: widget.onActionButtonPressed,
    );
    return Container(
      width: layout.actionButtonSize,
      height: layout.actionButtonSize,
      decoration: BoxDecoration(
        color: colors.backgroundDarkGray,
        borderRadius: BorderRadius.circular(layout.actionButtonSize / 2),
      ),
      child: Center(
        child: widget.actionButtonSemanticLabel != null
            ? Semantics(
                label: widget.actionButtonSemanticLabel,
                button: true,
                enabled: widget.onActionButtonPressed != null,
                onTap: widget.onActionButtonPressed,
                // This node carries the label and the tap; the icon is
                // decoration.
                excludeSemantics: true,
                child: icon,
              )
            : icon,
      ),
    );
  }
}

class _BaseBottomNavBarDimensions {
  static const double baseActionButton = 52;
  static const double baseInactiveTabWidth = 40;
  static const double baseActiveTabWidth = 124;
  static const double baseTabHeight = 52;
  static const double basePillHeight = 40;
  static const double baseIconSize = 24;
  static const double baseLabelFontSize = 12;
  static const double baseTabRowTrailingIconGap = 8;
  static const double baseTabInnerPad = 8;
  static const double baseTabRowBarHorizontalPad = 6;
  static const double baseTabGap = 4;
  static const double baseIconLabelGap = 4;

  // Canonical total width for n=4; used as the tab-count-independent
  // reference so sizing (button, icon, font) is consistent on a given screen.
  static const double baseNavBarWidth4 =
      2 * baseTabRowBarHorizontalPad +
      baseActiveTabWidth +
      3 * baseInactiveTabWidth +
      3 * baseTabGap +
      baseTabRowTrailingIconGap +
      baseActionButton;
}

class _BottomNavBarRatios {
  static const double pillHeight = _BaseBottomNavBarDimensions.basePillHeight /
      _BaseBottomNavBarDimensions.baseTabHeight;
  static const double iconSize = _BaseBottomNavBarDimensions.baseIconSize /
      _BaseBottomNavBarDimensions.baseTabHeight;
  static const double labelFontSize =
      _BaseBottomNavBarDimensions.baseLabelFontSize /
          _BaseBottomNavBarDimensions.baseTabHeight;
  static const double tabInnerPad =
      _BaseBottomNavBarDimensions.baseTabInnerPad /
          _BaseBottomNavBarDimensions.baseTabHeight;
  static const double iconLabelGap =
      _BaseBottomNavBarDimensions.baseIconLabelGap /
          _BaseBottomNavBarDimensions.baseTabHeight;
}

/// Holds all computed layout values derived from the available width.
class _NavLayout {
  final double bottomNavBarWidth;
  final double tabRowBarWidth;
  final double tabRowTrailingIconGap;
  final double actionButtonSize;
  final double barHorizontalPad;
  final double tabGap;
  final double inactiveTabWidth;
  final double activeTabWidth;
  final double tabHeight;
  final double pillHeight;
  final double pillRadius;
  final double iconSize;
  final double labelFontSize;
  final double tabInnerPad;
  final double iconLabelGap;
  final double pillLeft;

  const _NavLayout({
    required this.bottomNavBarWidth,
    required this.tabRowBarWidth,
    required this.tabRowTrailingIconGap,
    required this.actionButtonSize,
    required this.barHorizontalPad,
    required this.tabGap,
    required this.inactiveTabWidth,
    required this.activeTabWidth,
    required this.tabHeight,
    required this.pillHeight,
    required this.pillRadius,
    required this.iconSize,
    required this.labelFontSize,
    required this.tabInnerPad,
    required this.iconLabelGap,
    required this.pillLeft,
  });
}

class _PillHeightInkWell extends InkWell {
  const _PillHeightInkWell({
    required this.pillHeight,
    super.borderRadius,
    super.onTap,
    super.child,
  });

  final double pillHeight;

  @override
  RectCallback getRectCallback(RenderBox referenceBox) => () => Rect.fromCenter(
        center: referenceBox.size.center(Offset.zero),
        width: referenceBox.size.width,
        height: pillHeight,
      );
}

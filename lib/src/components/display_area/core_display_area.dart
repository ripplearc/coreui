import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../../ripplearc_coreui.dart';
import '../calculator_chips/core_calculator_chip_theme.dart';
import '../navigation/parts/title_and_actions_layout.dart';
import 'dependent_key_label.dart';
import 'display_area_stage_controller.dart' as logic;

part 'display_area_sections/history_panel/banded_wrap.dart';
part 'display_area_sections/history_panel/history_chips.dart';
part 'display_area_sections/history_panel/history_panel.dart';
part 'display_area_sections/label_section.dart';
part 'display_area_sections/value_section.dart';

/// Shared animation duration used across all display-area expansion transitions.
const Duration _kDisplayAreaAnimationDuration = Duration(milliseconds: 300);

/// A self-contained display area with a gesture-driven multi-stage expansion.
///
/// [hasError] toggles the error state. When true, [errorTitle] replaces the
/// value display and [errorMessage] appears as an error chip.
///
/// ## Dependent keys
///
/// An answer keeps its assumption on screen: [dependentKeys] renders a row of
/// pills under the value — editable assumptions (`Rate: $12.3/ft²`), toggles
/// that respell the value (`Shown as: in/12in`), and one-time offers
/// (`Re-input 38.30° as 38°30′`). The row is end-aligned and scrolls
/// horizontally when the pills outgrow the width.
///
/// ## Accessibility
///
/// The value text is a live region: a screen reader announces the new value
/// (or [errorTitle]) whenever it changes, so a result computed from the
/// keyboard is heard without moving focus. Each dependent-key pill announces
/// its label — or [CoreDependentKeyData.semanticsLabel] — followed by
/// [CoreDependentKeyData.semanticsHint], the spoken counterpart of the
/// trailing icon that says what a tap does.
///
/// With [stageActions] the value also carries the three actions a screen
/// reader offers in place of the swipes: whole tape, earlier session and
/// history. Each one moves the display, then reads the new stage politely;
/// the focus stays on the value at every stage. While there is no value to
/// read and no [errorTitle] in its place, the display itself is that stop:
/// it reads [label] and carries the actions. Without a label it reads
/// [historyPlaceholder] over an empty tape, and
/// [CoreDisplayStageActions.displayLabel] once the tape has a chip.
///
/// ## Test keys
///
/// Every dependent-key pill carries a stable [Key] for Patrol and widget
/// tests: [CoreDependentKeyData.testKey], or [dependentKeyTestKey] by
/// position in the rendered row.
///
/// ## Swipe interaction
///
/// **When chips fit in two rows or fewer** (`chipsList.length ≤ 5`):
/// - 1st swipe → reveals previous-session chips.
/// - 2nd swipe → full-screen history view.
///
/// **When chips exceed two rows** (`chipsList.length > 5`):
/// - 1st swipe → reveals all current-session chips (haptic feedback).
/// - 2nd swipe → reveals previous-session chips (haptic feedback).
/// - 3rd swipe → full-screen history view.
///
/// The close icon and its reserved space are hidden in
/// [DisplayAreaStage.expandedPrevious] and [DisplayAreaStage.fullScreen].
/// Use [onStageChanged] to react to stage transitions — for example to
/// animate a keyboard component out of view.
///
/// ## Who owns the stage
///
/// Without [stage] the area keeps its own stage: a swipe moves it and
/// [onStageChanged] reports the move. With [stage] the consumer owns it: the
/// area always shows the stage it is given, a swipe only reports the stage
/// it asks for, and the area moves once the consumer passes that stage back.
/// A change of [stage] animates as a swipe does, so a control outside the
/// area, such as View on a "Saved to history" card, can open the history.
///
/// ## The top row's end
///
/// [topRowTrailing] is a fixed place for one 48 dp control, the calculator's
/// History button, at the end of the top row. It is on the centre line of
/// the close icon and stays put at every stage, whatever is on the tape, so
/// the chips, the placeholder and [emptyTapeTrailing] leave it 44 dp. In
/// [DisplayAreaStage.fullScreen] it shares its row with [historyTitle], and
/// the list scrolls under that row.
///
/// ## Large text
///
/// The collapsed area is 228 dp tall at the default text size and at any
/// smaller one. At a larger text size it grows with what it shows, up to
/// 228 dp times the scale of the text, so the value stays visible: at 200%
/// a chip, a two-line label and the value need about 240 dp, and the area
/// is that tall. Past that limit the area still cuts what does not fit, as
/// a long placeholder that wraps onto many lines can. The scale is read
/// from the chips' value text (`bodyMediumSemiBold`, 14 dp), because small
/// text grows the most. A widget in [labelTrailing] moves the limit up by
/// what it adds to a one-line title row, 22 dp at the default text size.
///
/// Each of the two chip rows the collapsed tape shows is as tall as a chip's
/// 48 dp box, or as the chip's visible pill once the text makes that taller,
/// from about 190% text up. The close icon of the collapsed area is centred
/// on the first row at every text size and stays beside that row when the
/// chips wrap onto more rows. In [DisplayAreaStage.expandedCurrent] the icon
/// is not centred on the chips, which have 12 dp of padding above them there:
/// it stays at the top of the row, where it is at the default text size, at
/// every text size. With [topRowTrailing] the icon is centred on that
/// widget's square in both stages, so the two stay on one line.
class CoreDisplayArea extends StatefulWidget {
  /// Chip-count threshold. More than this value activates the three-stage path.
  static const int _twoRowChipThreshold = 5;

  /// The default [Key] of the pill at [index] in [resolvedDependentKeys]:
  /// `calc_dep_pill_<index>`. [CoreDependentKeyData.testKey] overrides it.
  static Key dependentKeyTestKey(int index) => ValueKey('calc_dep_pill_$index');

  /// Creates a display area. Pass [restoreSemanticsLabel] with
  /// [onPreviousSessionTapped], or the assert fails.
  const CoreDisplayArea({
    super.key,
    this.onClose,
    required this.closeSemanticLabel,
    this.chipsList = const [],
    this.previousSessions = const [],
    required this.historyPlaceholder,
    this.label,
    this.isTyping = false,
    this.labelTrailing,
    this.value,
    this.hasError = false,
    this.errorMessage = '',
    this.errorTitle = '',
    this.dependentKeys = const [],
    @Deprecated('Use dependentKeys. The single-pill adapter is removed in the '
        'next minor release.')
    this.dependentKeyLabel,
    @Deprecated('Use dependentKeys. The single-pill adapter is removed in the '
        'next minor release.')
    this.dependentKeyValue,
    @Deprecated('Use dependentKeys. The single-pill adapter is removed in the '
        'next minor release.')
    this.onPressedDependentKey,
    this.stage,
    this.onStageChanged,
    this.onPreviousSessionTapped,
    this.restoreSemanticsLabel,
    this.emptyTapeTrailing,
    this.topRowTrailing,
    this.historyTitle,
    this.historyTitleFocusNode,
    this.historyEmptyState,
    this.stageActions,
    this.workedFirstBand,
  }) : assert(
          onPreviousSessionTapped == null || restoreSemanticsLabel != null,
          'A tappable session card needs restoreSemanticsLabel: a control a '
          'screen reader cannot announce is invisible to it.',
        );

  /// Called when the user taps the close icon.
  final VoidCallback? onClose;

  /// The semantic label announced by screen readers for the close icon.
  ///
  /// Required: localisation is the consumer's responsibility. Pass a localised
  /// string from the app layer:
  /// ```dart
  /// closeSemanticLabel: AppLocalizations.of(context).closeButton,
  /// ```
  final String closeSemanticLabel;

  /// Current-session chips displayed in the history panel.
  /// Defaults to an empty list.
  final List<CoreCalculatorChip> chipsList;

  /// Past sessions revealed in [DisplayAreaStage.expandedPrevious]
  /// and [DisplayAreaStage.fullScreen].
  /// Defaults to an empty list.
  final List<CoreHistorySessionData> previousSessions;

  /// Placeholder text shown when [chipsList] is empty.
  ///
  /// Required: localisation is the consumer's responsibility. Pass a localised
  /// string from the app layer:
  /// ```dart
  /// historyPlaceholder: AppLocalizations.of(context).historyPlaceholder,
  /// ```
  final String historyPlaceholder;

  /// A widget placed at the end of the row that shows [historyPlaceholder]
  /// while [chipsList] is empty: the calculator's System of units pill.
  /// Defaults to `null`, which leaves the row as it was.
  ///
  /// The row makes room for it: the placeholder takes the width that is left
  /// between the close icon and the widget and wraps when it needs to, so the
  /// two never overlap on a narrow phone. The widget is laid out at its own
  /// width, so keep it to a short word: a wide one leaves the placeholder
  /// little room. It leaves with the placeholder: not rendered once the tape
  /// has a chip, nor in [DisplayAreaStage.expandedPrevious] and
  /// [DisplayAreaStage.fullScreen], where the close icon and its row are
  /// hidden. The widget brings its own semantics; a tappable one should carry
  /// a label.
  ///
  /// With a widget in the slot the row is at least 48 dp tall, the library's
  /// tap target, 8 dp more than the 40 dp close icon alone, and the area
  /// absorbs it. A small [CoreButton], as below, already meets that target:
  /// its 36 dp body sits in its own 48 dp hit area, so it needs no second
  /// one.
  ///
  /// The close icon and the widget are centred on that first 48 dp and stay
  /// at the top of the row. A widget taller than 48 dp, such as a small
  /// [CoreButton] at the largest text size, starts at the top of the row
  /// instead, and the close icon stays centred on the first 48 dp, a few dp
  /// above the widget's centre. A placeholder that wraps past it at a large
  /// text size grows the row downward and moves neither of them. When the
  /// placeholder's longest word no longer fits beside the widget, the widget
  /// moves under the placeholder, at the end, so no word breaks and the value
  /// stays in the collapsed area.
  /// ```dart
  /// emptyTapeTrailing: CoreButton(
  ///   size: CoreButtonSize.small,
  ///   variant: CoreButtonVariant.secondary,
  ///   fullWidth: false,
  ///   semanticsLabel: l10n.unitSystemPill(state.unitSystem),
  ///   onPressed: () => bloc.add(const UnitSystemSwitched()),
  ///   child: Text(l10n.unitSystemName(state.unitSystem)),
  /// ),
  /// ```
  final Widget? emptyTapeTrailing;

  /// A control at the end of the top row that stays in every stage and never
  /// moves: the calculator's History button. Defaults to `null`, which leaves
  /// every row as it was.
  ///
  /// The widget is laid out in a 48 dp square whose centre is on the centre
  /// line of the close icon, 8 dp below the top of the area. The square ends
  /// 12 dp from the area's edge, so it takes 44 dp from the row beside it,
  /// and [emptyTapeTrailing] sits before it. It keeps its focus from stage to
  /// stage.
  /// ```dart
  /// topRowTrailing: CoreStandardIconButton(
  ///   icon: CoreIcons.history,
  ///   semanticLabel: l10n.historyButton,
  ///   focusNode: historyButtonFocus,
  ///   onTap: () => bloc.add(const HistoryOpened()),
  /// ),
  /// ```
  final Widget? topRowTrailing;

  /// The title over the list in [DisplayAreaStage.fullScreen], a heading for
  /// screen readers. Defaults to `null`; null or empty shows no title.
  final String? historyTitle;

  /// Focus node for [historyTitle], for an app that moves the focus to the
  /// list when it opens it. The title is never a stop of its own for the Tab
  /// key. Unused without a title.
  final FocusNode? historyTitleFocusNode;

  /// Shown in [DisplayAreaStage.fullScreen] in place of the list while
  /// [previousSessions] is empty, centred in the list's room. Defaults to
  /// `null`, which leaves the room blank.
  ///
  /// With it the area also stays in [DisplayAreaStage.fullScreen] when the
  /// last session goes there.
  final Widget? historyEmptyState;

  /// The words of the three screen-reader actions of the display, and its
  /// name while the tape has chips but there is nothing else to read.
  /// Defaults to `null`, no actions.
  ///
  /// "Show earlier session" is left out while [previousSessions] is empty,
  /// and "Open history" while it is empty and there is no
  /// [historyEmptyState] to show. An action asks for its stage as a swipe
  /// does, through [onStageChanged]. The actions sit on the value, and on
  /// the display itself while there is no value to read, so one stop has
  /// them at a time.
  final CoreDisplayStageActions? stageActions;

  /// The chips of [chipsList] a grey band is drawn behind: the part of the
  /// chain that is worked first, `2` and `+3` in `2 + 3 × 4` (UX Design Doc
  /// rule 4.6). The band is drawn behind the chips, so no chip moves and
  /// the gaps do not change. It reaches 6 dp past the chips at each side
  /// and 4 dp above and below, into the 8 dp gaps, with 12 dp corners and a
  /// 1 px edge; chips on one run share a box and a span that wraps gets a
  /// box per run. A span that runs past the last chip stops at the last
  /// chip, and one that starts past it draws nothing, so the band is never
  /// behind the error chip.
  ///
  /// The band fades in over 150 ms when the span arrives and out the same
  /// way when it goes, while the chips it was behind are still on the tape;
  /// when the tape is replaced or cut short, in the same build or later,
  /// while it fades, it goes at once. A screen reader hears [CoreWorkedFirstBand.semanticsLabel] once,
  /// then each chip as its own stop, and hears nothing for a span that
  /// covers no chip. A session card shows its own band, with no fade,
  /// through [CoreHistorySessionData.workedFirstBand]. Defaults to `null`,
  /// no band.
  /// The consumer works the span out from the keys; the area only shows it.
  /// ```dart
  /// workedFirstBand: CoreWorkedFirstBand(
  ///   start: 0,
  ///   end: 1,
  ///   semanticsLabel: l10n.workedFirst('2 plus 3', '5'),
  /// ),
  /// ```
  final CoreWorkedFirstBand? workedFirstBand;

  /// Main label text shown in the label section. Defaults to `null`.
  final String? label;

  /// Whether to display a typing-animation indicator next to [label].
  /// Defaults to `false`.
  final bool isTyping;

  /// A widget at the end of the title row, right of [label]: a
  /// [CoreUnitSwitch] with the answer in its other units. Defaults to `null`,
  /// which leaves the row as it was.
  ///
  /// It gets the width the label leaves, less a 16 dp gap, and sits at the end
  /// of it, so it must take less than its own width when there is not enough,
  /// as [CoreUnitSwitch] does by scrolling. The label keeps its width first
  /// and leaves at least 48 dp. With a widget in the slot the row is at least
  /// 48 dp tall, the library's tap target, where the label alone is 26 dp. The
  /// collapsed area may grow by that difference past its 228 dp, so two rows of
  /// chips, the value and its pills still fit: they need 240 dp together.
  ///
  /// The widget shows in every [DisplayAreaStage], also with no [label], and
  /// brings its own semantics. Pass `null` for a display that never shows
  /// other units. When some answers have other units and some have none, such
  /// as a cost, pass an empty box (`const SizedBox.shrink()`) for those that
  /// have none. The row then stays 48 dp high, and the value does not
  /// move.
  final Widget? labelTrailing;

  /// Main value text shown in the value section. Defaults to `null`.
  final String? value;

  /// Whether the display area is in an error state. Defaults to `false`.
  final bool hasError;

  /// Error message shown as a chip when [hasError] is `true`.
  final String errorMessage;

  /// The error title to display in the value section when [hasError] is true.
  /// Defaults to 'Error'.
  final String errorTitle;

  /// The pills rendered under the value, in order. Defaults to an empty list.
  ///
  /// The row is end-aligned and scrolls horizontally: when the pills outgrow
  /// the width the trailing pill stays in view and the leading ones scroll in
  /// from the start edge. Every user-facing string on a pill comes from the
  /// consumer: the label, the value and the optional
  /// [CoreDependentKeyData.semanticsLabel].
  final List<CoreDependentKeyData> dependentKeys;

  /// Label for the legacy single dependent-key pill. Defaults to `null`.
  ///
  /// Deprecated adapter: rendered as one [CoreDependentKeyKind.editable] pill
  /// appended after [dependentKeys]. Use [dependentKeys] instead.
  @Deprecated('Use dependentKeys. The single-pill adapter is removed in the '
      'next minor release.')
  final String? dependentKeyLabel;

  /// Value for the legacy single dependent-key pill. Defaults to `null`.
  ///
  /// Deprecated adapter: see [dependentKeyLabel].
  @Deprecated('Use dependentKeys. The single-pill adapter is removed in the '
      'next minor release.')
  final String? dependentKeyValue;

  /// Called when the user taps the legacy single dependent-key pill.
  ///
  /// Deprecated adapter: see [dependentKeyLabel].
  @Deprecated('Use dependentKeys. The single-pill adapter is removed in the '
      'next minor release.')
  final VoidCallback? onPressedDependentKey;

  /// The pills `build` renders: [dependentKeys] followed by the legacy
  /// single pill when [dependentKeyLabel] or [dependentKeyValue] is set.
  ///
  /// Exposed so tests can assert the adapter without reaching into the
  /// widget tree; `build` consumes this same getter.
  @visibleForTesting
  List<CoreDependentKeyData> get resolvedDependentKeys {
    final legacyLabel = dependentKeyLabel;
    final legacyValue = dependentKeyValue;
    final hasLegacy = (legacyLabel?.isNotEmpty ?? false) ||
        (legacyValue?.isNotEmpty ?? false);
    return [
      ...dependentKeys,
      if (hasLegacy)
        CoreDependentKeyData(
          label: legacyLabel ?? '',
          value: legacyValue ?? '',
          kind: CoreDependentKeyKind.editable,
          onPressed: onPressedDependentKey,
        ),
    ];
  }

  /// Called with a session's `id` when the user taps its card in the history
  /// panel, so the consumer can restore that tape.
  ///
  /// Only sessions carrying a [CoreHistorySessionData.id] are tappable; the
  /// rest render as plain cards. Requires [restoreSemanticsLabel].
  /// ```dart
  /// onPreviousSessionTapped: (id) => controller.restoreSession(id),
  /// ```
  final ValueChanged<String>? onPreviousSessionTapped;

  /// The semantic label announced by screen readers for a session card.
  ///
  /// Required alongside [onPreviousSessionTapped]: localisation is the
  /// consumer's responsibility. Pass a localised string from the app layer:
  /// ```dart
  /// restoreSemanticsLabel: AppLocalizations.of(context).restoreSession,
  /// ```
  final String? restoreSemanticsLabel;

  /// The stage to show, owned by the consumer. Defaults to `null`, which
  /// leaves the stage to the area and its swipes.
  ///
  /// The area shows exactly this stage and animates to a new one as it does
  /// after a swipe, with no haptic feedback and no [onStageChanged] call, as
  /// the consumer asked for the move itself. Pass the stage [onStageChanged]
  /// reports back in, or the swipes do nothing.
  ///
  /// A stage the consumer sets is shown even when [previousSessions] is
  /// empty, though a swipe never opens [DisplayAreaStage.expandedPrevious]
  /// or [DisplayAreaStage.fullScreen] over an empty history. When the last
  /// session goes while one of those two is shown, the area asks for the
  /// stage under them through [onStageChanged], except in a full screen that
  /// has a [historyEmptyState] to show.
  /// ```dart
  /// stage: state.historyStage,
  /// onStageChanged: (stage) => bloc.add(HistoryStageChanged(stage)),
  /// ```
  final DisplayAreaStage? stage;

  /// Called whenever the expansion stage changes, or, when [stage] is set,
  /// whenever the area asks for another one: after a swipe or one of the
  /// [stageActions], after the close icon is tapped in
  /// [DisplayAreaStage.expandedCurrent], and when the last of
  /// [previousSessions] goes while they are shown.
  ///
  /// Use this to drive external animations — for example sliding a keyboard
  /// component downward as the display area expands:
  /// ```dart
  /// onStageChanged: (stage) => setState(() => _stage = stage),
  /// ```
  final void Function(DisplayAreaStage stage)? onStageChanged;

  @override
  State<CoreDisplayArea> createState() => _CoreDisplayAreaState();
}

class _CoreDisplayAreaState extends State<CoreDisplayArea> {
  final GlobalKey _contentKey = GlobalKey();

  DisplayAreaStage _ownStage = DisplayAreaStage.collapsed;

  DisplayAreaStage get _stage => widget.stage ?? _ownStage;

  bool get _exceedsTwoRows =>
      widget.chipsList.length > CoreDisplayArea._twoRowChipThreshold;

  @override
  void initState() {
    super.initState();
    _ownStage = _stage;
  }

  void _updateStage(DisplayAreaStage next) {
    if (next == _stage) return;
    if (next.index > _stage.index) HapticFeedback.mediumImpact();
    if (next.index < _stage.index) HapticFeedback.lightImpact();
    if (widget.stage == null) setState(() => _ownStage = next);
    widget.onStageChanged?.call(next);
  }

  @override
  void didUpdateWidget(CoreDisplayArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    final consumerMovedTheStage =
        widget.stage != null && widget.stage != oldWidget.stage;
    _ownStage = _stage;
    if (widget.previousSessions.isEmpty &&
        oldWidget.previousSessions.isNotEmpty &&
        !consumerMovedTheStage) {
      // onStageChanged may rebuild the app, which a build must not do.
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _leaveAnEmptiedHistory());
    }
  }

  void _leaveAnEmptiedHistory() {
    if (!mounted || widget.previousSessions.isNotEmpty) return;
    if (_stage == DisplayAreaStage.expandedPrevious ||
        (_stage == DisplayAreaStage.fullScreen &&
            widget.historyEmptyState == null)) {
      _updateStage(_wholeTapeStage);
    }
  }

  DisplayAreaStage get _wholeTapeStage => _exceedsTwoRows
      ? DisplayAreaStage.expandedCurrent
      : DisplayAreaStage.collapsed;

  void _moveByAction(DisplayAreaStage next, String announcement) {
    _updateStage(next);
    if (announcement.isEmpty) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      announcement,
      Directionality.of(context),
    );
  }

  Map<CustomSemanticsAction, VoidCallback> get _stageActions {
    final words = widget.stageActions;
    if (words == null) return const {};
    final hasSessions = widget.previousSessions.isNotEmpty;
    return {
      if (words.showWholeTapeLabel.isNotEmpty)
        CustomSemanticsAction(label: words.showWholeTapeLabel): () =>
            _moveByAction(_wholeTapeStage, words.wholeTapeAnnouncement),
      if (hasSessions && words.showEarlierSessionLabel.isNotEmpty)
        CustomSemanticsAction(label: words.showEarlierSessionLabel): () =>
            _moveByAction(
              DisplayAreaStage.expandedPrevious,
              words.earlierSessionAnnouncement,
            ),
      if ((hasSessions || widget.historyEmptyState != null) &&
          words.openHistoryLabel.isNotEmpty)
        CustomSemanticsAction(label: words.openHistoryLabel): () =>
            _moveByAction(
              DisplayAreaStage.fullScreen,
              words.historyAnnouncement,
            ),
    };
  }

  void _handleCollapse() {
    _updateStage(DisplayAreaStage.collapsed);
    widget.onClose?.call();
  }

  static const int _kSwipeVelocityThreshold = 80;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final mq = MediaQuery.of(context);
    final dependentKeys = widget.resolvedDependentKeys;
    final hasValue = widget.value?.isNotEmpty ?? false;
    final readsValue =
        hasValue || (widget.hasError && widget.errorTitle.isNotEmpty);
    final stageActions = _stageActions;
    final displayHasTheActions = !readsValue && stageActions.isNotEmpty;
    final nameWithNoLabel = widget.chipsList.isEmpty
        ? widget.historyPlaceholder
        : widget.stageActions?.displayLabel;

    final columnChildren = <Widget>[
      Flexible(
        flex: _stage == DisplayAreaStage.fullScreen ? 1 : 0,
        child: _HistoryPanel(
          key: const Key('display_area_history_panel'),
          onClose: _handleCollapse,
          closeSemanticLabel: widget.closeSemanticLabel,
          chipsList: widget.chipsList,
          previousSessions: widget.previousSessions,
          historyPlaceholder: widget.historyPlaceholder,
          displayReadsPlaceholder: displayHasTheActions,
          errorMessage: widget.errorMessage,
          hasError: widget.hasError,
          stage: _stage,
          showCurrentChips: _stage != DisplayAreaStage.fullScreen,
          onPreviousSessionTapped: widget.onPreviousSessionTapped,
          restoreSemanticsLabel: widget.restoreSemanticsLabel,
          emptyTapeTrailing: widget.emptyTapeTrailing,
          topRowTrailing: widget.topRowTrailing,
          historyTitle: widget.historyTitle,
          historyTitleFocusNode: widget.historyTitleFocusNode,
          historyEmptyState: widget.historyEmptyState,
          workedFirstBand: widget.workedFirstBand,
        ),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          color: _stage == DisplayAreaStage.fullScreen
              ? colors.backgroundBlueLight
              : colors.transparent,
          borderRadius: _stage == DisplayAreaStage.fullScreen
              ? const BorderRadius.vertical(
                  top: Radius.circular(CoreSpacing.space7))
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: CoreSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_stage == DisplayAreaStage.fullScreen) ...[
                const SizedBox(height: CoreSpacing.space3),
                const _DragHandle(),
                _HistoryChips(
                  chipsList: widget.chipsList,
                  hasError: widget.hasError,
                  errorMessage: widget.errorMessage,
                  isCollapsed: false,
                  band: widget.workedFirstBand,
                ),
              ],
              if ((widget.label?.isNotEmpty ?? false) ||
                  widget.isTyping ||
                  widget.labelTrailing != null)
                _LabelSection(
                  label: widget.label,
                  isTyping: widget.isTyping,
                  trailing: widget.labelTrailing,
                  displayReadsLabel: displayHasTheActions,
                ),
              if (hasValue || widget.hasError || dependentKeys.isNotEmpty)
                _ValueSection(
                  key: const Key('display_area_value_section'),
                  value: widget.value,
                  hasError: widget.hasError,
                  errorTitle: widget.errorTitle,
                  dependentKeys: dependentKeys,
                  stageActions: stageActions,
                ),
              if (_stage != DisplayAreaStage.collapsed)
                const SizedBox(height: CoreSpacing.space5),
              if (_stage == DisplayAreaStage.fullScreen)
                const SizedBox(height: CoreSpacing.space10),
            ],
          ),
        ),
      ),
    ];

    final innerColumn = Column(
      // The column leaves the scroll view at full screen; the key keeps the
      // focus of its buttons and the semantics node of the value.
      key: _contentKey,
      mainAxisSize: _stage == DisplayAreaStage.fullScreen
          ? MainAxisSize.max
          : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: columnChildren,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;

        if (velocity > _kSwipeVelocityThreshold) {
          final nextStage = logic.DisplayAreaStageController.next(
            _stage,
            exceedsTwoRows: _exceedsTwoRows,
          );
          if (widget.previousSessions.isEmpty &&
              (nextStage == DisplayAreaStage.expandedPrevious ||
                  nextStage == DisplayAreaStage.fullScreen)) {
            return;
          }
          _updateStage(nextStage);
        } else if (velocity < -_kSwipeVelocityThreshold) {
          final nextStage = logic.DisplayAreaStageController.previous(
            _stage,
            exceedsTwoRows: _exceedsTwoRows,
            hasPreviousSessions: widget.previousSessions.isNotEmpty,
          );
          _updateStage(nextStage);
        }
      },
      child: AnimatedSize(
        duration: _kDisplayAreaAnimationDuration,
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: _StageActionsStop(
          actions: displayHasTheActions ? stageActions : const {},
          label: (widget.label?.isNotEmpty ?? false)
              ? widget.label
              : nameWithNoLabel,
          child: Container(
            width: double.infinity,
            height: _stage == DisplayAreaStage.fullScreen
                ? mq.size.height - mq.padding.vertical - mq.viewInsets.bottom
                : null,
            constraints: _stage == DisplayAreaStage.collapsed
                ? BoxConstraints(
                    minHeight: CoreSpacing.space57,
                    maxHeight: CoreSpacing.space57 *
                            _HistoryChips.largeTextFactor(context, typography) +
                        (widget.labelTrailing == null
                            ? 0
                            : _LabelSection.extraHeightOfTrailing(context)),
                  )
                : null,
            decoration: BoxDecoration(
              color: _stage == DisplayAreaStage.fullScreen
                  ? colors.backgroundBlueMid
                  : colors.backgroundBlueLight,
              borderRadius: _stage == DisplayAreaStage.fullScreen
                  ? BorderRadius.zero
                  : const BorderRadius.only(
                      bottomLeft: Radius.circular(CoreSpacing.space7),
                      bottomRight: Radius.circular(CoreSpacing.space7),
                    ),
            ),
            child: _stage == DisplayAreaStage.fullScreen
                ? innerColumn
                : SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: innerColumn,
                  ),
          ),
        ),
      ),
    );
  }
}

class _StageActionsStop extends StatelessWidget {
  const _StageActionsStop({
    required this.actions,
    required this.label,
    required this.child,
  });

  final Map<CustomSemanticsAction, VoidCallback> actions;
  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
        explicitChildNodes: actions.isNotEmpty,
        label: actions.isEmpty ? null : label,
        customSemanticsActions: actions.isEmpty ? null : actions,
        child: child,
      );
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    return Center(
      child: Container(
        width: CoreSpacing.space8,
        height: 2,
        margin: const EdgeInsets.only(bottom: CoreSpacing.space4),
        decoration: BoxDecoration(
          color: colors.lineDarkOutline,
          borderRadius: BorderRadius.circular(CoreSpacing.space1),
        ),
      ),
    );
  }
}

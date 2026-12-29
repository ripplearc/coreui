import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import '../blocs/display_area_bloc.dart';
import '../showcase_keyboard_semantics.dart';

/// A showcase screen demonstrating [CoreDisplayArea] with multi-stage
/// swipe-to-expand interaction alongside [CoreKeyboard].
///
/// As the display area expands through its stages the keyboard slides
/// progressively downward, disappearing entirely in the full-screen stage.
class DisplayAreaShowcaseScreen extends StatefulWidget {
  const DisplayAreaShowcaseScreen({super.key});

  @override
  State<DisplayAreaShowcaseScreen> createState() =>
      _DisplayAreaShowcaseScreenState();
}

class _DisplayAreaShowcaseScreenState extends State<DisplayAreaShowcaseScreen> {
  DisplayAreaStage _currentStage = DisplayAreaStage.collapsed;
  GroupNameType _currentGroup = _basicGeometryGroup;
  UnitSystem _unitSystem = UnitSystem.imperial;

  static const GroupNameType _basicGeometryGroup =
      GroupNameType(id: 'Basic Geometry', label: 'Basic Geometry');
  static const GroupNameType _materialsGroup =
      GroupNameType(id: 'Materials', label: 'Materials');
  static const GroupNameType _trigonometryGroup =
      GroupNameType(id: 'Trigonometry', label: 'Trigonometry');

  /// The tape a restore tap brings back. A real consumer would hold these in
  /// its own store; the showcase keeps them here so [_restoreSession] can look
  /// one up by the id the callback reports.
  static const List<CoreHistorySessionData> _previousSessions = [
    CoreHistorySessionData(
      id: 'session-may-24',
      dateLabel: 'May 24, 2026',
      value: '12.0',
      chipsList: [
        CoreCalculatorChip(
          type: CoreCalculatorChipType.disabled,
          label: 'Length',
          value: '10 ft',
        ),
        CoreCalculatorChip(
          type: CoreCalculatorChipType.disabled,
          label: 'Width',
          value: '12 ft',
        ),
      ],
    ),
    CoreHistorySessionData(
      id: 'session-yesterday',
      dateLabel: 'Yesterday',
      value: '10.5',
      workedFirstBand: CoreWorkedFirstBand(
        start: 0,
        end: 1,
        semanticsLabel: 'Worked first',
      ),
      chipsList: [
        CoreCalculatorChip(
          type: CoreCalculatorChipType.disabled,
          label: 'Rise',
          value: '8.4 ft',
        ),
        CoreCalculatorChip(
          type: CoreCalculatorChipType.disabled,
          label: 'Run',
          value: '0.8 ft',
        ),
      ],
    ),
  ];

  List<FunctionGroup> _groups = [
    FunctionGroup(
      name: _basicGeometryGroup,
      keys: [
        KeyType(groupName: 'Basic Geometry', id: 'Width', label: 'Width'),
        KeyType(groupName: 'Basic Geometry', id: 'Length', label: 'Length'),
        KeyType(groupName: 'Basic Geometry', id: 'Height', label: 'Height'),
        KeyType(groupName: 'Basic Geometry', id: 'Pitch', label: 'Pitch'),
        KeyType(groupName: 'Basic Geometry', id: 'Circle', label: 'Circle'),
        KeyType(groupName: 'Basic Geometry', id: 'Rise', label: 'Rise'),
        KeyType(groupName: 'Basic Geometry', id: 'Run', label: 'Run'),
        KeyType(groupName: 'Basic Geometry', id: 'Radius', label: 'Radius'),
        KeyType(
          groupName: 'Basic Geometry',
          id: 'PitchRise',
          label: 'Pitch-rise per 12in run',
        ),
      ],
    ),
    FunctionGroup(
      name: _materialsGroup,
      keys: [
        KeyType(groupName: 'Materials', id: 'Lbs', label: 'Lbs'),
        KeyType(groupName: 'Materials', id: 'Kg', label: 'Kg'),
        KeyType(groupName: 'Materials', id: 'Tons', label: 'Tons'),
        KeyType(groupName: 'Materials', id: 'Drywall', label: 'Drywall'),
        KeyType(groupName: 'Materials', id: 'Fence', label: 'Fence'),
        KeyType(groupName: 'Materials', id: 'Cost', label: 'Cost'),
      ],
    ),
    FunctionGroup(
      name: _trigonometryGroup,
      keys: [
        KeyType(groupName: 'Trigonometry', id: 'SIN', label: 'SIN'),
        KeyType(groupName: 'Trigonometry', id: 'COS', label: 'COS'),
        KeyType(groupName: 'Trigonometry', id: 'TAN', label: 'TAN'),
      ],
    ),
  ];

  void _switchUnitSystem() {
    setState(() {
      _unitSystem = _unitSystem == UnitSystem.imperial
          ? UnitSystem.metric
          : UnitSystem.imperial;
    });
  }

  Widget _unitSystemPill(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final isImperial = _unitSystem == UnitSystem.imperial;
    return CoreButton(
      size: CoreButtonSize.small,
      variant: CoreButtonVariant.secondary,
      fullWidth: false,
      shadows: CoreShadows.small,
      borderColor: colors.lineMid,
      borderWidth: CoreButton.hairlineBorderWidth,
      trailing: true,
      icon: CoreIconWidget(
        icon: CoreIcons.swapHorizontal,
        color: colors.iconDark,
        size: CoreIconSize.size16,
      ),
      semanticsLabel: 'System of units: ${isImperial ? 'Imperial' : 'Metric'}',
      semanticsHint: isImperial ? 'Switches to metric' : 'Switches to imperial',
      onPressed: _switchUnitSystem,
      child: Text(
        isImperial ? 'Imperial' : 'Metric',
        style: typography.bodySmallSemiBold.copyWith(color: colors.textDark),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final Map<GroupNameType, Color> groupAccentColors = {
      _basicGeometryGroup: colors.keyboardFunctions,
      _materialsGroup: colors.keyboardUnits,
      _trigonometryGroup: colors.textSuccess,
    };

    return BlocProvider(
      create: (context) => DisplayAreaBloc(),
      child: Scaffold(
        backgroundColor: colors.backgroundBlueLight,
        body: SafeArea(
          child: DecoratedBox(
            decoration: BoxDecoration(color: colors.pageBackground),
            child: BlocBuilder<DisplayAreaBloc, DisplayAreaState>(
              builder: (context, state) {
                final bloc = context.read<DisplayAreaBloc>();

                final chips = [
                  ...state.completedChips,
                  if (state.isTyping)
                    if (state.activeInputLabel case final label?)
                      CoreCalculatorChip(
                        label: label,
                        value: state.currentInputValue,
                        type: CoreCalculatorChipType.active,
                      ),
                  if (state.resultChip case final resultChip?) resultChip,
                ];

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: _currentStage != DisplayAreaStage.collapsed
                            ? const NeverScrollableScrollPhysics()
                            : const AlwaysScrollableScrollPhysics(),
                        child: CoreDisplayArea(
                          closeSemanticLabel: 'Close',
                          historyPlaceholder: 'Here will show what you type',
                          label: state.resultLabel ?? state.activeInputLabel,
                          value: state.resultValue ?? state.currentInputValue,
                          hasError: false,
                          isTyping: state.isTyping,
                          onClose: () => bloc.add(const ResetRequested()),
                          stage: _currentStage,
                          onStageChanged: (stage) =>
                              setState(() => _currentStage = stage),
                          dependentKeys: state.dependentKeys,
                          chipsList: chips,
                          onPreviousSessionTapped: (id) =>
                              _restoreSession(context, id),
                          restoreSemanticsLabel: 'Restore this calculation',
                          previousSessions: _previousSessions,
                          emptyTapeTrailing: _unitSystemPill(context),
                          topRowTrailing: CoreStandardIconButton(
                            icon: CoreIcons.history,
                            semanticLabel: 'History',
                            onTap: () => setState(() =>
                                _currentStage = DisplayAreaStage.fullScreen),
                          ),
                          historyTitle: 'History',
                          stageActions: const CoreDisplayStageActions(
                            showWholeTapeLabel: 'Show whole tape',
                            showEarlierSessionLabel: 'Show earlier session',
                            openHistoryLabel: 'Open history',
                            wholeTapeAnnouncement: 'Whole tape',
                            earlierSessionAnnouncement: 'Earlier session',
                            historyAnnouncement: 'History',
                            displayLabel: 'Display',
                          ),
                          workedFirstBand: chips.length > 2
                              ? const CoreWorkedFirstBand(
                                  start: 0,
                                  end: 1,
                                  semanticsLabel: 'Worked first',
                                )
                              : null,
                        ),
                      ),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 1.0,
                        end: switch (_currentStage) {
                          DisplayAreaStage.collapsed => 1.0,
                          DisplayAreaStage.expandedCurrent => 0.95,
                          DisplayAreaStage.expandedPrevious => 0.75,
                          DisplayAreaStage.fullScreen => 0.0,
                        },
                      ),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      builder: (context, factor, child) {
                        return ClipRect(
                          child: Align(
                            alignment: Alignment.topCenter,
                            heightFactor: factor,
                            child: child,
                          ),
                        );
                      },
                      child: CoreKeyboard(
                        semantics: showcaseKeyboardSemantics,
                        labels: showcaseKeyboardLabels,
                        currentGroup: _currentGroup,
                        allGroups: _groups,
                        onDigitPressed: (digit) =>
                            bloc.add(DigitPressed(digit.label)),
                        onUnitSelected: (unit) =>
                            bloc.add(UnitSelected(unit.label)),
                        onOperatorPressed: (op) =>
                            bloc.add(OperatorPressed(op.symbol)),
                        onControlAction: (_) {},
                        onResultTapped: () =>
                            bloc.add(const OperatorPressed('=')),
                        onGroupSelected: (group) =>
                            setState(() => _currentGroup = group),
                        onGroupsReordered: (oldIndex, newIndex) => setState(() {
                          final next = List.of(_groups);
                          next.insert(newIndex, next.removeAt(oldIndex));
                          _groups = next;
                        }),
                        currentUnitSystem: _unitSystem,
                        onKeyTapped: (key) => bloc.add(KeySelected(key.label)),
                        onUnitSystemChanged: (system) =>
                            setState(() => _unitSystem = system),
                        groupAccentColors: groupAccentColors,
                        result: const ResultType(label: '='),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _restoreSession(BuildContext context, String id) {
    final session = _previousSessions.firstWhere((session) => session.id == id);
    CoreToast.showReceipt(
      context,
      'Restored from history',
      'Undo',
      () => _report(context, 'Undo tapped — the current tape comes back'),
      highlight: session.dateLabel,
    );
  }

  void _report(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

part of '../../core_display_area.dart';

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({
    super.key,
    this.onClose,
    required this.closeSemanticLabel,
    required this.chipsList,
    this.previousSessions = const [],
    required this.historyPlaceholder,
    required this.hasError,
    required this.errorMessage,
    required this.stage,
    this.showCurrentChips = true,
    this.onPreviousSessionTapped,
    this.restoreSemanticsLabel,
    this.emptyTapeTrailing,
    this.workedFirstBand,
  });

  final VoidCallback? onClose;
  final String closeSemanticLabel;
  final List<CoreCalculatorChip> chipsList;
  final List<CoreHistorySessionData> previousSessions;
  final String historyPlaceholder;
  final bool hasError;
  final String errorMessage;
  final DisplayAreaStage stage;
  final bool showCurrentChips;
  final ValueChanged<String>? onPreviousSessionTapped;
  final String? restoreSemanticsLabel;
  final Widget? emptyTapeTrailing;
  final CoreWorkedFirstBand? workedFirstBand;

  static const double _closeBorderWidth = 1.5;
  static const double _trailingRowMinHeight = CoreSpacing.space12;

  bool get _showCloseIcon =>
      stage == DisplayAreaStage.collapsed ||
      stage == DisplayAreaStage.expandedCurrent;

  bool get _showPreviousSection =>
      (stage == DisplayAreaStage.expandedPrevious ||
          stage == DisplayAreaStage.fullScreen) &&
      previousSessions.isNotEmpty;

  bool get _isCollapsed => stage == DisplayAreaStage.collapsed;

  bool get _isFullScreen => stage == DisplayAreaStage.fullScreen;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    return SafeArea(
      top: stage != DisplayAreaStage.fullScreen,
      child: Column(
        mainAxisSize: _isFullScreen ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPreviousSection(colors),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CoreSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height:
                      _isCollapsed ? CoreSpacing.space2 : CoreSpacing.space3,
                ),
                if (stage == DisplayAreaStage.expandedPrevious)
                  const _DragHandle(),
                _buildChipsRow(context, colors, typography),
                if (!_isCollapsed) const SizedBox(height: CoreSpacing.space1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousSection(AppColorsExtension colors) {
    final previousSection = _showPreviousSection
        ? Container(
            width: double.infinity,
            color: colors.backgroundBlueMid,
            padding: const EdgeInsets.only(
              top: CoreSpacing.space3,
              bottom: CoreSpacing.space3,
            ),
            child: _PreviousChipsSection(
              key: const Key('display_area_previous_section'),
              sessions: previousSessions,
              limitToLast: stage == DisplayAreaStage.expandedPrevious,
              onSessionTapped: onPreviousSessionTapped,
              restoreSemanticsLabel: restoreSemanticsLabel,
            ),
          )
        : const SizedBox.shrink();

    if (_isFullScreen && _showPreviousSection) {
      return Expanded(
        child: SingleChildScrollView(
          reverse: true,
          child: previousSection,
        ),
      );
    }

    return AnimatedSize(
      duration: _kDisplayAreaAnimationDuration,
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: previousSection,
    );
  }

  Widget _buildChipsRow(BuildContext context, AppColorsExtension colors,
      AppTypographyExtension typography) {
    if (!showCurrentChips) return const SizedBox.shrink();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chipsList.isEmpty)
          Expanded(
            child: Padding(
              // Keeps the close button 12 dp below the collapsed card's top.
              padding: EdgeInsets.only(
                top: _isCollapsed ? CoreSpacing.space1 : 0,
              ),
              child: _buildCloseIcon(colors: colors, typography: typography),
            ),
          )
        else
          _alignedWithFirstChipRow(
            context,
            _buildCloseIcon(colors: colors, typography: typography),
            typography,
          ),
        if (chipsList.isNotEmpty)
          Expanded(
            child: _HistoryChips(
              chipsList: chipsList,
              hasError: hasError,
              errorMessage: errorMessage,
              isCollapsed: _isCollapsed,
              band: workedFirstBand,
            ),
          )
      ],
    );
  }

  Widget _buildCloseIcon(
      {required AppColorsExtension colors,
      required AppTypographyExtension typography}) {
    final trailing = chipsList.isEmpty ? emptyTapeTrailing : null;
    final closeIcon = Container(
      decoration: BoxDecoration(
        color: colors.backgroundBlueMid,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.outlineFocus,
          width: _closeBorderWidth,
        ),
      ),
      child: CoreIconWidget(
        icon: CoreIcons.cross,
        size: CoreIconSize.size24,
        color: colors.iconDark,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.all(CoreSpacing.space1),
        onTap: onClose,
        semanticLabel: closeSemanticLabel,
      ),
    );
    final placeholder = Text(
      historyPlaceholder,
      style: typography.bodyMediumRegular.copyWith(color: colors.textHeadline),
    );
    return AnimatedSize(
      duration: _kDisplayAreaAnimationDuration,
      curve: Curves.easeInOut,
      alignment: Alignment.centerLeft,
      child: _showCloseIcon
          ? Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: trailing == null
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (trailing == null)
                  closeIcon
                else
                  _centredAtRowTop(closeIcon),
                const SizedBox(width: CoreSpacing.space2),
                if (chipsList.isEmpty && trailing == null)
                  Flexible(child: placeholder),
                if (trailing != null) ...[
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: _trailingRowMinHeight,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [placeholder],
                      ),
                    ),
                  ),
                  const SizedBox(width: CoreSpacing.space2),
                  _centredAtRowTop(trailing),
                ],
              ],
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _alignedWithFirstChipRow(
    BuildContext context,
    Widget closeIcon,
    AppTypographyExtension typography,
  ) {
    if (!_isCollapsed) return closeIcon;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: _HistoryChips.chipRowHeight(context, typography),
      ),
      child: Align(widthFactor: 1, heightFactor: 1, child: closeIcon),
    );
  }

  Widget _centredAtRowTop(Widget child) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _trailingRowMinHeight),
      child: Align(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

class _PreviousChipsSection extends StatelessWidget {
  const _PreviousChipsSection({
    super.key,
    required this.sessions,
    this.limitToLast = false,
    this.onSessionTapped,
    this.restoreSemanticsLabel,
  });

  final List<CoreHistorySessionData> sessions;
  final bool limitToLast;
  final ValueChanged<String>? onSessionTapped;
  final String? restoreSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    assert(() {
      if (onSessionTapped == null) return true;
      final ids = sessions
          .map((session) => session.id)
          .whereType<String>()
          .where((id) => id.isNotEmpty);
      return ids.toSet().length == ids.length;
    }(),
        'previousSessions must carry unique ids: onPreviousSessionTapped '
        'reports an id, and a repeated one cannot say which session the user '
        'tapped.');

    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    final start =
        limitToLast ? (sessions.length - 1).clamp(0, sessions.length) : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = start; i < sessions.length; i++) ...[
          if (i > start)
            SizedBox(
              height: CoreSpacing.space4,
              child: Center(
                child: CoreDivider(color: colors.lineDarkOutline),
              ),
            ),
          _buildSessionCard(sessions[i], colors, typography),
        ],
      ],
    );
  }

  Widget _buildSessionCard(
    CoreHistorySessionData session,
    AppColorsExtension colors,
    AppTypographyExtension typography,
  ) {
    final card = Padding(
      padding: const EdgeInsets.symmetric(horizontal: CoreSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: CoreSpacing.space4),
          Text(
            session.dateLabel,
            style: typography.titleMediumSemiBold.copyWith(
              color: colors.textDark,
            ),
          ),
          const SizedBox(height: CoreSpacing.space5),
          _AnnouncedBandedWrap(
            spacing: CoreSpacing.space2,
            runSpacing: CoreSpacing.space2,
            band: _bandPaintFor(
              session.workedFirstBand,
              chipCount: session.chipsList.length,
              colors: colors,
            ),
            label: _bandLabelToAnnounce(
              session.workedFirstBand,
              chipCount: session.chipsList.length,
            ),
            children: session.chipsList,
          ),
          const SizedBox(height: CoreSpacing.space5),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              session.value,
              style: typography.headlineLargeSemiBold
                  .copyWith(color: colors.textDark),
            ),
          ),
          const SizedBox(height: CoreSpacing.space1),
        ],
      ),
    );

    final id = session.id;
    final onTap = onSessionTapped;
    final label = restoreSemanticsLabel;
    if (id == null ||
        id.isEmpty ||
        onTap == null ||
        label == null ||
        label.isEmpty) {
      return card;
    }

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: true,
        label: label,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: Key('display_area_previous_session_$id'),
            onTap: () => onTap(id),
            splashFactory: NoSplash.splashFactory,
            highlightColor: colors.transparent,
            hoverColor: colors.transparent,
            child: ExcludeFocus(
              child: IgnorePointer(child: card),
            ),
          ),
        ),
      ),
    );
  }
}

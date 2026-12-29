part of '../../core_display_area.dart';

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({
    super.key,
    this.onClose,
    required this.closeSemanticLabel,
    required this.chipsList,
    this.previousSessions = const [],
    required this.historyPlaceholder,
    this.displayReadsPlaceholder = false,
    required this.hasError,
    required this.errorMessage,
    required this.stage,
    this.showCurrentChips = true,
    this.onPreviousSessionTapped,
    this.restoreSemanticsLabel,
    this.emptyTapeTrailing,
    this.topRowTrailing,
    this.historyTitle,
    this.historyTitleFocusNode,
    this.historyEmptyState,
    this.workedFirstBand,
  });

  final VoidCallback? onClose;
  final String closeSemanticLabel;
  final List<CoreCalculatorChip> chipsList;
  final List<CoreHistorySessionData> previousSessions;
  final String historyPlaceholder;
  final bool displayReadsPlaceholder;
  final bool hasError;
  final String errorMessage;
  final DisplayAreaStage stage;
  final bool showCurrentChips;
  final ValueChanged<String>? onPreviousSessionTapped;
  final String? restoreSemanticsLabel;
  final Widget? emptyTapeTrailing;
  final Widget? topRowTrailing;
  final String? historyTitle;
  final FocusNode? historyTitleFocusNode;
  final Widget? historyEmptyState;
  final CoreWorkedFirstBand? workedFirstBand;

  static const double _closeBorderWidth = 1.5;
  static const double _trailingRowMinHeight = CoreSpacing.space12;
  static const double _topRowTrailingSize = CoreSpacing.space12;
  static const double _topRowTrailingEnd = CoreSpacing.space3;
  static const double _roomForTopRowTrailing =
      _topRowTrailingSize + _topRowTrailingEnd - CoreSpacing.space4;

  bool get _showCloseIcon =>
      stage == DisplayAreaStage.collapsed ||
      stage == DisplayAreaStage.expandedCurrent;

  bool get _showPreviousSection =>
      (stage == DisplayAreaStage.expandedPrevious ||
          stage == DisplayAreaStage.fullScreen) &&
      previousSessions.isNotEmpty;

  bool get _isCollapsed => stage == DisplayAreaStage.collapsed;

  bool get _isFullScreen => stage == DisplayAreaStage.fullScreen;

  bool get _hasListHeader =>
      _isFullScreen &&
      ((historyTitle ?? '').isNotEmpty || topRowTrailing != null);

  bool get _tapeIsBesideTopRowTrailing =>
      topRowTrailing != null && !_showPreviousSection;

  bool get _emptyRowIsBesideTopRowTrailing =>
      topRowTrailing != null && chipsList.isEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final emptyState = historyEmptyState;

    final content = Column(
      mainAxisSize: _isFullScreen ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_hasListHeader) _buildListHeader(colors, typography),
        if (_isFullScreen && previousSessions.isEmpty && emptyState != null)
          Expanded(
            child: Center(child: SingleChildScrollView(child: emptyState)),
          )
        else
          _buildPreviousSection(colors),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CoreSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: _isCollapsed || _tapeIsBesideTopRowTrailing
                    ? CoreSpacing.space2
                    : CoreSpacing.space3,
              ),
              if (stage == DisplayAreaStage.expandedPrevious)
                const _DragHandle(),
              _buildChipsRow(context, colors, typography),
              if (!_isCollapsed) const SizedBox(height: CoreSpacing.space1),
            ],
          ),
        ),
      ],
    );

    return SafeArea(
      top: !_isFullScreen || _hasListHeader,
      child: _withTopRowTrailing(content),
    );
  }

  Widget _withTopRowTrailing(Widget content) {
    final trailing = topRowTrailing;
    if (trailing == null) return content;
    return SizedBox(
      width: double.infinity,
      child: Stack(
        children: [
          content,
          PositionedDirectional(
            top: CoreSpacing.space2,
            end: _topRowTrailingEnd,
            child: SizedBox.square(
              dimension: _topRowTrailingSize,
              child: Center(child: trailing),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListHeader(
    AppColorsExtension colors,
    AppTypographyExtension typography,
  ) {
    final title = historyTitle ?? '';
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: CoreSpacing.space4,
        top: CoreSpacing.space2,
        end: CoreSpacing.space4 +
            (topRowTrailing == null ? 0 : _roomForTopRowTrailing),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _topRowTrailingSize),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: title.isEmpty
              ? null
              : Semantics(
                  container: true,
                  header: true,
                  child: Focus(
                    focusNode: historyTitleFocusNode,
                    canRequestFocus: historyTitleFocusNode != null,
                    skipTraversal: true,
                    child: Text(
                      title,
                      key: const Key('display_area_history_title'),
                      style: typography.titleLargeSemiBold
                          .copyWith(color: colors.textDark),
                    ),
                  ),
                ),
        ),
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
              roomBesideDate: topRowTrailing == null || _isFullScreen
                  ? 0
                  : _roomForTopRowTrailing,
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
              // Keeps the close button 12 dp below the collapsed card's top;
              // beside the top row's trailing widget the 48 dp row does.
              padding: EdgeInsets.only(
                top: _isCollapsed && !_emptyRowIsBesideTopRowTrailing
                    ? CoreSpacing.space1
                    : 0,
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
          ),
        if (_tapeIsBesideTopRowTrailing)
          const SizedBox(width: _roomForTopRowTrailing),
      ],
    );
  }

  Widget _buildCloseIcon(
      {required AppColorsExtension colors,
      required AppTypographyExtension typography}) {
    final trailing = chipsList.isEmpty ? emptyTapeTrailing : null;
    final startsAtRowTop = trailing != null || _emptyRowIsBesideTopRowTrailing;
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
    final placeholder = ExcludeSemantics(
      excluding: displayReadsPlaceholder,
      child: Text(
        historyPlaceholder,
        style:
            typography.bodyMediumRegular.copyWith(color: colors.textHeadline),
      ),
    );
    final closeRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          startsAtRowTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        if (startsAtRowTop) _centredAtRowTop(closeIcon) else closeIcon,
        const SizedBox(width: CoreSpacing.space2),
        if (chipsList.isEmpty && !startsAtRowTop) Flexible(child: placeholder),
        if (startsAtRowTop)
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
      ],
    );
    return AnimatedSize(
      duration: _kDisplayAreaAnimationDuration,
      curve: Curves.easeInOut,
      alignment: Alignment.centerLeft,
      child: !_showCloseIcon
          ? const SizedBox.shrink()
          : trailing == null
              ? closeRow
              : TitleAndActionsLayout(
                  titleRow: closeRow,
                  actions: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: CoreSpacing.space2,
                    ),
                    child: _centredAtRowTop(trailing),
                  ),
                  stackedPadding: EdgeInsets.zero,
                  centered: false,
                ),
    );
  }

  Widget _alignedWithFirstChipRow(
    BuildContext context,
    Widget closeIcon,
    AppTypographyExtension typography,
  ) {
    if (topRowTrailing != null) return _centredAtRowTop(closeIcon);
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
    this.roomBesideDate = 0,
    this.onSessionTapped,
    this.restoreSemanticsLabel,
  });

  final List<CoreHistorySessionData> sessions;
  final bool limitToLast;
  final double roomBesideDate;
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
          _buildSessionCard(
            sessions[i],
            colors,
            typography,
            roomBesideDate: roomBesideDate,
          ),
        ],
      ],
    );
  }

  Widget _buildSessionCard(
    CoreHistorySessionData session,
    AppColorsExtension colors,
    AppTypographyExtension typography, {
    required double roomBesideDate,
  }) {
    final card = Padding(
      padding: const EdgeInsets.symmetric(horizontal: CoreSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: CoreSpacing.space4),
          Padding(
            padding: EdgeInsetsDirectional.only(end: roomBesideDate),
            child: Text(
              session.dateLabel,
              style: typography.titleMediumSemiBold.copyWith(
                color: colors.textDark,
              ),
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

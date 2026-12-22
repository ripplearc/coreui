part of '../../core_geometry_area.dart';

class _TableLayout {
  const _TableLayout({
    required this.leadingSpace,
    required this.trailingSpace,
    required this.columnWidths,
    required this.endMargin,
    required this.actionsWidth,
    required this.isScrollable,
  });

  final double leadingSpace;
  final double trailingSpace;
  final double endMargin;
  final List<double> columnWidths;

  final double actionsWidth;

  final bool isScrollable;
}

class _SizesTable extends StatefulWidget {
  const _SizesTable({super.key, required this.table});

  final CoreSizesTableData table;

  @override
  State<_SizesTable> createState() => _SizesTableState();
}

class _SizesTableState extends State<_SizesTable>
    with SingleTickerProviderStateMixin {
  int? _recentlyDroppedIndex;

  static const _flashDuration = Duration(milliseconds: 1800);
  static const _flashFade = Interval(0.4, 1, curve: Curves.easeOut);
  static const _scrollToRowDuration = Duration(milliseconds: 300);
  static const _scrollMargin = CoreSpacing.space3;

  final Map<String, GlobalKey> _cardKeys = {};
  CoreSizesRowChange? _changeToShow;
  String? _flashingRowId;

  late final AnimationController _flashController;
  late final Animation<double> _flash;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: _flashDuration,
      // The flash moves nothing, so it keeps its length where the platform's
      // animations are turned off instead of being over in a blink.
      animationBehavior: AnimationBehavior.preserve,
    );
    _flash = Tween<double>(begin: 1, end: 0)
        .chain(CurveTween(curve: _flashFade))
        .animate(_flashController);
  }

  @override
  void didUpdateWidget(_SizesTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    final table = widget.table;
    final rowIds = {for (final row in table.rows) row.id};
    if (table.changedRow != oldWidget.table.changedRow) {
      _changeToShow = table.changedRow;
    }
    final change = _changeToShow;
    if (change == null || !rowIds.contains(change.rowId)) return;
    _changeToShow = null;
    _flashingRowId = change.rowId;
    _flashController.forward(from: 0);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToRow(change.rowId),
    );
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  void _scrollToRow(String rowId) {
    // A lazy list drops a table that is scrolled away in the same frame.
    if (!mounted) return;
    final row = _cardKeys[rowId]?.currentContext?.findRenderObject();
    final scroll = Scrollable.maybeOf(context, axis: Axis.vertical);
    // Not the row's nearest viewport, which is the table's own horizontal one.
    // A page view may stand between the table and the vertical one too.
    final content = _contentOf(scroll);
    if (row == null || scroll == null || content == null) return;
    final position = scroll.position;
    final card = _SizeCard.margin.deflateRect(row.paintBounds);
    final area = MatrixUtils.transformRect(
      row.getTransformTo(content),
      card.inflate(_scrollMargin),
    );
    final viewport = RenderAbstractViewport.of(content);
    double offsetAt(double alignment) =>
        viewport.getOffsetToReveal(content, alignment, rect: area).offset;
    final atStart = offsetAt(0);
    // The smaller of the two, so a row taller than the view shows its start.
    final atEnd = math.min(offsetAt(1), atStart);
    final offset = position.pixels.clamp(atEnd, atStart);
    if (offset == position.pixels) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      position.jumpTo(offset);
      return;
    }
    unawaited(
      position.animateTo(
        offset,
        duration: _scrollToRowDuration,
        curve: Curves.easeInOut,
      ),
    );
  }

  RenderObject? _contentOf(ScrollableState? scroll) {
    var content = context;
    var nearest = Scrollable.maybeOf(content);
    while (nearest != null && nearest != scroll) {
      content = nearest.context;
      nearest = Scrollable.maybeOf(content);
    }
    return content.findRenderObject();
  }

  _SizeCard _card({
    required CoreSizeCardData row,
    required int index,
    required _TableLayout layout,
    required bool isReorderable,
    required bool isHighlighted,
    VoidCallback? onTap,
  }) {
    final table = widget.table;
    return _SizeCard(
      index: index,
      layout: layout,
      values: row.values,
      dragHandleLabel: table.dragHandleLabel,
      isReorderable: isReorderable,
      isHighlighted: isHighlighted,
      flash: row.id == _flashingRowId ? _flash : null,
      cardKey: CoreGeometryArea.rowCardKey(table.id, row.id),
      editButtonKey: CoreGeometryArea.editRowKey(table.id, row.id),
      deleteButtonKey: CoreGeometryArea.deleteRowKey(table.id, row.id),
      editSemanticsLabel: table.editRowSemanticsLabelBuilder?.call(row),
      deleteSemanticsLabel: table.deleteRowSemanticsLabelBuilder?.call(row),
      onEdit: _editRow(row, index),
      onDelete:
          table.onDeleted == null ? null : () => table.onDeleted?.call(row.id),
      onTap: onTap,
    );
  }

  Widget _proxyDecorator(Widget child, int index, Animation<double> animation,
      BuildContext context, _TableLayout layout) {
    final colors = AppColorsExtension.of(context);
    final row = widget.table.rows[index];

    // The proxy renders the same card as the static row. Were it to drop the
    // action buttons it would keep layout's reserved actionsWidth with nothing
    // to put in it, and the value columns would stretch into the gap the moment
    // a drag starts.
    final draggingCard = _card(
      row: row,
      index: index,
      layout: layout,
      isReorderable: true,
      isHighlighted: true,
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? _) {
        final double animValue = Curves.easeInOut.transform(animation.value);
        final double scale = ui.lerpDouble(1, 1.02, animValue) ?? 1.0;
        final double elevation = ui.lerpDouble(0, 6, animValue) ?? 0.0;
        return Transform.scale(
          scale: scale,
          child: Material(
            elevation: elevation,
            color: colors.transparent,
            shadowColor: colors.shadowGrey10,
            child: draggingCard,
          ),
        );
      },
    );
  }

  static const _highlightDuration = 500;

  List<String> get _titles =>
      widget.table.columns.map((column) => column.title).toList();

  bool get _rowsAreEditable =>
      widget.table.onEdit != null || widget.table.onSaved != null;

  VoidCallback? _editRow(CoreSizeCardData row, int index) {
    if (!_rowsAreEditable) return null;
    if (widget.table.onEdit case final onEdit?) {
      return () => onEdit(row, index);
    }
    return () => _openEntrySheet(row: row, index: index);
  }

  Future<void> _openEntrySheet({CoreSizeCardData? row, int? index}) async {
    final table = widget.table;
    final result = await CoreValueEditorSheet.show(
      context: context,
      addSizeTitle: table.addLabel ?? '',
      editSizeTitle: table.editLabel ?? '',
      initialData: row,
      initialIndex: index,
      titles: _titles,
      resultLabel: row == null
          ? (table.addResultLabel ?? '')
          : (table.editResultLabel ?? ''),
      unitOptions: table.unitOptions,
      unitGroupLabel: table.unitGroupLabel,
      keyboardSemantics: table.keyboardSemantics,
      keyboardLabels: table.keyboardLabels,
    );
    if (result != null) {
      widget.table.onSaved?.call(result);
    }
  }

  List<Widget> _buildRows(
    BuildContext context,
    _TableLayout layout,
    AppColorsExtension colors,
  ) {
    final table = widget.table;
    final localizations = MaterialLocalizations.of(context);
    final isReorderable = table.onReordered != null;

    return table.rows.asMap().entries.map((entry) {
      final row = entry.value;
      final index = entry.key;

      // Checked here rather than in the const CoreSizesTableData constructor,
      // which cannot inspect the rows and stay const. Without this the
      // mismatch surfaces inside _SizeCard, whose message names columnWidths —
      // an internal the consumer has no name for.
      assert(
        row.values.length == table.columns.length,
        'CoreSizesTableData "${table.id}": row "${row.id}" has '
        '${row.values.length} values but the table declares '
        '${table.columns.length} columns. Every row must supply exactly one '
        'value per column.',
      );

      return Semantics(
        key: ValueKey(row.id),
        // An empty map still sets SemanticsAction.customAction, which makes a
        // read-only row announce "actions available" and open an empty menu,
        // so pass null when there is nothing to offer.
        customSemanticsActions: table.onDeleted == null
            ? null
            : {
                CustomSemanticsAction(label: localizations.deleteButtonTooltip):
                    () => table.onDeleted?.call(row.id),
              },
        child: Dismissible(
          // 'dismiss_' prefix distinguishes Dismissible's key from the inner
          // Semantics key; ReorderableListView uses the Dismissible key for
          // drag identity, so it must be unique at that level.
          key: ValueKey('dismiss_${row.id}'),
          direction: table.onDeleted == null
              ? DismissDirection.none
              : DismissDirection.endToStart,
          background: Container(
            margin: _SizeCard.margin,
            decoration: BoxDecoration(
              color: colors.statusError,
              borderRadius: BorderRadius.circular(CoreSpacing.space2),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: CoreSpacing.space6),
            child: CoreIconWidget(
              icon: CoreIcons.delete,
              color: colors.iconWhite,
            ),
          ),
          onDismissed: (_) => table.onDeleted?.call(row.id),
          child: KeyedSubtree(
            key: _cardKeys.putIfAbsent(row.id, GlobalKey.new),
            child: _card(
              row: row,
              index: index,
              layout: layout,
              isReorderable: isReorderable,
              isHighlighted: index == _recentlyDroppedIndex,
              onTap: _editRow(row, index),
            ),
          ),
        ),
      );
    }).toList();
  }

  void _handleReorder(int oldIndex, int newIndex) {
    HapticFeedback.lightImpact();
    setState(() {
      _recentlyDroppedIndex = newIndex;
    });
    Future.delayed(const Duration(milliseconds: _highlightDuration), () {
      if (mounted && _recentlyDroppedIndex == newIndex) {
        setState(() {
          _recentlyDroppedIndex = null;
        });
      }
    });
    widget.table.onReordered?.call(oldIndex, newIndex);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final table = widget.table;
    final isReorderable = table.onReordered != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        const leadingSpace = CoreSpacing.space12;
        const trailingSpace = CoreSpacing.space4;
        const columnWidth = CoreSpacing.space16;
        const endMargin = CoreSpacing.space1;

        // Each button is a full 48 dp tap target, so the slot is sized by how
        // many of them the table's callbacks actually render.
        final actionsWidth = (_rowsAreEditable ? _SizeCard.actionSize : 0.0) +
            (table.onDeleted == null ? 0.0 : _SizeCard.actionSize);

        final totalWidth = leadingSpace +
            trailingSpace +
            actionsWidth +
            ((columnWidth + endMargin) * table.columns.length);
        final bool isScrollable = constraints.maxWidth < totalWidth;
        final containerWidth = math.max(constraints.maxWidth, totalWidth);

        final layout = _TableLayout(
          leadingSpace: leadingSpace,
          trailingSpace: trailingSpace,
          endMargin: endMargin,
          columnWidths: List.filled(
            table.columns.length,
            columnWidth,
          ),
          actionsWidth: actionsWidth,
          isScrollable: isScrollable,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SizesHeader(
              titleLabel: table.title,
              addSizeLabel: table.addLabel,
              // An explicit [onAdd] means the app owns the add flow; otherwise
              // the built-in entry sheet handles it and reports via [onSaved].
              onAddTap: table.addLabel == null
                  ? null
                  : table.onAdd ??
                      (table.onSaved == null ? null : _openEntrySheet),
            ),
            const SizedBox(height: CoreSpacing.space1),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: CoreSpacing.space1),
                width: containerWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SizesTableHeader(
                      layout: layout,
                      titles: _titles,
                    ),
                    SizedBox(
                      width: containerWidth,
                      child: isReorderable
                          ? ReorderableListView(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              buildDefaultDragHandles: false,
                              proxyDecorator: (child, index, animation) =>
                                  _proxyDecorator(
                                      child, index, animation, context, layout),
                              onReorderItem: _handleReorder,
                              children: _buildRows(context, layout, colors),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: _buildRows(context, layout, colors),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

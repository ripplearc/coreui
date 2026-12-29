import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../../ripplearc_coreui.dart';
import '../drawn_text_style.dart';

part 'parts/attachments_section.dart';
part 'parts/dimension_card.dart';
part 'parts/dimensions_section.dart';
part 'parts/header_action.dart';
part 'parts/table_sizes/size_card.dart';
part 'parts/table_sizes/sizes_header.dart';
part 'parts/table_sizes/sizes_table.dart';
part 'parts/table_sizes/sizes_table_header.dart';

/// Data class for a single row in the sizes table in the [CoreGeometryArea].
class CoreSizeCardData {
  /// Creates a row with one value per column of its table.
  const CoreSizeCardData({
    required this.id,
    required this.values,
  });

  /// A unique identifier for this row, required for drag-and-drop reordering.
  final String id;

  /// The list of string values for each column in the row.
  final List<String> values;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CoreSizeCardData && listEquals(other.values, values);
  }

  @override
  int get hashCode => Object.hashAll(values);
}

/// A change the app just made to one row of a [CoreSizesTableData], a row it
/// added or rewrote, for the table to show: the row is scrolled into view and
/// flashes once.
///
/// Two changes are equal when both [rowId] and [changeNumber] are, and the
/// table answers a change once, so rebuilding it with an equal one flashes
/// nothing.
class CoreSizesRowChange {
  /// Creates the [changeNumber]-th change, made to the row called [rowId].
  const CoreSizesRowChange({required this.rowId, required this.changeNumber});

  /// The [CoreSizeCardData.id] of the row that changed.
  final String rowId;

  /// Tells one change of a row from the next one of the same row: count it up
  /// with every change.
  final int changeNumber;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoreSizesRowChange &&
          other.rowId == rowId &&
          other.changeNumber == changeNumber;

  @override
  int get hashCode => Object.hash(rowId, changeNumber);
}

/// Describes a single column of a [CoreSizesTableData].
///
/// A column is a header title. Every row supplies one value per column, and
/// the column itself carries no per-cell behaviour.
class CoreSizesColumn {
  /// Creates a column headed by [title].
  const CoreSizesColumn({
    required this.title,
  });

  /// The header text displayed above this column.
  ///
  /// Pass a localised string from the app layer:
  /// ```dart
  /// CoreSizesColumn(title: AppLocalizations.of(context).sizeColumnTitle),
  /// ```
  final String title;
}

/// Describes one titled table rendered inside a [CoreGeometryArea].
///
/// A [CoreGeometryArea] renders one table per entry in its `tables` list, each
/// with its own columns, rows and callbacks. Every callback is optional, and a
/// null callback hides the affordance that drives it: a table with no
/// [onReordered] renders no drag handles, a table with no [addLabel] renders
/// no add action, and a table with neither [onSaved] nor [onEdit] renders no
/// pencil. That lets the same widget express a reorderable, extendable sizes
/// table and a fixed, read-only rates table.
class CoreSizesTableData {
  /// Creates a table. [id] must not be empty, and each callback and
  /// [unitOptions] needs the labels its assert names, such as
  /// [dragHandleLabel] for [onReordered] and [addLabel] for [onAdd].
  const CoreSizesTableData({
    required this.id,
    required this.title,
    required this.columns,
    required this.rows,
    this.changedRow,
    this.addLabel,
    this.editLabel,
    this.addResultLabel,
    this.editResultLabel,
    this.unitOptions,
    this.unitGroupLabel,
    this.keyboardSemantics = CoreKeyboardSemantics.english,
    this.keyboardLabels = CoreKeyboardLabels.english,
    this.dragHandleLabel,
    this.editRowSemanticsLabelBuilder,
    this.deleteRowSemanticsLabelBuilder,
    this.onAdd,
    this.onEdit,
    this.onSaved,
    this.onDeleted,
    this.onReordered,
  })  : assert(
          id != '',
          'CoreSizesTableData: id must not be empty — it identifies the table '
          'across rebuilds and must be unique among sibling tables.',
        ),
        assert(
          onReordered == null || dragHandleLabel != null,
          'CoreSizesTableData: a reorderable table must supply '
          'dragHandleLabel, otherwise its drag handles reach screen readers '
          'unlabelled and announce the row text instead.',
        ),
        assert(
          onSaved == null || onEdit != null || editLabel != null,
          'CoreSizesTableData: a table with onSaved must supply editLabel, '
          'otherwise tapping a row opens the entry sheet with no title.',
        ),
        assert(
          onSaved == null ||
              (addResultLabel != null &&
                  (onEdit != null || editResultLabel != null)),
          'CoreSizesTableData: a table with onSaved must supply '
          'addResultLabel and editResultLabel — they name the entry sheet\'s '
          'commit key, which the sheet never names for itself.',
        ),
        assert(
          unitOptions == null || unitGroupLabel != null,
          'CoreSizesTableData: a table with unitOptions must supply '
          'unitGroupLabel — otherwise the entry sheet\'s unit row names '
          'itself in English. Pass null rather than an empty list for none.',
        ),
        assert(
          (onSaved == null && onEdit == null) ||
              editRowSemanticsLabelBuilder != null,
          'CoreSizesTableData: a table with onSaved or onEdit renders a pencil '
          'on every row, so it must supply editRowSemanticsLabelBuilder — '
          'otherwise the button reaches screen readers unlabelled.',
        ),
        assert(
          onDeleted == null || deleteRowSemanticsLabelBuilder != null,
          'CoreSizesTableData: a table with onDeleted renders a trash button on '
          'every row, so it must supply deleteRowSemanticsLabelBuilder — '
          'otherwise the button reaches screen readers unlabelled.',
        ),
        assert(
          onAdd == null || addLabel != null,
          'CoreSizesTableData: onAdd has no effect without addLabel, which is '
          'what renders the add action.',
        ),
        assert(
          addLabel == null || onAdd != null || onSaved != null,
          'CoreSizesTableData: addLabel needs onAdd or onSaved to act on. '
          'With neither, the add action has nothing to do and is not rendered, '
          'so the label would silently go missing.',
        );

  /// A stable, locale-independent identifier for this table.
  ///
  /// Must be unique among the tables in one [CoreGeometryArea]: it keys the
  /// table's widget, so duplicates raise a "Duplicate keys found" error. It is
  /// deliberately separate from [title] and [columns], which are display
  /// strings — two tables can legitimately share column headers (a rates and a
  /// waste table both showing `Per unit`), and a title changes whenever the
  /// result it interpolates does, which would discard the state the key exists
  /// to preserve.
  final String id;

  /// The title displayed above the table.
  ///
  /// Titles normally interpolate the result they describe, e.g.
  /// `'Sheet quantities for 180ft²'`, so this is required and has no default.
  /// Pass a localised string from the app layer.
  final String title;

  /// The columns rendered in this table, in display order.
  ///
  /// Each row in [rows] must supply exactly one value per column.
  final List<CoreSizesColumn> columns;

  /// The data rows displayed in this table.
  ///
  /// Identifiers must be unique within the table to support reliable
  /// reordering.
  final List<CoreSizeCardData> rows;

  /// The row the app last added or rewrote, or `null` for none.
  ///
  /// When it differs from the one the table was last built with, the row is
  /// scrolled into view inside the nearest vertical scroll view around the
  /// table and flashes once, so the user sees what their Add or Update did.
  /// The row need not be in [rows] yet: a change named before its row arrives
  /// waits for it. A table first built with a change does not flash it, so
  /// one taken off the screen and brought back shows no old change. With the
  /// platform's animations turned off the table jumps to the row, and the row
  /// flashes as before.
  final CoreSizesRowChange? changedRow;

  /// The text displayed for this table's add action.
  ///
  /// Required in practice whenever [onAdd] is provided, since it labels the
  /// button. Pass a localised string from the app layer.
  final String? addLabel;

  /// The title shown by the entry bottom sheet when editing an existing row.
  ///
  /// Pass a localised string from the app layer.
  final String? editLabel;

  /// The commit key's label on the entry sheet when adding a row — "Add" in
  /// the design.
  ///
  /// Kept separate from [addLabel]: that titles the sheet ("Add size") and
  /// labels the add action, while this names the keyboard's equals key.
  final String? addResultLabel;

  /// The commit key's label on the entry sheet when editing a row — "Update"
  /// in the design. The counterpart of [addResultLabel] for [editLabel].
  final String? editResultLabel;

  /// Units offered on the entry sheet's unit row, such as `['m', 'cm', 'mm']`.
  ///
  /// Null or empty renders no unit row. These are user-facing strings, so they
  /// are the app's to supply and translate — the package holds no default.
  final List<String>? unitOptions;

  /// Names the unit row in the entry sheet's group header. Localize alongside
  /// [unitOptions].
  final String? unitGroupLabel;

  /// The screen-reader strings of the keyboard inside the entry sheet, handed
  /// to [CoreValueEditorSheet.show] as `keyboardSemantics`. Defaults to
  /// [CoreKeyboardSemantics.english]; pass the app's localised set.
  final CoreKeyboardSemantics keyboardSemantics;

  /// The visible words of the keyboard inside the entry sheet that are not a
  /// key's face, handed to [CoreValueEditorSheet.show] as `keyboardLabels`.
  /// Defaults to [CoreKeyboardLabels.english]; pass the app's localised set.
  final CoreKeyboardLabels keyboardLabels;

  /// The semantic label announced for this table's drag handles.
  ///
  /// Only meaningful when [onReordered] is provided. Pass a localised string
  /// from the app layer.
  final String? dragHandleLabel;

  /// Builds the semantic label for a row's edit button, from that row.
  ///
  /// A builder rather than a fixed string so the label can name the row it acts
  /// on — `'Edit ${row.values.first}'` reads far better than ten identical
  /// `'Edit'`s. Required whenever [onSaved] or [onEdit] is provided, since
  /// either is what renders the button. A label that is empty or only
  /// whitespace fails an assert, because the button would be read as nothing.
  final String Function(CoreSizeCardData row)? editRowSemanticsLabelBuilder;

  /// Builds the semantic label for a row's delete button, from that row.
  ///
  /// Required whenever [onDeleted] is provided. See
  /// [editRowSemanticsLabelBuilder] for why this is a builder. A label that
  /// is empty or only whitespace fails an assert.
  final String Function(CoreSizeCardData row)? deleteRowSemanticsLabelBuilder;

  /// Invoked when the user taps this table's add action, taking ownership of
  /// the add flow.
  ///
  /// When null the add action falls back to the built-in entry sheet, which
  /// reports through [onSaved]. [addLabel] is what renders the action at all.
  final VoidCallback? onAdd;

  /// Invoked when the user taps a row's pencil, or the row itself, taking
  /// ownership of the edit flow, as [onAdd] does for the add action: the app
  /// opens its own sheet, with its own fields and validator, for `row`, the
  /// `index`-th row of [rows]. Each tap calls it, so an app that opens a
  /// sheet should ignore a tap while that sheet is open. `index` is the
  /// row's place when the table was built, and [rows] may change while the
  /// app's sheet is open, so once it has awaited, the app should find the
  /// row by its [CoreSizeCardData.id], not by `index`.
  ///
  /// When null the pencil falls back to the built-in entry sheet, pre-filled
  /// with the row's cell text, which reports through [onSaved]. Set alongside
  /// [onSaved], this wins for the rows, and an add action with no [onAdd]
  /// still opens the built-in sheet and reports through [onSaved]; the edit
  /// sheet's [editLabel] and [editResultLabel] are then never shown, so they
  /// are not required. Renders
  /// the pencil on its own, so [editRowSemanticsLabelBuilder] is required
  /// with it.
  final void Function(CoreSizeCardData row, int index)? onEdit;

  /// Invoked when the user saves a row from the entry bottom sheet.
  ///
  /// The parent should update its data by adding a new row or replacing an
  /// existing one.
  final void Function(SizeEntryResult result)? onSaved;

  /// Invoked when the user deletes a row, passing the row's id.
  ///
  /// When null the row cannot be deleted.
  final void Function(String id)? onDeleted;

  /// Invoked when the user drags a row to a new position.
  ///
  /// The parent should update its data to reflect the new order. When null the
  /// table renders no drag handles and rows cannot be reordered.
  final void Function(int oldIndex, int newIndex)? onReordered;
}

/// Data class for a single dimension to display in the [CoreGeometryArea].
class CoreDimensionData {
  /// Creates a dimension shown as [label] and its formatted [value].
  const CoreDimensionData({
    required this.label,
    required this.value,
  });

  /// The name or title of the dimension (e.g., 'Area').
  final String label;

  /// The formatted value of the dimension (e.g., '50.27ft²').
  final String value;
}

/// A component that displays geometry-related details and inputs.
///
/// [dimensionsLabel] is the label for the dimensions header.
/// [expandLabel] is the label for the expand action button.
/// [collapseLabel] is the label for the collapse action button.
class CoreGeometryArea extends StatelessWidget {
  /// The default label text shown in the dimensions section.
  static const String defaultDimensionsLabel = 'Dimensions';

  /// The default text shown for the expand button.
  static const String defaultExpandLabel = 'Expand';

  /// The default text shown for the collapse button.
  static const String defaultCollapseLabel = 'Collapse';

  /// Key for a row's edit button, so tests and consuming apps can address it
  /// by table and row rather than by position.
  ///
  /// Row ids are unique within a table but not across tables, so the table's
  /// own id is part of the key.
  static ValueKey<String> editRowKey(String tableId, String rowId) =>
      ValueKey('core_geometry_area_edit_${tableId}_$rowId');

  /// Key for a row's delete button. See [editRowKey].
  static ValueKey<String> deleteRowKey(String tableId, String rowId) =>
      ValueKey('core_geometry_area_delete_${tableId}_$rowId');

  /// Key for the card a row is drawn on, the box that flashes for
  /// [CoreSizesTableData.changedRow]. See [editRowKey].
  static ValueKey<String> rowCardKey(String tableId, String rowId) =>
      ValueKey('core_geometry_area_row_${tableId}_$rowId');

  /// The default text shown for the attachments section title.
  static const String defaultAttachmentsTitleLabel = 'Attachments';

  /// The default text shown for the view all attachments button.
  static const String defaultViewAllAttachmentsLabel = 'View all';

  /// The default text shown for the media button.
  static const String defaultMediaButtonLabel = 'Media';

  /// The default text shown for the document button.
  static const String defaultDocumentButtonLabel = 'Document';

  /// Creates a geometry area. Its labels default to English; pass localised
  /// ones from the app.
  const CoreGeometryArea({
    super.key,
    this.dimensionsLabel = defaultDimensionsLabel,
    this.expandLabel = defaultExpandLabel,
    this.collapseLabel = defaultCollapseLabel,
    this.attachmentsTitleLabel = defaultAttachmentsTitleLabel,
    this.viewAllAttachmentsLabel = defaultViewAllAttachmentsLabel,
    this.mediaButtonLabel = defaultMediaButtonLabel,
    this.documentButtonLabel = defaultDocumentButtonLabel,
    this.dimensions = const [],
    this.tables = const [],
    this.isCollapsed = true,
    this.onViewAllAttachmentsPressed,
    this.onMediaButtonPressed,
    this.onDocumentButtonPressed,
  });

  /// The text displayed in the dimensions section.
  ///
  /// Defaults to [defaultDimensionsLabel]. Pass a localised string from
  /// the app layer:
  /// ```dart
  /// dimensionsLabel: AppLocalizations.of(context).dimensionsLabel,
  /// ```
  final String dimensionsLabel;

  /// The text displayed for the expand action button.
  ///
  /// Defaults to [defaultExpandLabel]. Pass a localised string from
  /// the app layer:
  /// ```dart
  /// expandLabel: AppLocalizations.of(context).expandLabel,
  /// ```
  final String expandLabel;

  /// The text displayed for the collapse action button.
  ///
  /// Defaults to [defaultCollapseLabel]. Pass a localised string from
  /// the app layer:
  /// ```dart
  /// collapseLabel: AppLocalizations.of(context).collapseLabel,
  /// ```
  final String collapseLabel;

  /// The text displayed for the attachments section title.
  ///
  /// Defaults to [defaultAttachmentsTitleLabel]. Pass a localised string from
  /// the app layer.
  final String attachmentsTitleLabel;

  /// The text displayed for the view all attachments button.
  ///
  /// Defaults to [defaultViewAllAttachmentsLabel]. Pass a localised string from
  /// the app layer.
  final String viewAllAttachmentsLabel;

  /// The text displayed for the media button.
  ///
  /// Defaults to [defaultMediaButtonLabel]. Pass a localised string from
  /// the app layer.
  final String mediaButtonLabel;

  /// The text displayed for the document button.
  ///
  /// Defaults to [defaultDocumentButtonLabel]. Pass a localised string from
  /// the app layer.
  final String documentButtonLabel;

  /// Optional callback invoked when the user taps on "View all" attachments.
  final VoidCallback? onViewAllAttachmentsPressed;

  /// Callback invoked when the user taps on the "Media" button.
  final VoidCallback? onMediaButtonPressed;

  /// Callback invoked when the user taps on the "Document" button.
  final VoidCallback? onDocumentButtonPressed;

  /// The tables rendered below the dimensions section, in display order.
  ///
  /// Defaults to an empty list (no tables rendered). Each entry is configured
  /// independently — see [CoreSizesTableData].
  final List<CoreSizesTableData> tables;

  /// The list of dimensions to display.
  final List<CoreDimensionData> dimensions;

  /// Whether the dimensions section is collapsed.
  final bool isCollapsed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);

    // Each table is keyed on its id, so a duplicate otherwise surfaces as a
    // framework "Duplicate keys found" error that never mentions
    // CoreSizesTableData.id.
    assert(
      tables.map((table) => table.id).toSet().length == tables.length,
      'CoreGeometryArea: table ids must be unique among siblings, but tables '
      'declares ${tables.map((table) => table.id).toList()}.',
    );

    // A Material, not a Container, paints the page colour, so the area's text
    // has a style and its ink a surface even with no Material above it.
    return Material(
      color: colors.pageBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _DimensionsSection(
            dimensionsLabel: dimensionsLabel,
            expandLabel: expandLabel,
            collapseLabel: collapseLabel,
            dimensions: dimensions,
            isCollapsed: isCollapsed,
          ),
          for (final table in tables)
            if (table.columns.isNotEmpty) ...[
              const SizedBox(height: CoreSpacing.space2),
              // Keyed on the caller's id. Without a key the tables are matched
              // by position, so removing one would hand its drop-highlight
              // state to an unrelated table.
              _SizesTable(key: ValueKey(table.id), table: table),
            ],
          const SizedBox(height: CoreSpacing.space2),
          _AttachmentsSection(
            attachmentsTitleLabel: attachmentsTitleLabel,
            viewAllAttachmentsLabel: viewAllAttachmentsLabel,
            mediaButtonLabel: mediaButtonLabel,
            documentButtonLabel: documentButtonLabel,
            onViewAllAttachmentsPressed: onViewAllAttachmentsPressed,
            onMediaButtonPressed: onMediaButtonPressed,
            onDocumentButtonPressed: onDocumentButtonPressed,
          ),
        ],
      ),
    );
  }
}

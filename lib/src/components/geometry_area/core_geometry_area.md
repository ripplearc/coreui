# CoreGeometryArea

A robust, multi-faceted component used to display geometry properties, configurable sizes, and relevant attachments. `CoreGeometryArea` is built for complex calculation screens where a user needs to quickly reference calculated dimensions, manage a list of specific size measurements, and access associated media or documents.

## Overview

`CoreGeometryArea` provides an interactive, stateful interface designed to sit above or alongside a software keyboard. It is split into logical vertical sections: Dimensions, Sizes Table, and Attachments. The component supports an expandable/collapsible state to manage screen real estate effectively.

### Key Features
- **Expandable Dimensions**: The top section displays high-level calculated metrics (e.g., Area, Diameter, Radius) passing through `CoreDimensionData`. An expand/collapse toggle controls how many dimension cards are shown.
- **Multiple Interactive Tables**: Renders one table per `CoreSizesTableData` entry in `tables`, each with its own title, columns, rows and callbacks. Every callback is optional, and a null callback hides the affordance it drives:
  - **Drag-and-Drop Reordering**: Available only when `onReordered` is provided; otherwise no drag handles render.
  - **Swipe-to-Delete**: Available only when `onDeleted` is provided, which also renders a trash button on each row.
  - **Row editing**: A pencil on each row, rendered whenever `onSaved` or `onEdit` is provided; tapping the row body does the same thing. With `onEdit` the app owns the edit flow, as with `onAdd` for Add; otherwise the pencil opens the entry sheet pre-filled.
  - **Add**: The add action renders when `addLabel` is set, and needs `onAdd` or `onSaved` to act on.

  That lets the same widget express a reorderable, extendable sizes table and a fixed, read-only rates table side by side.
- **Attachments Section**: An integrated section at the bottom to host action buttons for Media, Documents, and a View All callback for external file management.
- **Rich Localization Support**: All user-facing text strings are exposed as configurable parameters rather than being hardcoded, adhering to CoreUI localization standards.

---

## Usage Example

The component pairs seamlessly with state management solutions like `Bloc` to manage the list of sizes and reordering logic.

```dart
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

CoreGeometryArea(
  isCollapsed: false,
  dimensionsLabel: 'Dimensions',
  expandLabel: 'Expand',
  attachmentsTitleLabel: 'Attachments',
  viewAllAttachmentsLabel: 'View all',
  mediaButtonLabel: 'Media',
  documentButtonLabel: 'Document',

  dimensions: const [
    CoreDimensionData(label: 'Area', value: '50.27ft²'),
    CoreDimensionData(label: 'Diameter', value: '8ft'),
  ],

  tables: [
    // A reorderable, extendable table.
    CoreSizesTableData(
      id: 'sheet-quantities',
      title: 'Sheet quantities for 180ft²',
      addLabel: 'Add size',
      editLabel: 'Edit size',
      dragHandleLabel: 'Reorder',
      editRowSemanticsLabelBuilder: (row) => 'Edit ${row.values.first}',
      deleteRowSemanticsLabelBuilder: (row) => 'Delete ${row.values.first}',
      columns: const [
        CoreSizesColumn(title: 'Size'),
        CoreSizesColumn(title: 'No. of sheet'),
      ],
      rows: const [
        CoreSizeCardData(id: '1', values: ['47.24in x 94.49in', '5.81']),
        CoreSizeCardData(id: '2', values: ['47.24in x 106.3in', '5.16']),
      ],
      onSaved: (result) {
        // Handle add or edit from the entry sheet
      },
      onDeleted: (id) {
        // Dispatch delete event to BLoC
      },
      onReordered: (oldIndex, newIndex) {
        // Dispatch reorder event to BLoC
      },
    ),

    // A fixed table: no callbacks, so no add action, drag handles or
    // swipe-to-delete render.
    const CoreSizesTableData(
      id: 'rates-and-waste',
      title: 'Rates & waste for 1,750.7yd³',
      columns: [
        CoreSizesColumn(title: 'Per unit'),
        CoreSizesColumn(title: 'Rate'),
        CoreSizesColumn(title: 'Waste'),
        CoreSizesColumn(title: 'Cost'),
      ],
      rows: [
        CoreSizeCardData(id: 'ft3', values: ['ft³', r'$6.5', '0%', r'$307,247.85']),
      ],
    ),
  ],

  onViewAllAttachmentsPressed: () {
    // Navigate to full attachments view
  },
  onMediaButtonPressed: () {
    // Open media picker
  },
  onDocumentButtonPressed: () {
    // Open document picker
  },
)
```

---

## Behavior & Interaction Mechanics

- **Collapsing**: `isCollapsed` affects the dimensions section only. When true, the dimensions grid is truncated to its first two cards behind a fade; the tables and the attachments section always render. A visual indicator (arrow icon) animates to reflect the state.
- **Drag Reordering**: Powered by `ReorderableListView`, and only when a table supplies `onReordered`. When a card is dragged, it elevates visually (shadow & border); `onReordered` provides standard `oldIndex` and `newIndex` integers to sync backend state. A table without `onReordered` renders a plain column with no drag handles.
- **Swipe Deletion**: Utilizing `Dismissible`, cards can be swiped horizontally when a table supplies `onDeleted`. Triggering a full swipe fires `onDeleted` passing the unique string ID.
- **Showing a changed row**: After an Add or an Update the app names the row in `changedRow`, a `CoreSizesRowChange` with the row's id and a number counted up with every change. The table scrolls the row into view inside the vertical scroll view around it, until its card is 12 dp from the nearer edge, or as far as the view scrolls, and leaves a row that is already that far inside where it is. A row taller than the view shows its start. When the changed row is out of the view while a finger scrolls, this scroll replaces the drag, and the finger's later moves do nothing until it lifts. The row flashes once: its background and a 2 dp ring in `lineHighlight` hold for 0.7 seconds and fade until 1.8 seconds. The ring is drawn outside the card, in the space between two cards, so no cell moves. A change named before its row is in `rows` waits for the row; an equal change, or a table first built with one, flashes nothing. With the platform's animations turned off the table jumps instead of scrolling. A table in no scroll view only flashes the row. `CoreGeometryArea.rowCardKey(tableId, rowId)` finds the card that flashes in a widget test.
- **Adding and editing**: The add action renders when `addLabel` is set. It is a 48 dp tall tap target, so a table header with it is 48 dp tall; a header without it keeps 4 dp above and below its title. It shows a press inside its box, Tab reaches it, and Enter activates it. Tapping it calls `onAdd` if provided — the app then owns the flow — and otherwise opens the built-in `CoreValueEditorSheet`, reporting through `onSaved`. The built-in sheet has no name field: a table whose rows carry a name, such as the densities table's "+ Add material", uses `onAdd` and opens `CoreValueEditorSheet.show` with `nameLabel` itself. A row's pencil, and a tap on the row, call `onEdit` with the row and its index if provided — the app then opens its own sheet, with its own fields and validator — and otherwise open the same built-in sheet pre-filled with the row's cell text, one field per column header. When both are set, `onEdit` takes the rows, and an add action with no `onAdd` still opens the built-in sheet and reports through `onSaved`; `editLabel` and `editResultLabel` are then never shown, so they are not required. `onEdit` is called on every tap, so an app that opens a sheet should ignore a tap while that sheet is open. The index is the row's place when the table was built, and the rows may change while the app's sheet is open, so once it has awaited, the app should find the row by its `id`, not by the index.
- **Row actions**: The pencil and trash are 48 dp tap targets around 20 px icons, so they clear `androidTapTargetGuideline`. Each claims horizontal drags that begin on it, so a swipe starting on a button cannot reach the row's `Dismissible`. A table that renders both reserves 96 dp of row width, which the header mirrors — wide tables therefore scroll horizontally sooner than before. Both show a circular press and take Tab focus. A press on the row body shows on the card; the row adds no Tab stop of its own, because the pencil is its keyboard path.
- **Large text**: Dimension cards are 64 dp tall at the default text size and grow with their label and value. A value too long for its card stays on one line and shrinks to fit. A table row's value wraps between its words and the row grows with it, so a value is never cut; when one word is wider than its column, the whole value shrinks until that word fits on a line. The Media and Document buttons sit side by side at equal width while both labels fit, and stack, each full width, when either would be cut.
- **Label/callback pairing**: Each user-facing string is asserted alongside the callback that makes it reachable — `dragHandleLabel` with `onReordered`, `addResultLabel` with `onSaved`, `editLabel` and `editResultLabel` with `onSaved` when `onEdit` is not set, `editRowSemanticsLabelBuilder` with `onSaved` or `onEdit`, `unitGroupLabel` with `unitOptions`, `deleteRowSemanticsLabelBuilder` with `onDeleted`, and `addLabel` with `onAdd` or `onSaved`. This fails loudly in debug rather than shipping an unlabelled drag handle, a titleless entry sheet, or an add label with nothing behind it.

---

## API Reference

### Layout & Text Properties
| Property | Type | Default         | Description |
| :--- | :--- |:----------------| :--- |
| `isCollapsed` | `bool` | `true`          | When true, truncates the dimensions grid to two cards. Does not hide the tables or attachments. |
| `dimensionsLabel` | `String` | `'Dimensions'`  | Title for the top dimensions summary section. |
| `expandLabel` | `String` | `'Expand'`      | Semantic label applied to the expand/collapse toggle icon. |
| `collapseLabel` | `String` | `'Collapse'`    | Semantic label applied to the toggle in its expanded state. |
| `attachmentsTitleLabel` | `String` | `'Attachments'` | Header text for the attachments block. |
| `viewAllAttachmentsLabel` | `String` | `'View all'`    | Action text to view all attachments. |
| `mediaButtonLabel` | `String` | `'Media'`       | Text inside the Media attachment button. |
| `documentButtonLabel` | `String` | `'Document'`    | Text inside the Document attachment button. |

### Data Properties
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `dimensions` | `List<CoreDimensionData>` | `[]` | Top-level summary pairs (e.g. Area, Radius). |
| `tables` | `List<CoreSizesTableData>` | `[]` | The tables rendered below the dimensions section, in display order. A table with no columns is skipped. |

### Callbacks
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `onViewAllAttachmentsPressed` | `VoidCallback?` | `null` | If provided, displays the "View all" action. |
| `onMediaButtonPressed` | `VoidCallback?` | `null` | If provided, renders the Media button. Omit to hide it. |
| `onDocumentButtonPressed` | `VoidCallback?` | `null` | If provided, renders the Document button. Omit to hide it. |

### `CoreSizesTableData`
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `id` | `String` | required | Stable, locale-independent identity, unique among sibling tables. Keys the table's widget so its state survives the list changing; kept separate from the display strings, which are neither unique nor stable. |
| `title` | `String` | required | The table's header title. Normally interpolates the result it describes, e.g. `'Sheet quantities for 180ft²'`, so it has no default — pass a localised string. |
| `columns` | `List<CoreSizesColumn>` | required | The columns, in display order. Each row must supply one value per column. |
| `rows` | `List<CoreSizeCardData>` | required | Ordered rows, each supplying exactly one value per column. Identifiers must be unique within the table to support reliable reordering. |
| `changedRow` | `CoreSizesRowChange?` | `null` | The row the app last added or rewrote: when it changes, that row is scrolled into view and flashes once. See "Showing a changed row". |
| `addLabel` | `String?` | `null` | Text for the add action, which renders only when this is set. Requires `onAdd` or `onSaved` to act on. |
| `editLabel` | `String?` | `null` | Title shown by the entry sheet when editing an existing row. Required with `onSaved` when `onEdit` is not set. |
| `unitOptions` | `List<String>?` | `null` | Units offered on the entry sheet's unit row. Null or empty renders no unit row — the package ships no default, since these are user-facing strings. |
| `unitGroupLabel` | `String?` | `null` | Names the unit row in the entry sheet's group header. Required with `unitOptions`. |
| `addResultLabel` | `String?` | `null` | Label of the entry sheet's commit key when adding — "Add" in the design. Distinct from `addLabel`, which titles the sheet. Required with `onSaved`. |
| `editResultLabel` | `String?` | `null` | Label of the entry sheet's commit key when editing — "Update" in the design. Required with `onSaved` when `onEdit` is not set. |
| `keyboardSemantics` | `CoreKeyboardSemantics` | `CoreKeyboardSemantics.english` | The screen-reader strings of the keyboard inside the entry sheet. Pass the app's localised set. |
| `keyboardLabels` | `CoreKeyboardLabels` | `CoreKeyboardLabels.english` | The visible words of the keyboard inside the entry sheet that are not a key's face ("View all", the "… group" headers, the sheet's title, "Measurement System", "Imperial" / "Metric"). Pass the app's localised set. |
| `dragHandleLabel` | `String?` | `null` | Semantic label announced for this table's drag handles. Required with `onReordered`. |
| `editRowSemanticsLabelBuilder` | `String Function(CoreSizeCardData)?` | `null` | Builds each edit button's semantic label from its row, so the label can name what it edits. Required with `onSaved` or `onEdit`. A label that is empty or only whitespace fails an assert. |
| `deleteRowSemanticsLabelBuilder` | `String Function(CoreSizeCardData)?` | `null` | Builds each delete button's semantic label from its row. Required with `onDeleted`. A label that is empty or only whitespace fails an assert. |
| `onAdd` | `VoidCallback?` | `null` | If provided, the app owns the add flow and the built-in entry sheet is not opened. |
| `onEdit` | `void Function(CoreSizeCardData, int)?` | `null` | If provided, the app owns the edit flow: the pencil and a tap on the row call it with the row and its index, and the built-in entry sheet is not opened. Renders the pencil on its own. |
| `onSaved` | `void Function(SizeEntryResult)?` | `null` | Fired when a row is saved from the built-in entry sheet. |
| `onDeleted` | `void Function(String)?` | `null` | Fired when a row is deleted, passing its `id`. When null the row cannot be swiped away. |
| `onReordered` | `void Function(int, int)?` | `null` | Fired on completion of a drag-to-reorder gesture. When null no drag handles render. |

### `CoreSizesColumn`
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `title` | `String` | required | The header text displayed above this column. |

---

## Accessibility

`CoreGeometryArea` is built with a11y as a primary consideration:
- **Semantic Grouping**: The widget hierarchy explicitly merges and announces logical groups of data (e.g. Dimensions lists) so screen readers present them cohesively.
- **Interactive Semantics**: The toggle, view all text, and add buttons specify `button: true` semantics and carry their own tap action, so a screen reader announces them and can activate them.
- **Header actions**: The expand/collapse toggle, "View all" and "Add size" are 48 dp tall tap targets, so the dimensions header is 48 dp tall and the attachments title row is 48 dp tall when "View all" shows. Each shows a press inside its box, takes keyboard focus with Tab, and Enter activates it.
- **No `Material` above**: The area paints its page colour on its own `Material`, so its text keeps its style and its presses show wherever it is placed.
- **Action Exclusions**: Purely visual decorative elements like the expand chevron explicitly declare `excludeFromSemantics: true` to minimize auditory clutter.

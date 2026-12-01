# CoreValueEditorSheet

A bottom sheet that edits one or more numeric values with a `CoreKeyboard`
mounted beneath the fields. It backs two flows that used to look like two
different problems:

- the **size row** editor `CoreGeometryArea` opens from a table's add action or
  a row's pencil, and
- the **value editor** the calculator page opens when a dependent-key pill —
  sheet size, rate, waste, density — is tapped.

Both modes drive the same fields, the same keyboard wiring and the same commit
path. Only the number of fields and the header differ.

## Modes

### Multi-column (default constructor)

One `CoreTextField` per entry in `titles`, laid out two to a line. Commits a
`SizeEntryResult` through the future returned by `show`.

```dart
final result = await CoreValueEditorSheet.show(
  context: context,
  titles: const ['Length', 'Width'],
  addSizeTitle: l10n.addSize,
  editSizeTitle: l10n.editSize,
  resultLabel: l10n.update,
  unitOptions: const ['m', 'cm', 'mm'],
  unitGroupLabel: l10n.unit,
  initialData: row,
  initialIndex: index,
);
```

### Single value (`CoreValueEditorSheet.singleValue`)

One labelled field under a plain `title`. Commits a `CoreValueEditorResult`,
and also reports through `onSaved`.

```dart
final result = await CoreValueEditorSheet.showSingleValue(
  context: context,
  title: l10n.rateTitle,          // 'Rate ($ per ft²)'
  label: l10n.rateFieldLabel,     // renders as 'Rate*'
  resultLabel: l10n.update,
  initialValue: '12.3',
  validator: (value) =>
      (double.tryParse(value) ?? 0) > 0 ? null : l10n.rateMustBePositive,
);
```

## Behaviour

- **The commit key never names itself.** `resultLabel` is required and reaches
  `CoreKeyboard.customResultLabel` unchanged, so "Add" and "Update" are the
  caller's words and localize with the rest of the app. A custom label renders
  verbatim — sentence case survives, unlike the upper-cased default.
- **The unit row is optional.** `unitOptions` becomes the keyboard's function
  strip, one key per entry, and requires a localized `unitGroupLabel` beside it.
  Pass none and no strip renders, which is what the
  rate design asks for. What a unit key does depends on the mode: in
  single-value mode it records the selection, reported as
  `CoreValueEditorResult.unit` and never also written into the value; in
  multi-column mode — where `SizeEntryResult` carries no unit — it types its
  label into the active field, spelling the unit inline as `47.24in` does.
  The keyboard's own unit column (Yards/Feet/Inch) follows the same rule, since
  it cannot be hidden: in single-value mode it records the selection rather
  than typing it, and its `/` key — which exists to compose compound units
  inside the text — is ignored there. Note the two controls speak different
  vocabularies: the row reports one of your `unitOptions`, the column reports
  its own label (`Inch`, `CM`).
- **Validation blocks the commit.** `validator` runs against every field on
  submit. A non-null return is shown beneath the offending field and the sheet
  stays open. Editing that field clears its message.
- **The app can answer the commit before the sheet closes.** `onSubmit`
  (multi-column, with the `SizeEntryResult`) or `onSubmitValue` (single value,
  with the `CoreValueEditorResult`) is awaited on Add or Update once the
  validator passed. While it runs the commit key is disabled and the fields
  hold: a second tap, a digit, a control key or a unit key does nothing, so
  the result is what the fields show. `null` closes the sheet with that
  result, as a plain commit does. A `CoreValueEditorError` keeps the sheet
  open with every field and the unit as typed, and the commit key answers
  again at once. Its `title` and `message` show above the fields, inside
  their scroll area, as a `CoreInlineErrorRow`: one live region a screen
  reader announces. The next digit, control or unit key clears it. A
  callback or future that throws keeps the sheet open the same way with no
  message, and the error goes to `FlutterError.reportError`. The user can
  dismiss the sheet while the app is still answering; the answer then goes
  nowhere and the `show` future resolves with `null`, though an error the
  future throws later is still reported. In single-value mode `onSaved` is
  called only once the answer is `null`. Without a callback the sheet closes
  on the commit as before.

  ```dart
  final result = await CoreValueEditorSheet.show(
    context: context,
    titles: [l10n.length, l10n.width],
    addSizeTitle: l10n.addSize,
    editSizeTitle: l10n.editSize,
    resultLabel: l10n.add,
    unitOptions: const ['m', 'cm', 'mm'],
    unitGroupLabel: l10n.unit,
    onSubmit: (result) async {
      final added = await store.addSize(result.values);
      return added
          ? null
          : CoreValueEditorError(
              title: l10n.sizeNotAdded,
              message: l10n.sizeNotAddedTryAgain,
            );
    },
  );
  ```
- **Focus drives input.** Digits, operators and control actions all land in
  whichever field currently has focus; the first field takes focus on open.
- **Rebuilds are safe.** Changing the length of `titles` on an already-mounted
  sheet resizes the fields, disposing the ones that fall away.

## API Reference

### `CoreValueEditorSheet`

| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `titles` | `List<String>` | — | One field label per column. Each renders with a trailing `*`. In single-value mode this holds the one label. |
| `title` | `String?` | `null` | Header for single-value mode, where there is no add/edit pair. Required by `.singleValue`, and absent from the default constructor. The mode is set by which constructor you call, **not** inferred from this being non-null. |
| `addSizeTitle` | `String` | — | Header shown by the multi-column mode when adding. |
| `editSizeTitle` | `String` | — | Header shown by the multi-column mode when editing. |
| `initialData` | `CoreSizeCardData?` | `null` | Pre-fills the multi-column fields. Null means "adding". |
| `initialIndex` | `int?` | `null` | Index of the row being edited, echoed back in `SizeEntryResult`. |
| `initialValue` | `String?` | `null` | Pre-fills the single field. |
| `resultLabel` | `String` | — | **Required.** The commit key's label, e.g. "Add" or "Update". |
| `unitOptions` | `List<String>?` | `null` | Unit row labels. Null or empty renders no unit row. |
| `unit` | `String?` | `null` | Single-value mode only — a debug assert rejects it on the default constructor, where nothing reads it. Seeds the unit a commit reports when the user never taps a unit key. Taken as given, **not** filtered through `unitOptions`: the keyboard's unit column commits labels that are never in that list, and a rate sheet has no unit row at all. Not rendered as a highlighted key — neither control has a selected state. |
| `unitGroupLabel` | `String?` | `null` | Names the unit row in the keyboard's group header. **Required whenever `unitOptions` is set** (debug assert) — this package ships no user-facing English. |
| `keyboardSemantics` | `CoreKeyboardSemantics` | `CoreKeyboardSemantics.english` | The screen-reader strings of the keyboard the sheet embeds. Pass the app's localised set. |
| `keyboardLabels` | `CoreKeyboardLabels` | `CoreKeyboardLabels.english` | The visible words of that keyboard that are not a key's face ("View all", the "… group" headers, the sheet's title, "Measurement System", "Imperial" / "Metric"). Pass the app's localised set. |
| `validator` | `String? Function(String)?` | `null` | Returns a message to reject a value and keep the sheet open. |
| `onSaved` | `void Function(String, String?)?` | `null` | Single-value mode only: the committed value and selected unit. With `onSubmitValue`, called only once the answer is `null`. |
| `onSubmit` | `CoreSizeEntrySubmit?` | `null` | Multi-column mode only: `Future<CoreValueEditorError?> Function(SizeEntryResult)`, awaited on the commit with the key disabled and the fields held. `null` closes the sheet; an error keeps it open and shows above the fields; a throw keeps it open with no message. |
| `onSubmitValue` | `CoreValueEditorSubmit?` | `null` | Single-value mode only: the same for `CoreValueEditorResult`. `showSingleValue` takes it as `onSubmit`. |
| `submitErrorKey` | `Key` (static) | `value_editor_submit_error` | The key of the error block a refused commit shows, for Patrol and widget tests. |

### `CoreValueEditorError`

| Property | Type | Description |
| :--- | :--- | :--- |
| `title` | `String?` | The short lead above the message — "Size not added" — or null for a message on its own. An empty or whitespace-only string counts as null. |
| `message` | `String` | The line that says what to do — "This size was not added. Try again." Must not be empty or only whitespace (asserted, so the constructor is not `const`). |

### `CoreValueEditorResult`

| Property | Type | Description |
| :--- | :--- | :--- |
| `value` | `String` | The text the user committed. |
| `unit` | `String?` | The unit the user selected, or null if they selected none. Usually one of `unitOptions`, but it can be a keyboard-column label (`Inch`, `CM`) — including on a sheet with no unit row. Match on it rather than indexing into `unitOptions`. |

### `SizeEntryResult`

| Property | Type | Description |
| :--- | :--- | :--- |
| `values` | `List<String>` | One entry per column, in `titles` order. |
| `intent` | `SizeOperationIntent` | `add` when `initialData` was null, otherwise `edit`. |
| `index` | `int?` | The `initialIndex` handed in, for the caller to write back against. |

## Migration

`SizeEntryBottomSheet` is now a deprecated alias for `CoreValueEditorSheet` and
is removed in the next release. Rename the type, and add the newly required
`resultLabel` — previously the commit key silently ignored the label it was
given and always rendered `=`.

`CoreGeometryArea` callers supply the key's labels through
`CoreSizesTableData.addResultLabel` and `editResultLabel`, which are required
alongside `onSaved`. They are deliberately separate from `addLabel` and
`editLabel`: those title the sheet ("Edit size") while the key reads "Update".

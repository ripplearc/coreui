# CoreValueEditorSheet

A bottom sheet that edits one or more numeric values with a `CoreKeyboard`
mounted beneath the fields, and optionally a name typed with the system
keyboard above them. It backs two flows that used to look like two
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
  stays open. Editing that field clears its message. Focus moves to the first
  field with a message, the name field first. A `validator` or `nameValidator`
  that throws keeps the sheet open with no new message, asks `onSubmit`
  nothing, and its error goes to `FlutterError.reportError`.
- **A row can be refused for what its fields say together.** `rowValidator`
  (multi-column) gets the values of all number fields, in order, as the commit
  reports them (`4Feet6Inch`). It is asked when the user leaves a number
  field for another field of the sheet, and on the commit, both only while no
  field shows a `validator` or `nameValidator` message. Its message shows
  beneath the field the user left, or on a commit beneath the one last typed
  in, and the commit then keeps the sheet open, asks `onSubmit` nothing and
  moves focus there. It takes the place of an `onSubmit` error, so the two
  never show together. The next change of the text in any number field clears
  it: a key of the sheet, a paste or a physical keyboard. Moving the cursor or
  selecting text does not. On leaving a field the row may be half typed, so
  return `null` for values you cannot read. An empty message counts as none.
- **The app can answer the commit before the sheet closes.** `onSubmit`
  (multi-column, with the `SizeEntryResult`) or `onSubmitValue` (single value,
  with the `CoreValueEditorResult`) is awaited on Add or Update once the
  validator passed. While it runs the commit key is disabled and the fields
  hold: a second tap, a digit, a control key or a unit key does nothing, so
  the result is what the fields show. `null` closes the sheet with that
  result, as a plain commit does, also when a dialog or a page covers the
  sheet by then: that one stays open. A `CoreValueEditorError` keeps the sheet
  open with every field and the unit as typed, and the commit key answers
  again at once. Its `title` and `message` show above the fields, inside
  their scroll area, as a `CoreInlineErrorRow`: one live region a screen
  reader announces. The next change of a field's text or unit clears it, also
  by a paste or a physical keyboard. With `showInline: false` the sheet stays
  open the same way and draws and announces nothing. The app then shows the
  words itself, such as in a `Toast.error` above the sheet, and announces them
  itself too, for example with `SemanticsService.sendAnnouncement`: a
  `Toast.error` is not a live region. A callback or future that throws keeps
  the sheet open the same way with no message, and the error goes to
  `FlutterError.reportError`. The user can dismiss the sheet while the app is
  still answering; the answer then goes nowhere and the `show` future resolves
  with `null`, though an error the future throws later is still reported. In
  single-value mode `onSaved` is called only once the answer is `null`.
  Without a callback the sheet closes on the commit as before.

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

- **A name can be typed with the system keyboard.** `nameLabel` adds a leading
  text field above the number fields — the densities table's "+ Add material",
  which takes "topsoil" and 2,000 lbs/yd³. It renders with a trailing `*` like
  the others and starts with `initialName`. While it has focus the calculator
  keyboard gives way to the system one; the system keyboard's "next" action, or
  a tap on a number field, brings the calculator keyboard back. `nameValidator`
  refuses the name on the commit the way `validator` refuses a number: the
  message shows beneath the name field, the sheet stays open, and the first
  keystroke clears it. The commit reports the name as typed through
  `SizeEntryResult.name` or `CoreValueEditorResult.name` — `null` on a sheet
  without a name field; `onSaved` does not carry it. While the name field has
  focus the calculator keyboard and its commit key are out of sight, so Add or
  Update is pressed after "next" or a tap on a number field. While `onSubmit`
  or `onSubmitValue` answers, the name field keeps its normal look but takes no
  tap and no focus, like the number fields that hold: a tap on it does nothing
  and the calculator keyboard stays. `nameLabel` must not be empty; a label of
  only spaces is not caught, as the constructor is `const`.

  ```dart
  final result = await CoreValueEditorSheet.show(
    context: context,
    titles: [l10n.density],
    addSizeTitle: l10n.addMaterial,
    editSizeTitle: l10n.editMaterial,
    resultLabel: l10n.add,
    nameLabel: l10n.name,
    nameValidator: (name) => name.trim().isEmpty ? l10n.typeAName : null,
    validator: (value) =>
        (double.tryParse(value) ?? 0) > 0 ? null : l10n.densityMustBePositive,
  );
  // result.name == 'topsoil', result.values == ['2000']
  ```
- **Focus drives input.** Digits, operators and control actions all land in
  whichever number field currently has focus; the first number field takes
  focus on open. The name field, when there is one, is typed with the system
  keyboard instead.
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
| `validator` | `String? Function(String)?` | `null` | Returns a message to reject a value and keep the sheet open. A throw keeps the sheet open with no new message and is reported through `FlutterError.reportError`. |
| `rowValidator` | `String? Function(List<String>)?` | `null` | Multi-column mode only: returns a message to refuse the values of all number fields together, such as a size already in the list. Asked on leaving a number field and on the commit. A throw is handled as for `validator`. |
| `onSaved` | `void Function(String, String?)?` | `null` | Single-value mode only: the committed value and selected unit. With `onSubmitValue`, called only once the answer is `null`. |
| `onSubmit` | `CoreSizeEntrySubmit?` | `null` | Multi-column mode only: `Future<CoreValueEditorError?> Function(SizeEntryResult)`, awaited on the commit with the key disabled and the fields held. `null` closes the sheet; an error keeps it open and shows above the fields; a throw keeps it open with no message. |
| `onSubmitValue` | `CoreValueEditorSubmit?` | `null` | Single-value mode only: the same for `CoreValueEditorResult`. `showSingleValue` takes it as `onSubmit`. |
| `nameLabel` | `String?` | `null` | Adds a leading text field for a name, typed with the system keyboard, rendered with a trailing `*`. Null builds no name field. |
| `initialName` | `String?` | `null` | Pre-fills the name field. Needs `nameLabel` (debug assert). |
| `nameValidator` | `String? Function(String)?` | `null` | Returns a message to reject the name and keep the sheet open; shown beneath the name field, cleared by the first keystroke. A throw is handled as for `validator`. Needs `nameLabel` (debug assert). |
| `nameFieldKey` | `Key` (static) | `value_editor_name_field` | The key of the name field, for Patrol and widget tests. |
| `submitErrorKey` | `Key` (static) | `value_editor_submit_error` | The key of the error block a refused commit shows, for Patrol and widget tests. |

### `CoreValueEditorError`

| Property | Type | Description |
| :--- | :--- | :--- |
| `title` | `String?` | The short lead above the message — "Size not added" — or null for a message on its own. An empty or whitespace-only string counts as null. |
| `message` | `String` | The line that says what to do — "This size was not added. Try again." Must not be empty or only whitespace (asserted, so the constructor is not `const`). |
| `showInline` | `bool` | Whether the sheet draws the error above its fields. `true` by default. When `false` the sheet stays open with every value as typed, and draws and announces nothing: the app shows and announces the error itself. |

### `CoreValueEditorResult`

| Property | Type | Description |
| :--- | :--- | :--- |
| `value` | `String` | The text the user committed. |
| `name` | `String?` | What the user typed into the name field, as typed; null on a sheet without `nameLabel`. |
| `unit` | `String?` | The unit the user selected, or null if they selected none. Usually one of `unitOptions`, but it can be a keyboard-column label (`Inch`, `CM`) — including on a sheet with no unit row. Match on it rather than indexing into `unitOptions`. |

### `SizeEntryResult`

| Property | Type | Description |
| :--- | :--- | :--- |
| `values` | `List<String>` | One entry per column, in `titles` order. |
| `intent` | `SizeOperationIntent` | `add` when `initialData` was null, otherwise `edit`. |
| `index` | `int?` | The `initialIndex` handed in, for the caller to write back against. |
| `name` | `String?` | What the user typed into the name field, as typed; null on a sheet without `nameLabel`. |

## Migration

`SizeEntryBottomSheet` is now a deprecated alias for `CoreValueEditorSheet` and
is removed in the next release. Rename the type, and add the newly required
`resultLabel` — previously the commit key silently ignored the label it was
given and always rendered `=`.

`CoreGeometryArea` callers supply the key's labels through
`CoreSizesTableData.addResultLabel` and `editResultLabel`, which are required
alongside `onSaved`. They are deliberately separate from `addLabel` and
`editLabel`: those title the sheet ("Edit size") while the key reads "Update".

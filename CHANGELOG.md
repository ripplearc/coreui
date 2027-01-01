# Changelog

## [0.128.0] - The app can show the error of a value editor sheet itself

### ✨ Features

- **CoreValueEditorError.showInline**: `true` by default. With `false`, an error that the app returns from `onSubmit` or `onSubmitValue` keeps the sheet open with every value as typed and the commit key ready, and the sheet draws and announces nothing. The app shows the message itself, such as in a `Toast.error` above the sheet, and announces it itself too, because a `Toast.error` is not a live region (CA-1538)

### 🔧 Fixes

Both are for a `CoreValueEditorSheet` with `onSubmit` or `onSubmitValue`, also without `showInline`:

- **An answer that comes while a dismissed sheet still slides away** is not taken: nothing closes and `onSaved` is not called. Before, it closed the page under the sheet (CA-1538)
- **An answer that comes while a dialog or a page covers the sheet** closes the sheet and keeps the dialog or the page. Before, it closed the dialog or the page and left the sheet open (CA-1538)

### 🧪 Tests

- New widget tests and an accessibility test for the parts above. No golden added or changed
- See #345

## [0.127.0] - A value editor sheet can refuse a row for what its fields say together

### ✨ Features

- **CoreValueEditorSheet.rowValidator**: gets the values of all number fields and returns a message to refuse them together, such as a size that is already in the list. It is asked when the user leaves a number field for another field of the sheet, and on Add or Update, and only while no field shows a message from `validator` or `nameValidator`. The message shows under the field the user left, or under the field last typed in. On Add or Update it keeps the sheet open, does not ask `onSubmit`, and moves the focus to that field. Any change of the text in a number field clears it. `CoreValueEditorSheet.show` takes it too. For sheets with number columns only, not for the single-value sheet (CA-1630)

### ⚠️ Changes to check when you update

These two change every `CoreValueEditorSheet`, also without `rowValidator`:

- **A paste or a physical keyboard now clears an error message**: a `validator` message goes away when the text of its field changes, and the app's message from `onSubmit` or `onSubmitValue` when the text of any number field changes. Before, only the keys of the sheet cleared them (CA-1630)
- **⌫ or C that changes nothing now keeps the message**, such as ⌫ in an empty field. Before, it cleared the message (CA-1630)

### 🧪 Tests

- New widget tests for `rowValidator` and for when a message goes away. No golden added or changed
- See #351

## [0.126.0] - The app can open the history of the calculator's display, with a History button and screen reader actions

### ✨ Features

- **CoreDisplayArea.stage**: the app can set the stage of the display, so that a control outside it can open the history. With `stage` set, a swipe only asks for a stage through `onStageChanged`, and the display moves when the app passes that stage back. Without it the display keeps its own stage, as before (CA-1594)
- **CoreDisplayArea.topRowTrailing**: a fixed place for one 48 dp control at the end of the top row, such as the History button. It stays in the same place in every stage and keeps its focus. The tape and the hint leave 44 dp free for it (CA-1629)
- **CoreDisplayArea.historyTitle**, **historyTitleFocusNode** and **historyEmptyState**: a heading over the full list, a way to move the focus to it, and what to show while there is no session. With `historyEmptyState` the full list stays open when its last session goes (CA-1629)
- **CoreDisplayArea.stageActions**: three screen reader actions in place of the swipes: show the whole tape, show the earlier session and open the history. `CoreDisplayStageActions` takes the names of the actions, the message read after each one, and `displayLabel`, a name for the display, which must not be empty. Without it nothing changes (CA-1629)
- **CoreStandardIconButton**: a 24 dp icon in a 48 dp square, with no fill and no edge, and a look for pressed, disabled and focused. `semanticLabel` is required and must not be empty: a screen reader reads it, and a long press shows it as a tooltip (CA-1629)

### ⚠️ Changes to check when you update

- **CoreDisplayArea.onStageChanged**: when the last session goes while the history is open, the display closes it and reports this after the frame. Before, it reported during the build, and an app that rebuilt there got an exception (CA-1594)
- **CoreDisplayArea.emptyTapeTrailing**: at large text on a narrow phone, the widget moves under the hint when the longest word of the hint does not fit beside it. Without `topRowTrailing` this starts at text size 2.28 on a 320 dp screen and 2.75 on 360 dp, measured with the units pill and "Here will show what you type". Before, the words of the hint broke and the value could be pushed out of the display (CA-1629)

### 🧪 Tests

- New widget tests, accessibility tests and goldens for the parts above. No existing golden changed
- See #348, #349 and #350

## [0.125.0] - A sizes table shows the row that was just changed, and no value is cut

### ✨ Features

- **CoreSizesTableData.changedRow**: after an Add or an Update, pass a `CoreSizesRowChange` with the `rowId` and a `changeNumber` that you count up with every change. The table scrolls that row into view and flashes it once, for 1.8 s. No cell moves. A change named before its row arrives waits for the row, and a table first built with a change does not flash. When the platform's animations are off, the table jumps to the row in place of scrolling, and the flash stays. Set `changedRow` after the scroll area has its final height, because the table measures it once. `CoreGeometryArea.rowCardKey` finds the row's card in tests. Without `changedRow` nothing changes (CA-1630)

### ⚠️ Changes to check when you update

- **CoreGeometryArea**: a value in a table row that is too wide for its column wraps between its words, so the row can be higher than before. Before, the value ended in "…" on one line. A value that fits on one line looks the same (CA-1524)

### 🔧 Fixes

- **CoreGeometryArea**: a value in a table row is never cut, also at large text or with Bold Text on. When one word is wider than its column, the whole value gets smaller until that word fits, so "1219mm" does not break into "1219m" and "m" (CA-1524)

### 🧪 Tests

- New widget tests and goldens for the changed row and for the row values at large text. No existing golden changed
- See #354 and #357

## [0.124.0] - The answer in its other units, and the price and waste of a cost as text

### ✨ Features

- **CoreUnitSwitch**: one answer in two or more units, side by side on a grey track. The unit shown has a white shape, a ✓ and a teal value. A tap on another unit reports its index in `units` through `onChanged`, and the check moves when the app passes the new `selectedIndex`. Every unit is a `CoreUnitOption` with a `label` and a `semanticsLabel`, and at least 48 x 48 dp to tap. Units that do not fit swipe sideways. Fewer than two units with a label draw nothing. A screen reader reads the units as one radio group, named by the required `semanticsLabel` (CA-1604)
- **CoreDisplayArea.labelTrailing**: a place for the unit switch at the end of the result title's row. The title keeps its width first and leaves the widget at least 48 dp. With a widget there the title row is at least 48 dp high (26 without), so the closed display can be up to 22 dp higher than its 228 dp: leave room for that. For an answer with no other units, such as a cost, pass an empty box (`const SizedBox.shrink()`) and not `null`, so that the value does not move. Without `labelTrailing` nothing changes (CA-1604)
- **CoreDependentKeyData.look**: `CoreDependentKeyLook.textLabel` draws a key under the value as text with its icon, with no box and no border, for the price and the waste of a cost. With an empty `value` the label gets no colon, as in "Add waste". One row can hold both looks. The default is `CoreDependentKeyLook.pill`, the look of today (CA-1633)
- **CoreIcons.check12** and **CoreIconSize.size12**: a ✓ drawn for 12 dp, and its size (CA-1604)

### 🧪 Tests

- New widget tests, accessibility tests and goldens for the parts above. No existing golden changed
- See #352, #353 and #356

## [0.123.0] - Six new parts for the estimate screens, and fixes for presses, tap areas and large text

### ✨ Features

- **CoreTextLink**: the inline error row's "Try again" link made public, a text link with a 48 dp tap area, a focus ring and a disabled look (`onPressed: null`). An empty or blank `label` or `semanticsLabel` fails an assert. `CoreInlineErrorRow` uses it (CA-1510)
- **CoreAlertNote**: a note box with no button. `CoreAlertNoteVariant.warning` is the orange note; `CoreAlertNoteVariant.info` is the light blue one with the info icon (CA-1510, CA-1626)
- **CoreListRow.valueSubtitle**: a second line under the value, such as `$0.13/ft²`. A blank `value` or `subtitle` now counts as none (CA-1510)
- **CoreOptionRow**: the library's Option row, a radio with a label and an optional description at the end, 54 dp high. A screen reader reads it as one radio button of a group (CA-1508)
- **CoreProgressBar**: a thin bar, 4 dp high, that shows a search is running while the old results stay on screen. `semanticLabel` is required. It stands still when the platform asks for less motion (CA-1482)
- **CoreDocumentRow**: the rows of the Preview price list, with one constructor per type: `summary`, `category`, `line`, `subtotal` and `markup`. An amount is always one line and is never cut (CA-1628)
- **CoreEstimateTotalBar**: the total at the bottom of an estimate, with an optional `note` line and slots for `actions` and `trailing`. `CoreEstimateTotalBar.documentPreview` is the total at the end of a document (CA-1615)
- **CoreSelectButton**: `fullWidth` gives every tab the same width across the space given. `groupSemanticsLabel` makes the tabs one radio group for a screen reader, and `positionSemanticsLabelBuilder` translates "1 of 3". Without them nothing changes (CA-1617)
- **CoreAppBar.wrapTitle**: `titleText` wraps onto as many lines as it needs and the bar grows to fit it. The actions move under the title when its longest word does not fit beside them. Off by default (CA-1618)
- **CoreStatusBadgeVariant.info**: a blue badge for a sent status, with the size and shape of the neutral one (CA-1616)
- **CoreQuickSheet.show**: `enableHandleSwipe` lets a swipe down on the handle ask a `PopScope` before the sheet closes; it needs `enableDrag: false`. `topGap` stops a tall sheet this far below the top of the screen, in place of the 90% cap. Both are off by default (CA-1317)

### ⚠️ Changes to check when you update

- **CoreButton**: a button with a `child` and no `label` or `semanticsLabel`, or with a blank one, fails an assert in debug builds. Pass a `semanticsLabel`. A blank `semanticsLabel` also fails an assert on a button with no `child` (CA-1432)
- **CoreUnderlineTextField** with `labelTrailing`: the tag sits 8 dp after the label (4 before). At the regular and compact sizes the underline sits 8 dp under the value (4 before), so the field is 4 dp taller. The `large` size keeps its height, and so does a field without `labelTrailing` (CA-1432)
- **CoreGeometryArea**: the dimensions header is 48 dp high (32 before), and so are a table header with "Add size" and the attachments title row with "View all". A row builder that returns a blank screen reader label for the pencil or the trash fails an assert (CA-1434)
- **CoreInlineErrorRow**: an empty or blank `actionLabel` fails an assert (CA-1510)
- **CoreEstimateSummaryCard** with an `extraCharge`: the charge row has no 24 dp minimum height, so the card is 144 dp high (150 before). A long charge label wraps instead of ending in "…" (CA-1379)

### 🔧 Fixes

- **CoreEstimateSummaryCard**: when the totals do not fit on one line, the name and the old total wrap and the new total goes on the line below. Before, the name was cut to one letter at text size 2.0 on a 320 dp phone (CA-1575)
- **Press looks**: a press now shows on a bottom nav tab, a selected row of the preference option sheet, `CoreInputChip`, a selected day of the date picker, and the geometry area's header buttons, pencil, trash and size rows. `CoreBottomNavBar.tabInkLayerKey`, `CoreInputChip.fillKey` and `CoreDatePicker.dayInkLayerKey` find these layers in tests (CA-1432, CA-1434)
- **Tap areas**: a bottom nav tab and a date picker day take a tap anywhere in their slot. "Expand", "View all" and "Add size" in the geometry area are 48 dp high (CA-1432, CA-1434)
- **Keyboard and screen reader**: Tab reaches the × of `CoreInputChip` and the geometry area's header buttons, pencil and trash. A screen reader can pick a date picker day, change the month, and use "Expand" and "View all". The keypad's drag handle has a 48 dp screen reader area (CA-1432, CA-1434)
- **Large text**: the bottom nav label shrinks to fit, down to 10 dp. The date picker's grid text stops growing at 1.3x, its month name wraps, and its dialog scrolls. The geometry area's Media and Document buttons stack when they do not fit, its dimension cards grow, and the keyboard's key labels fit their keys (CA-1432, CA-1434)
- **CoreInputChip**: the chip is 48 dp high in a parent with room to grow, where it took the parent's height before (CA-1432)
- **CoreCheckRowItem**: a blank `subtitle` counts as none; it drew an empty second line before (CA-1508)
- **CoreInlineErrorRow**: disabling the action while a finger holds it no longer throws (CA-1510)
- **CoreStatusBadge**: the label keeps the same letter spacing wherever the badge sits; before, it took the spacing of the text around it, such as an app bar title (CA-1616)
- **Text with no `Material` above it**: `CoreInlineErrorRow`, `CoreInputChip`, `CoreDatePicker`, `CoreGeometryArea`, `CoreKeyboard`, `CoreEstimateSummaryCard` and `CoreStatusBadge` no longer draw Flutter's yellow underline (CA-1379, CA-1432, CA-1434, CA-1510, CA-1616)

### 📝 Docs

- Every public member has a `///` doc, and `public_member_api_docs` is on: `flutter analyze` and CI fail on a public member without one (CA-1386)

### 🧪 Tests

- New and updated widget tests, accessibility tests and goldens for the parts above. `setupA11yTest` runs on a real 375 x 667 dp phone view, so a small tap target near the edge no longer passes unchecked (CA-1434)
- See #310 to #313, #315 to #317, #319, #320, #322, #327 to #330, #332 to #334, #337 to #339, #341, #343, #344 and #346

## [0.122.0] - One flat drag handle on the sheets and the keypad, and two fixes

### ✨ Features

- **CoreDragHandle**: one flat bar, 32 x 4, radius 2, `iconGrayLight`, 8 dp above and 8 dp below, as the storyboard's sheet handle. `focused` draws a 3 dp `outlineFocus` ring 5 dp outside the bar. **CoreDragHandleArea** wraps the handle and the content under it and gives the handle a 48 dp tap and vertical-drag area; the content under it keeps its own taps and drags first (CA-1361)
- `CoreQuickSheet`, `SingleItemSelector`, `CoreFunctionKeyBottomSheet` and `CoreValueEditorSheet` draw `CoreDragHandle`. A sheet header or title now starts 20 dp below the sheet top (36 dp before). A tap on the Function keys sheet's handle closes it. `SingleItemSelector` turns Material's handle off, so its "Dismiss" node is gone; a screen reader closes the sheet from the modal barrier (CA-1361)
- The calculator keypad draws `CoreDragHandle` in place of its curved handle, and the same bar open and collapsed. Its tap area is the full width and 48 dp high, so a collapsed keypad is 48 dp high (40 before) and an open one is 4 dp shorter. Focus shows the ring in place of a grey band, and the press band is `backgroundGrayMid` (CA-1361)

### 🔧 Fixes

- **Theme**: the light `iconGrayLight` is `gray400` (#98A2B3), Figma's Icon Color/Grey Light; it was #D0D5DD. Disabled switch knobs, search box icons, selector chevrons and date picker arrows are darker in light mode. Dark is unchanged. The keyboard's key-press flash keeps #D0D5DD through the new `keyboardPressFlash` token (`CoreKeyboardColors.pressFlash`, `CoreDarkKeyboardColors.pressFlash`), and `CoreDigitInput.pressFlashKey` finds it in tests (CA-1402)
- **CoreUnderlineTextField**: a suffix, unit or accessory starts where the value ends: Waste reads "10%", not "10 %". The 1 px Flutter keeps after the text is dropped while no caret and no selection shows. A hint wider than the value no longer keeps the field wide once a value is typed. The `large` size rests on `outlineHover` (#003A54 in light), as the storyboard draws it; disabled stays `lineMid` (CA-1561, CA-1564)

### 🧪 Tests

- New and updated widget tests and goldens for the drag handle on each sheet and the keypad, the `iconGrayLight` and press-flash tokens, and the underline field's suffix gap, hint width and `large` underline; see #301, #302, #306 and #307

## [0.121.0] - A sizes table row's pencil can hand the edit to the app

### ✨ Features

- **CoreGeometryArea**: `CoreSizesTableData.onEdit` (`void Function(CoreSizeCardData row, int index)?`), the counterpart of `onAdd` for a row's edit. When it is set, the row's pencil and a tap on the row call it with the row and its index instead of opening the built-in `CoreValueEditorSheet`, so the app can open its own sheet with its own fields and validator — the calculator's "Edit size" sheet has a Length and a Width field pre-filled with the stored size and refuses zero, where the built-in sheet gives one field per column header pre-filled with the cell text and has no validator (UX Design Doc Section 1.4, "Rows can be added, edited with the pencil"; Section 1.5, the value editor "Opened by … a table row's pencil" with "Length and Width for a size"; term 2.16, "A sheet size of zero is refused"). The pencil renders when `onEdit` or `onSaved` is set, and reserves its 48 dp in the row and the header as before. Set alongside `onSaved`, `onEdit` takes the rows, and an add action with no `onAdd` still opens the built-in sheet and reports through `onSaved`. `editRowSemanticsLabelBuilder` is asserted with `onEdit` as with `onSaved`, since either renders the pencil; `addResultLabel`, which names the built-in sheet's commit key for an add, is still required with `onSaved`; `editLabel` and `editResultLabel`, which the built-in edit sheet alone shows, are required with `onSaved` only when `onEdit` is not set. `onEdit` is called on every tap, so an app that opens a sheet should ignore a tap while that sheet is open, and once it has awaited it should find the row by its `id`, not by the index, as the rows may have changed. A table with `onSaved` alone behaves as before (CA-1520)
- Showcase: the geometry area screen's sizes table hands its pencil to `onEdit`, which names the row and its index in a snack bar

### 🧪 Tests

- `core_geometry_area_test.dart`: the pencil hands the row and its index to `onEdit` and opens no sheet; a tap on the row body does the same; `onEdit` alone renders the labelled pencil and reserves one button of header width; set alongside `onSaved` it takes the pencil and opens no sheet, while Add still opens the built-in sheet and reports through `onSaved`; a trash button beside it deletes without calling `onEdit`; a reorderable table's pencil calls it too; an empty table with `onEdit` keeps its column titles where they are once a row is added, and where the built-in sheet's pencil puts them; two quick taps on the pencil call `onEdit` twice, as CoreUI does not drop the second; a swipe on a row with `onEdit` and `onDeleted` deletes it without calling `onEdit`; with `onSaved` alone the pencil still opens the built-in sheet pre-filled; `onEdit` requires `editRowSemanticsLabelBuilder` and needs no entry-sheet labels; with `onSaved` as well it needs no `editLabel` or `editResultLabel`, and still requires `addResultLabel`. `core_geometry_area_a11y_test.dart`: a pencil answered through `onEdit` is a labelled button that meets the tap-target guidelines in both themes, and a screen-reader tap on it, or on the row, calls `onEdit` with that row's index. Goldens are unchanged

## [0.120.0] - The value editor can hold a name typed with the system keyboard

### ✨ Features

- **CoreValueEditorSheet.nameLabel** (both modes and both `show` helpers): adds a text field for a name, typed with the system keyboard, above the number fields the calculator keyboard types — the densities table's "+ Add material", which takes "topsoil" and 2,000 lbs/yd³ (UX Design Doc walkthrough 20.4). The field renders with a trailing `*` like the others and starts with **initialName**; the first number field still takes focus when the sheet opens. While the name has focus the calculator keyboard, and with it the commit key, gives way to the system one; the system keyboard's "next" action, or a tap on a number field, brings it back, and Add or Update is pressed from there. **nameValidator** refuses the name on Add or Update the way `validator` refuses a number: the message shows beneath the name field, the sheet stays open, and the first keystroke clears it. The commit reports the name as typed through the new `SizeEntryResult.name` and `CoreValueEditorResult.name`, `null` on a sheet without a name field; `onSaved` does not carry it. While `onSubmit` answers, the name field keeps its normal look but takes no tap and no focus, as the number fields hold: a tap on it does nothing and the calculator keyboard stays. `CoreValueEditorSheet.nameFieldKey` (`value_editor_name_field`) marks the field for Patrol and widget tests. A seed or validator passed without `nameLabel`, or an empty `nameLabel`, is refused by a debug assert; a label of only spaces is not, as the constructor is `const` (CA-1523)
- On a refused commit focus moves to the first field with a message — the name field first, then the number fields in order — as term 2.16 of the UX Design Doc says: "Focus moves to the first field with an error.". This applies to every sheet with a validator, with or without a name field
- A `validator` or `nameValidator` that throws keeps the sheet open with no new message, asks `onSubmit` nothing, and its error goes to `FlutterError.reportError`, as a throw from `onSubmit` does; before, it escaped the commit as an uncaught async error
- **CoreTextField.textInputAction**: the action button of the system keyboard, passed through to the field; null leaves the platform's default
- `core_geometry_area.md` says the built-in sheet has no name field, so a densities table opens the sheet itself through `onAdd`
- Showcase: "Add material — a name field and a density", which refuses an empty or a stored name with the app's words

### 🧪 Tests

- `core_value_editor_sheet_test.dart`, "name field": the field leads the number fields and the name comes back as typed; a stored name, and the row's value, come back with the edit intent when editing; a name of spaces reaches the name validator as typed, and a long name stays on one line; while the app answers the name field keeps its look (not read-only, not disabled), and a tap on it takes no focus and leaves the calculator keyboard, which comes back to the name once the app answered; a name label added or removed on a mounted sheet builds or drops the field and brings the calculator keyboard back; at 200% text on a 320 × 568 phone, after a refused name and a tap on Density, the calculator keyboard shows with the Density field inside the visible fields area and no overflow, and the message scrolls into that area (both do not fit at once: the area is 108 dp tall there); a sheet without a name label has no field and reports no name; single-value mode reports the name too, and starts with the stored name and refuses a name already in the list (`"concrete" is already in the list.`), staying open; a refused name shows its message, keeps the sheet open, takes focus and clears on the first keystroke; a name error shows with a number error and focus goes to the name; a refused number takes focus to the first field with an error; the calculator keyboard gives way while the name has focus and comes back on a number field; the name field asks for the system keyboard's "next" action, and "next" moves focus to the first number field; a name already in the list is refused with the app's message, and ⌫ in the name field clears it; a `nameValidator` or a `validator` that throws is reported to `FlutterError.reportError` under `ripplearc_coreui`, asks the app nothing and keeps the sheet open with no message; an app refusal keeps the name and the Density field's own `3` as typed, and a name keystroke clears it; an empty label, or a seed or validator without a label, is refused. `core_text_field_test.dart`: `textInputAction` reaches the inner field, and is null by default. `core_value_editor_sheet_a11y_test.dart`: the name field is read as "Name*" before "Density*"; a sheet with a name field, and a refused name, meet the guidelines in both themes (each theme in its own keyed `MaterialApp`, as the other a11y tests)
- Goldens: `core_value_editor_sheet_name_field.png` / `_dark.png` (an Add material sheet with "topsoil" typed above a Density of 2000) and `core_value_editor_sheet_name_refused.png` / `_dark.png` ("Type a name." under the empty Name field, after Add with a Density of 2000) and `core_value_editor_sheet_name_waiting.png` / `_dark.png` ("topsoil" and 2000 after Add while the app answers: the name in its normal look, Add dimmed) are new (412 × 800); the other goldens are unchanged

## [0.119.0] - The value editor waits for the app's answer before it closes

### ✨ Features

- **CoreValueEditorSheet.onSubmit** (multi-column, `Future<CoreValueEditorError?> Function(SizeEntryResult)`) and **onSubmitValue** (single value, the same for `CoreValueEditorResult`; `showSingleValue` takes it as `onSubmit`): awaited on Add or Update once the validator passed, before the sheet closes. While the app answers, the commit key is disabled and the fields hold: a second tap, a digit, a control key or a unit key does nothing, so the result is what the fields show. `null` closes the sheet with the result, as a plain commit does. A `CoreValueEditorError` (`title`, `message`) keeps the sheet open with every field and the unit as typed, and the commit key answers again at once; the title and message show above the fields, inside their scroll area, as one live region a screen reader announces, until the next digit, control or unit key. A callback or future that throws keeps the sheet open the same way with no message and is reported through `FlutterError.reportError`. A sheet dismissed while the app is still answering takes no answer; an error the future throws later is still reported. In single-value mode `onSaved` is called only once the answer is `null`, with the result's value and unit. Without a callback nothing changes (CA-1537)
- **CoreValueEditorError**: `message` must not be empty or only whitespace (asserted, so the constructor is not `const`); an empty or whitespace-only `title` counts as null
- **CoreInlineErrorRow.title**: an optional bold first line (`bodyMediumSemiBold`, `textError`) above the message, with the icon centred on it, for an error that names what failed. Null, empty or only whitespace draws the row as before. The value editor's error is a `CoreInlineErrorRow` with a title
- **CoreKeyboard.resultEnabled** and **CoreResultButton.enabled** (`true` by default): `false` dims the result key, drops its tap action and reads it as disabled with no hint, the way `parenEnabled` already holds the bracket key. The value editor uses it while the app answers
- `CoreValueEditorSheet.submitErrorKey` (`value_editor_submit_error`) on the error row, for Patrol and widget tests
- Showcase: the multi-column size sheet and the sheet-size sheet answer after a second, so the disabled commit key can be seen; the size sheet refuses a side of "0" and the sheet-size sheet refuses "0", both with the app's "Size not added" words

### 🔧 Fixes

- **CoreValueEditorSheet** on a short screen: the header and fields area is `Flexible`, so when the sheet is taller than the screen, as at 200% text on a 320 × 568 phone with an error showing, the fields' scroll area shrinks instead of the sheet overflowing. At sizes where it fits, the layout is unchanged

### 🧪 Tests

- `core_value_editor_sheet_test.dart`, "submit callback": a `null` answer closes the sheet with the result (values, index, intent); an error keeps the sheet open with both typed values and shows the title and the message above the first field in a live region read as "Size not added\nThis size was not added. Try again."; a refusal keeps the picked unit and the next answer takes it; a message with no title, an empty title, or a title of only spaces, shows alone; an empty message, or one of only whitespace, is refused; an answer that throws is reported, keeps the sheet open with the value and the commit key answering, and the next answer closes it; a callback that throws before it returns a future is reported the same way; a digit, a unit, ⌫ and C typed while the app answers are ignored, so after a refusal the field and the unit are still what was asked about and the next commit, the popped value and `onSaved` all carry them; two taps in the same frame ask once; while the app answers the commit key reads as disabled and a later tap asks nothing; after an error the key answers again and the next answer closes the sheet; the next digit, a unit key, ⌫ or C clears the error; a second commit after a refusal hides the error while the app answers; a failing validator asks the app nothing; `onSaved` waits for the answer and is not called on an error; a sheet dismissed while the app answers takes no answer and throws nothing, and an error its future throws after that is still reported; at 200% text on a 320 × 568 phone the error does not overflow the sheet and its title can be scrolled into view, and a long title wraps onto several lines with the icon on its first line. `core_keyboard_test.dart`: `resultEnabled: false` silences the result key alone, and the key answers again once it is back. `core_keyboard_a11y_test.dart`: a disabled result key keeps the keyboard within guidelines, reads as disabled, has no hint and no tap action. `core_value_editor_sheet_a11y_test.dart`: the error meets the guidelines in both themes, each theme on a fresh sheet that shows no error before the tap, and is a live region labelled exactly with the title and the message. `core_inline_error_row_test.dart`: a title is drawn above the message in `bodyMediumSemiBold` and `textError` with the icon centred on it, an empty title, or one of only whitespace, shows the message alone, and the title and message are one live region
- Goldens: `core_value_editor_sheet_submit_error.png` and `_dark.png` are new (412 × 800): an Add size sheet with 48 and 96 typed in, under "Size not added" / "This size was not added. Try again."; `core_value_editor_sheet_waiting.png` and `_dark.png` are new (412 × 800): the same sheet while the app answers, Add dimmed and the fields as typed; `core_inline_error_row_title_light.png` and `_dark.png` are new (320 × 75). The other goldens are unchanged

## [0.118.0] - The worked-first band fades, is read once, and shows in history (2/2)

### ✨ Features

- **CoreDisplayArea.workedFirstBand**: the band of 1/2 fades in over 150 ms when the span arrives and out the same way when it goes, from where it was: the last span is kept while it fades, over the chips it was drawn behind, as long as those chips are still on the tape, so a tape that grows while the band fades does not widen it onto the new chips. A chip counts as the same chip when its key, label and value are. When the tape is replaced or cut short, in the same build or in a later one during the fade, the band goes at once, so it never fades behind chips it was not worked out for. While the span stays, a tape that grows or is replaced keeps the band at full strength, behind the chips the span names. A screen reader hears `CoreWorkedFirstBand.semanticsLabel` once ("Worked first, 2 plus 3, equals 5"), then each chip as its own stop, and hears nothing for a span that covers no chip (UX Design Doc rule 4.6; CA-1479)
- **CoreHistorySessionData.workedFirstBand**: a session card draws its own band behind its chips, since the band is never saved and history shows it as the tape did. A card's band does not fade: it is drawn at once, so a session that takes another's place in the list never shows the other's band. In a card that can be restored the card stays one stop for a screen reader and reads the band's label as part of it, before the chips. The display-area showcase gives its "Yesterday" session a band (CA-1479)

### 🧪 Tests

- `display_area_worked_first_band_test.dart`: the band fades in over 150 ms, read off the wrap's paint between frames; when the span goes and its chips stay it fades out over 150 ms keeping its last span, with the screen-reader label gone at once; when the tape is replaced, or cut shorter than the span, as the span goes, no band is painted; the band fades in, out and in again; a span that comes back half-way through the fade-out fades in from where it was; a span that grows widens the box at once with no second fade, and the same span given again does not restart the fade; a screen reader finds the label once, on the node that holds the three chips, each still its own button node, and finds nothing for a span that covers no chip; a session card draws its own band at full strength at once; a session that takes the place of a banded one draws no band; a session with a band and no chips draws none and announces nothing; a session band that runs past its chips stops at the last chip; a card that can be restored is one button that reads the label once, before its chips; in a card that cannot be restored the label is a node of its own above the chips, apart from the card's date. Half-way through the fade-in the pixel just left of the first chip is neither the band's fill nor the tape, and the pixel on its edge neither the edge nor the tape; at 150 ms they are the full fill and edge. A chip that keeps its value under a new label, or under a new key, is a new chip, so the band goes at once with the span; a span that ran past the chips and goes as the tape grows to seven chips fades over the two chips it was drawn behind, with no error, and is gone after 200 ms; a span that starts past the chips goes with no error; while the span stays, a tape that grows keeps the box where it was at full strength, and a replaced tape gets the box behind its new chips at once; a tape replaced during the fade-out drops the band at once, and one that grows during it lets the band fade on over its own chips
- Goldens: `display_area_worked_first_band_session_{light,dark}.png` are new: the area in `expandedPrevious` with a session card that bands `2` and `+3`. Every other golden is unchanged; the goldens of 1/2 are taken after the fade

## [0.117.0] - The worked-first band's colours, span and look (1/2)

### ✨ Features

- **CoreWorkedFirstBand**: `CoreWorkedFirstBand(start, end, semanticsLabel)` names the chips, by index into a chip list, that a light grey band is drawn behind: the part of a chain that is worked first, `2` and `+3` in `2 + 3 × 4` (UX Design Doc rule 4.6, "a light grey band appears behind the chips"; CA-1479). The consumer works the span out from the keys; `semanticsLabel` names the band in words ("Worked first, 2 plus 3, equals 5"). `covers(index)` says whether a chip is under it. A debug build refuses a span that starts below 0 or ends before it starts, and an empty label; these are asserts, so in a release build a span that ends before it starts covers no chip
- **CoreDisplayArea.workedFirstBand**: the band is drawn. The chips' own `Wrap` paints a light grey band behind the chips of the span before it paints the chips, so no chip moves, the gaps do not change and each chip keeps its own tap; chips on one run share a box, and a span that wraps onto more runs gets a box per run. Its look is the doc's (UX Design Doc rule 4.6): the `backgroundWorkedFirstBand` fill with a 1 px `lineWorkedFirstBand` edge, 12 dp corners (`CoreRadius.radius12`), reaching 6 dp past the chips at the sides and 4 dp above and below. Since 0.112.0 a chip is a 48 dp tap box with its visible pill in the middle, so the band is drawn round the pills, not round the boxes: it reaches into the boxes' empty space and the gaps between chips and, at the edge of the tape, into the tape's own side space. From about 190% text a pill fills its 48 dp box and the pills of two runs touch; there the boxes of two runs meet halfway between the pills instead of overlapping, and on a collapsed tape of three or more runs the band of the top run shown is cut at the tape's top edge, where the run above it is cut. A collapsed tape of three or more runs, which scrolls to show the last two, keeps that side space for the band while the runs above stay hidden. A span that runs past the last chip stops at the last chip and one that starts past it draws nothing, so the band is never behind the error chip. `null`, the default, draws none and nothing changes. The display-area showcase bands the first two chips once the tape holds a third. The fade, the screen-reader label and a session card's band follow in 2/2 (CA-1479)
- **Colour tokens** `backgroundWorkedFirstBand` and `lineWorkedFirstBand` on `AppColorsExtension`, the band's fill and 1 px edge from the doc: `#E3E7EE` and `#C4CBD6` in the light theme, `#2B313A` and `#434C58` in the dark theme. The doc gives them, so they sit in the palette as four colours of their own (`workedFirstBandFill`, `workedFirstBandEdge` and their `Dark` pair) rather than as steps of a scale. Both tokens are required parameters of the `AppColorsExtension` constructor, so an app that builds its own extension, instead of `CoreTheme.light()` / `CoreTheme.dark()` or `copyWith`, adds the two
- **CoreRadius.radius12** (new): 12 dp, the band's corners

### 🧪 Tests

- `display_area_worked_first_band_test.dart` (new): `CoreWorkedFirstBand.covers` is inclusive of `start` and `end`, a span on one chip covers that chip alone, and no span covers an index below 0; two bands built apart with the same span and label are equal, and a different start, end or label makes a different band; a span that ends before it starts, one that starts below 0 and an empty label are each refused in a debug build. With no band no box is painted; a band over the first two of three chips paints one box that covers both pills, reaches 6 dp past them at the sides and 4 dp above and below, stops short of the third chip and moves no chip, on the screen as well as inside the wrap; the box round a one-digit chip is drawn round its pill and stays inside its 48 dp tap box; at 200% on 320 dp, where the pills of two runs touch, the boxes of the two runs meet between them and do not overlap; the pixel beside the first chip is the band's fill with a band and the area's colour without one; a span that wraps onto two runs at 320 dp paints one box per run; on a collapsed tape of three runs the band's fill shows beside each of the two runs on screen and the run above stays hidden; a span that runs past the chips stops at the last chip, short of the error chip, and one that starts past them paints no box; the one-box test also runs on a 360 dp phone and at 200% text; a span on one chip paints one box round that chip; an empty tape with a band lays out with no error and shows its placeholder; in `expandedCurrent` the band is painted too. `display_area_test.dart` finds the chips' wrap by `is Wrap`, since it is now a `Wrap` subclass. `theme_extensions_test.dart`, group `worked-first band colour tokens`: the four doc colours, `copyWith` with and without the two tokens, and `lerp` between the themes. `radius_test.dart`: `radius12` is 12 dp
- Goldens: `display_area_worked_first_band_{light,dark}.png` are new: the collapsed area with `2`, `+3`, `×4` and the band behind the first two. `display_area_worked_first_band_two_runs_light.png` is new: at 320 dp the two chips under the band each take a run, and the band is one box per run. `core_color_tokens.png` and `core_dark_color_tokens.png` are re-rendered with a `backgroundWorkedFirstBand` and a `lineWorkedFirstBand` swatch. Every other golden is unchanged

## [0.116.0] - One token for the 1 px hairline

### ✨ Features

- **CoreStrokes.hairline** (`lib/src/theme/strokes.dart`, new): one token for the 1 px stroke that the components each drew as their own number, or left to Flutter's default border width. `CoreDivider.thickness`, `CoreButton.hairlineBorderWidth`, `CoreCalculatorChipTheme.borderWidth` and `CoreChipTheme.borderWidth` are that token. These read it: the switch's off-track border and the offset that keeps its knob inside that border; the regular and compact underline field's underline; the six outline borders of `CoreTextField` and the rule beside its phone prefix; the date picker header's bottom rule and the ring round today; `CoreStatusBadge`, `CoreDetailsRow`, `CoreOutlinedIconButton`, `CoreSearchBox`, the pressed `CoreDateFilterChip`, the sheet header's bottom line, and the preferences sheet's row line and value outline. The large underline field keeps its own 2 px stroke, and the wider strokes (focus rings, the 1.5 px close button, the 2 px keyboard keys) keep theirs. Nothing looks different: the token is `1.0`, the value each of them had (CA-1490)
- The date picker header's rule stays a `BorderSide` inside its `BoxDecoration` rather than becoming a `CoreDivider`: both add the same 1 px to the header's height, so the swap would change the widget tree and nothing on screen, and this chore leaves the tree as it is; the rule's width now comes from the token (CA-1490)

### 🧪 Tests

- `strokes_test.dart` (new): the token is one logical pixel; `CoreDivider.thickness`, `CoreButton.hairlineBorderWidth` and `CoreCalculatorChipTheme.borderWidth` are the token; a chip draws the token at rest and twice the token when focused or highlighted; the regular and compact underline fields' stroke is the token and the large one's is 2 dp. The other parts pass the token inline or through a private constant at the value they drew before, so no test can tell the token from the old number there; their goldens, like every other golden, are byte-identical. `switch_widget_test.dart`: the knob's inset from an on track reads the token

## [0.115.0] - A receipt that stays wraps its whole message

### 🔧 Fixes

- **Toast.receipt**: a receipt that stays until it is answered, which is one with a `null` `duration` or a timed one a screen reader holds open, wraps its whole `description` onto as many lines as it needs, where every receipt held its message to two lines and ended it in an ellipsis. The calculator draws "Editing this group. Press ( ) to close it. If you type nothing, everything stays as it was." in the receipt look with a Close action and no timer (UX Design Doc Sections 1.7 and 5.6), and at 360, 390 and 430 dp the drawn text ended at "If you typ…", so the promise that nothing is lost was not on the screen. A timed receipt is glanced at and keeps its two-line cap, so the receipts with `Undo` look as they did. A new `wrapsWholeMessage` parameter sets it either way, and `CoreToast.showReceipt` uses it so that `disableTimers()`, which hands the widget a `null` duration, does not change how a receipt asked for with a duration looks in a test. A message that wraps has no line limit: at 200% text on a 360 dp screen the sentence above takes 12 lines beside Close, in a receipt 586 dp tall, so such a message should stay short (CA-1464)

### 🧪 Tests

- `toast_widget_test.dart`, group `Receipt Toast`: at 360 dp the 91-character description with a Close action and no timer is drawn on more than two lines, inside the toast, and the Close action still answers it; a timed receipt a screen reader holds open draws it whole too; `wrapsWholeMessage: true` wraps a timed receipt and `false` holds one with no timer to two lines; at 200% text on a 360 dp phone the whole message is inside the toast and the toast is shorter than the screen; the same description with the default timer keeps the two-line cap and its ellipsis; with no timer an empty message lays out as tall as the action, one 120-letter word breaks onto more lines inside the toast, and a message with a highlight and a View action shows whole; a receipt that loses its timer while it shows wraps, and is held to two lines again when the timer comes back. `core_toast_test.dart`: with timers disabled, `showReceipt` with a duration keeps the two-line message and with no duration wraps it
- Goldens: `toast_receipt_plain_message_{light,dark}.png` are new, the 91-character message at 360 dp with its Close action. Every other golden is unchanged

## [0.114.0] - The typing dots, the loading indicator and the unit switch meet contrast in both themes

### 🔧 Fixes

- **CoreWritingDots**: the dots take their colour from the theme, `iconDark`, through a Lottie `ValueDelegate` on the animation's three fills, instead of the colour fixed inside `assets/animations/writing_dots.json` (#015B7C). In the light theme `iconDark` is that same colour, so nothing changes there; in the dark theme it is `orient300`, 8.12:1 on the display area's `backgroundBlueLight` (#00344E), where the file's colour read 1.7:1 and the dots were almost invisible (WCAG 1.4.11 asks 3:1). A new `color` parameter overrides the token, and a colour that is partly see-through draws the dots that much see-through (the colour goes in through a second delegate on the fills' opacity, because Lottie drops a fill colour's alpha); under a theme without the CoreUI colours the dots take the `iconDark` of the CoreUI colours that match the theme's brightness. The three fills in the animation file are now named `Fill`, which the delegate's key path `['**', 'Fill']` needs. The Core Writing Dots showcase has a "Custom colour" card: the dots in `textSuccess`, and the same colour at 40% (CA-1488)
- **CoreLoadingIndicator**: the dots take their colour from the theme, `iconDark`, the same way, instead of the #015B7C fixed inside `assets/animations/loading.json`, which read 2.36:1 on the dark `pageBackground` (#101828). In the light theme nothing changes (`iconDark` is that colour, 7.21:1 on the light page); in the dark theme the dots are `orient300`, 10.99:1 on the page. A new `color` parameter overrides the token, with the same see-through behaviour, and the five fills in the animation file are now named `Fill`. The two components share the delegates through `ThemedLottieFills`, which is not exported. The Core Loading Indicator showcase has a "Custom colour" row (CA-1488)
- **CoreSwitch**: the Imperial / Metric switch's off knob and border are drawn in `textSuccess`, the green the "Imperial" face already uses (`green600` in the light theme, `green300` in the dark theme), instead of `iconGreen` (`green500`). The text contrast guideline reads the whole switch, where the knob and the border are more pixels than the 12 px face, and measured that `green500` at 3.30:1 on the light page (#F9FAFB), under the 4.5:1 it asks of the face; `green600` reads 4.88:1 there. The on state, the other switch types and the dark theme, where `textSuccess` and `iconGreen` are the same `green300`, are unchanged (CA-1491)

### 🧪 Tests

- `core_writing_dots_contrast_test.dart` (new) reads the pixels the dots paint: in both themes every solid pixel is `iconDark`, which reads at least 3:1 on `backgroundBlueLight`; in the light theme the token is the colour the animation file holds; a `color` passed in is what is painted; a colour that is 40% opaque paints dots that are 40% opaque, and a fully see-through one paints none; under a plain light or dark `ThemeData` the dots take the `iconDark` of the matching CoreUI colours; the three fills in the animation file are named `Fill`. `switch_widget_test.dart`: the imperial off knob and border wear the face's green and reach 4.5:1 on the page in both themes, and the face reaches 4.5:1 on its track; an `inactiveColor` passed in still wins on the imperial off knob and border. The construculator-app a11y test that carried the CA-1491 opt-out passes against this switch with the contrast check on
- `core_loading_indicator_contrast_test.dart` (new) reads the pixels the indicator paints: in both themes every solid pixel is `iconDark`, at least 3:1 on `pageBackground`; in the light theme the token is the colour each of the file's five fills holds; the five fills are named `Fill`; a `color` passed in is what is painted; a colour that is 40% opaque paints dots that are 40% opaque; under a plain dark `ThemeData` the dots take the dark `iconDark`
- Goldens: `core_writing_dots_component_dark.png` (new, the four sizes on the dark page) and `core_writing_dots_display_area_dark.png` (new, 40 dp dots on the dark display area background); `core_writing_dots_component.png` is unchanged. `switch_component.png` and `core_function_key_bottomsheet.png`, the light goldens that show an Imperial switch in its off state, are re-rendered with the `green600` knob and border, and `display_area_long_label_dark.png` with the dark dots in their new colour. `core_loading_indicator_light.png` and `core_loading_indicator_dark.png` (new, 40, 80 and 128 dp indicators on the page); the light one is byte-identical to the same test rendered before this change

## [0.113.0] - The collapsed display area grows with the text size

### 🔧 Fixes

- **CoreDisplayArea**: the collapsed area was always 228 dp tall (`CoreSpacing.space57` as both its minimum and maximum height), so at a large text size the value, the most important thing in the area, was cut off at the bottom. It is still 228 dp at the default text size, and at any smaller one, and now grows with the text, up to 228 dp times the scale of the text: at 200% on a 390 dp phone a chip, the two-line label "Pitch-rise per 12in run" and the value "6in/12in" need 242 dp, and the area is that tall, with the whole value visible. Each of the two rows the collapsed tape shows is as tall as a chip's 48 dp box, or as the chip's visible pill when the text makes that taller (`_HistoryChips.chipRowHeight`): from about 190% text the pill outgrows the box, and at 200% two fixed 48 dp rows cut 4 dp off the upper row. The scale is read from the chips' value text (`bodyMediumSemiBold`, 14 dp) by `_HistoryChips.largeTextFactor`, because small text grows the most, not by scaling 228 dp, so a text scaler that leaves large sizes alone grows the area too. Past 228 dp times the scale the area still cuts what does not fit (CA-1487)
- **CoreDisplayArea**: the close icon of the collapsed area stays centred on the first row of chips when a large text size makes that row taller than 48 dp. Since 0.112.0 the icon sits in a 48 dp box beside the first row's 48 dp chip boxes, which centres it on them; from about 190% text the chip's pill outgrows its box (at 200% a chip is 50 dp tall), and the icon's box now grows with the row, so the icon's centre stays on the chip's. Below that nothing moves and the existing goldens do not change. When the chips wrap onto more rows the icon stays beside the first row. This is the collapsed area only: in `expandedCurrent` the icon stays at the top of the row, 13.5 dp from the top of the area, at every text size, where it is at the default text size (CA-1489)
- **CoreDisplayArea**: at 200% text on a 320 dp phone the empty tape row's placeholder, which wraps beside the System of units pill, ran 24 px below the collapsed area; the area now grows to hold it, with the pill beside it (CA-1492)

### 🧪 Tests

- `display_area_text_scale_test.dart` (new): at 390 dp and 100%, 130%, 200% and 300% text the whole value shows inside the collapsed area, which is 228 dp at 100% and no taller than 228 dp times the scale; at 200% the value needs more than 228 dp and the area is taller; at 130%, 180% and 200% the close icon and the first chip share a centre, and at 180%, where the pill still fits its 48 dp box, the icon is still 12 dp from the top; at 100% the icon is 12 dp from the top and 40 dp tall and centred on the chip's 48 dp box, 8 dp from the top, with its 30 dp pill; with two chips at 200% the chips wrap and the icon stays beside the first row, above the second; at 320 dp and 200% two chips wrap, the icon shares a centre with the first chip and the value shows inside the area; at 320 dp and 200% with a `CoreButton` pill the placeholder runs past 228 dp and shows whole above the bottom of the area, beside the pill; at 80% and 85% text, where 228 dp times the scale would be less than 228 dp, the area lays out without an error and is 228 dp, and at 85% two rows of chips with a factor both show whole; under a text scaler that doubles text and leaves 228 as it is, the area grows to show the value; at 200%, where a chip is taller than its 48 dp box, a tape of three rows shows its last two rows whole, and chips on three rows keep the tape at two rows of chips with the close icon centred on the first row shown; at 200% on 320 dp an empty tape with nothing in its slot shows its placeholder whole; a theme whose chip value text (`bodyMediumSemiBold`) has a font size of 0 keeps the area at 228 dp; in `expandedCurrent` (seven chips, one fling down) the close icon is 13.5 dp from the top at 100% and at 200%, with the first chip's 48 dp box 24 dp from the top at 100%. `display_area_large_text_test.dart`: the collapsed area at 3.12 and 3 times the text size is at least 228 dp and at most 228 dp times the scale, with the close icon and the pill still inside it and taking a tap
- Goldens: `display_area_long_label_{light,dark}.png` are re-rendered at 390 × 300 with the value "6in/12in", which the fixed height left out of the 0.102.0 golden: the area grows past 228 dp to show it, with the close icon centred on the chip. Every other golden is unchanged

## [0.112.0] - CoreCalculatorChip 48 dp tap area

### 🔧 Fixes

- **CoreCalculatorChip tap area**: the chip was 30 dp high, so it could only be tapped across 30 dp, and its accessibility tests had the tap-size check turned off. Every chip now takes up at least 48 x 48 dp, with the 30 dp chip centred in it, as `CoreFilterChip` and the `CoreChip` × do. A tap anywhere in the box reaches the chip. `CoreCalculatorChip.minTapTargetSize` holds the 48 dp and `CoreCalculatorChip.pillKey` finds the visible chip
- **Pressed look**: the layer is now drawn on the visible chip from the `InkWell`'s pressed state, so a press in the larger box tints only the chip. The chip's fill is a plain `Container` again, with its shadow
- **Visual change on the tape**: on the current tape the 48 dp boxes of two chip rows touch (the run spacing is now 0), so the rows are 48 dp apart instead of 38 dp and the visible chips of two rows are 18 dp apart instead of 8 dp. Previous-session cards keep their 8 dp run spacing, so their rows are 56 dp apart. A chip narrower than 48 dp, such as a one-digit chip (about 36 dp), is centred in a 48 dp wide box, so the space beside it grows too: about 14 dp to a long chip instead of 8 dp, and about 20 dp between two such chips. The collapsed history keeps two rows: its height is now two 48 dp rows (96 dp). Chip and display-area goldens change; app goldens that show the tape change once the app moves to this version
- **Collapsed display area stays 228 dp high**: to fit two 48 dp chip rows, the collapsed tape has no top or bottom padding (was 4 dp each), the space above the tape is 8 dp (was 12 dp) and there is no space below it (was 4 dp). With two chip rows and a dependent key, the O.C pill now ends 10 dp above the bottom edge of the card (was 22 dp). With an empty tape the close button does not move
- **Tape rows are centred**: the error message now sits on the same centre line as the chips in its row, and in the collapsed card the close button shares a centre line with the first chip row

### 🧪 Tests

- Every chip type takes up at least 48 x 48 dp with the visible chip centred in it; a one-digit chip is 48 dp wide; a tap above the visible chip reaches it; a press there tints only the chip; the layer goes away when a held chip turns inert. The chip accessibility tests now run the tap-size and labelled-tap-target guidelines
- With two chip rows and a dependent key, the O.C pill is fully inside the 228 dp collapsed card, with at least 8 dp under it; the 48 dp boxes of two tape rows touch, in the collapsed and the expanded card; with an empty tape the close button ring starts 12 dp below the top of the collapsed card; the close button and the first visible chip row share one centre line; the error message shares one centre line with the chip in its row

## [0.111.0] - CoreCalculatorChip focus look

### ✨ Features

- **CoreCalculatorChip focus**: Tab could move to a chip but it showed no change. A focused chip now draws a 2 px `outlineFocus` edge over its own edge, dashed on the dashed variants and solid on the rest, like the other chips' focus look. The chip keeps its size. A touch tap draws no outline; Tab skips a disabled or inert chip. New `CoreCalculatorChipTheme.focusOutline` and `focusOutlineWidth`, and `CoreCalculatorChip.outlineKey` to find the outline in tests
- The focus edge takes the chip's own corners (`CoreCalculatorChipTheme.focusOutline(radius:)`), so a wrapped error chip's edge follows its fill (CA-1373)

### 🧪 Tests

- Each of the eight types that take input draws the focus outline on Tab; the outline goes away when focus leaves; a touch tap draws none; Tab skips a disabled and an inert chip. New focused goldens for an editable, an active and a dashed chip, light and dark; a wrapped error chip draws its focus edge with its own corners

## [0.110.0] - CoreCalculatorChip with a factor keeps its height

### 🔧 Fixes

- **CoreCalculatorChip factor**: a chip with a `factor` filled the full height its parent allowed, for example 600 dp when placed straight in a `Scaffold`, because its factor icon sat in a `Center`. The icon now sits in the chip's `Row`, which already centres it, so the chip is as high as one without a factor. Chips in a `Wrap`, as on the calculator tape, looked right before and do not change

### 🧪 Tests

- A chip with a factor placed straight in a `Scaffold` is as high as the same chip without one

## [0.109.0] - White page background in the light theme

### 🎨 Visual changes

- **pageBackground**: the light theme's `pageBackground` is now `gray25` (#FFFFFF), the Figma `Background/Page BG`. It was `gray50` (#F9FAFB), the same colour as `backgroundGrayLight`. The dark theme does not change. Every screen background (`scaffoldBackgroundColor`) and every part filled with `pageBackground` turns white: app bar, bottom nav bar, quick sheet, keyboard, function key sheet, value editor sheet, text field, search box, chips, calculator chip, select button, date picker, single item selector, geometry area, success modal, preference value view and the disabled switch track. Each was checked against its Figma fill (Background/Page BG), and none had to move to `backgroundGrayLight` (CA-1373)
- **Preference rows**: the row fill is now `backgroundGrayLight` (Grey Light), with its `lineLight` bottom line, as in the Figma Setting List. It was `backgroundGrayMid`, because `pageBackground` and `backgroundGrayLight` were the same colour. In the dark theme the row moves from `gray700` to `gray800`, which still stands apart from the `gray900` page (CA-1373)
- **For the app**: screens turn white once the app moves to this version, and app goldens that show the page need re-rendering then

### 🧪 Tests

- The light `pageBackground` is #FFFFFF, the dark one stays #101828, and the light `pageBackground` differs from `backgroundGrayLight`. The preference row's fill is `backgroundGrayLight` and differs from the page. Goldens re-rendered: 172. In 167 of them the only change is the page turning white (#F9FAFB to #FFFFFF; other pixels move less than 6 %). The other 5 are the preference sheet's four goldens, `core_preferences_sheet_{light,dark}.png` and `core_preferences_sheet_pressed_{light,dark}.png` (the row fill), and the colour token sheet

## [0.108.0] - CoreCalculatorChip Pressed look

### ✨ Features

- **CoreCalculatorChip pressed**: while a finger is down on a chip that takes input, a `textHeadline` layer at 8 % covers the whole chip, with the chip's own corners (a wrapped error chip keeps its `borderRadiusFor` corners). It goes away when the press ends or is cancelled. The eight tappable types get it: `editable`, `active`, `result`, `error`, `dashed`, `bracketOpen`, `bracketClosed` and `stale`. A `disabled` or `inert` chip does not change. The 8 % is the Figma Pressed variants' "State layer"; the colour is the storyboard's pressed layer, Text Color/Headline, which is near black in the light theme and white in the dark one, so the press also shows on the dark page. `CoreCalculatorChipTheme.pressedOverlay` and `pressedOverlayOpacity` hold them (CA-1373)
- The chip's fill and border are now drawn with `Ink`, so the layer is painted over them. The shadow sits on a box outside the chip's `Material`, so the ink clip does not cut it (CA-1373)

### 🧪 Tests

- Each of the eight types draws the layer over its fill, at the chip's size and corners, while held, in both themes; a wrapped error chip's layer has its own corners; the layer goes away on release and on cancel; a disabled and an inert chip draw no layer while held; the layer shows on a coloured parent. New Pressed goldens, light and dark

## [0.107.0] - A text field's showsFocus draws only the border

### 🔧 Fixes

- **CoreTextField.showsFocus** draws only the focused border. It no longer changes the
  resting label colour. A floated label, as in `SingleItemSelector`, keeps `floatingLabelStyle`,
  so nothing changes on screen. The 0.45.0 and 0.54.0 notes said it also drew the label (CA-1395)

## [0.106.0] - A strip note and an error chip are never cut with "…"

### 🔧 Fixes

- **CoreSuggestionArea**: the `note` is drawn in `bodyMediumRegular` (14/20), the style the UX design doc gives a strip note (Section 1.8), where 0.104.0 drew it in `bodyLargeRegular`. It is never cut with "…": the two-line cap is gone, a long note wraps onto as many lines as it needs, and the strip, which already has a 64 dp minimum height, grows to fit it. At the default text size a note of the app's length (about 52 characters, two lines at 300 px) still fits inside 64 dp, so the keys below do not move (CA-1467)
- **CoreCalculatorChip**: the Error type wraps its message onto more lines instead of ending it in "…", so the user can read what to fix, and the chip grows taller. A wrapped error is as wide as its longest line (`TextWidthBasis.longestLine`), so the chip ends as far after the text as it starts before it, not at the width of the row. Its corners are half the height of a one-line chip (`CoreCalculatorChipTheme.borderRadiusFor`, 14 dp for an error of one line of `bodySmallRegular`), so a wrapped error keeps round corners that do not cut into its text, and a one-line error is the pill it was: the old 24 dp radius already drew as half its height. A value chip's name still ends in "…" (CA-1405), and every other type keeps its corners (CA-1467)

### 🧪 Tests

- `core_suggestion_area_test.dart`: the note's style is Body Medium with no line cap; at 390 px and at 100%, 130% and 200% text a long note and a note of the app's length show every word inside the strip with nothing overflowing, and at 100% the app-length note keeps the strip at 64 dp. `core_calculator_chip_test.dart`: at 390 px and at 100%, 130% and 200% text a long error wraps inside a 192 dp row with every word shown and the chip taller than a one-line error, ending as far after its longest line as it starts before the text; the Error type's corners are half a one-line chip, on one line and wrapped, and every other type's are unchanged
- Goldens: `core_calculator_chip_wrapped_error_{light,dark}.png` are new, with the chip as wide as its longest line; `suggestion_area_note_large_text_{light,dark}.png` are new: the long note at 200% text in a 412 × 240 view, the strip grown to fit it; the note goldens and `suggestion_area_note_two_lines_{light,dark}.png` are re-rendered for Body Medium and the uncapped note; in `core_calculator_chip_long_names_{light,dark}.png` the value-only chip that shortens its value is now an editable chip, since an error no longer shortens

## [0.105.0] - The keyboard's visible English comes from the app

### ✨ Features

- **CoreKeyboardLabels**: one object for every visible word of the keyboard that is not a key's face — the strip's "View all", the "… group" header on the strip and in the "View all" sheet, and the sheet's "Function keys" title, "Measurement System" row and "Imperial" / "Metric" switch faces. **CoreKeyboard** and **CoreFunctionKeyBottomSheet** take it as `labels`; **CoreValueEditorSheet** (both constructors and both `show` helpers) and **CoreSizesTableData** take it as `keyboardLabels` and hand it to the keyboard they embed, so the entry sheet a `CoreGeometryArea` table opens takes the app's words too. With a set supplied, these six are no longer English literals from coreui; the function keys' faces and the group names come from the app through `KeyType` and `GroupNameType`. What still is: the unit keys' faces ("Feet", "Inch", "Yards", "M", "CM", "MM" from `UnitTypeX.label`), which are not in CA-1370's scope and stay as they were (CA-1370)
- The parameter is optional and defaults to `CoreKeyboardLabels.english`, the words the keyboard showed before, so no caller breaks and the keyboard, sheet and value editor goldens are unchanged. As with `CoreKeyboardSemantics.english` (0.91.0), that default is an exception to the 0.15.0 rule that a user-facing string reaches the screen only through the app's localisation, which CA-1370 allows so that no existing caller breaks, at the cost that a call site which forgets the set stays English with no warning
- Showcase: `showcaseKeyboardLabels` ("All keys", "… keys", "Units") is passed by the keyboard, display area, suggestion area, value editor and geometry area screens, the way an app passes its localised words

### 🔧 Fixes

- The "View all" sheet's group header text is flexible and ends in an ellipsis inside a narrow sheet, as the strip's already did, so a long localised header no longer overflows the row beside the drag handle and the dot. The "Measurement System" label takes the width left beside the switch and ends in an ellipsis when short of it, 8 dp (`space2`) from the switch as in the sheet's other rows, where before the row overflowed at 320 dp even in English; where it fits, nothing moves
- An unused private unit-system toggle in the sheet's file, which drew its own "Imperial" / "Metric", is deleted; the sheet has used `CoreSwitch` since the unit row was built

### 🔧 Deprecations

- `UnitSystemX.label` ("Imperial" / "Metric" from a `UnitSystem`) is deprecated: nothing in coreui draws it any more, and it is English only. Read `CoreKeyboardLabels.imperial` / `metric`, or name the system through the app's localisation. The app does not call it

### 📐 Design notes

- `CoreKeyboardLabels.viewAll`, `imperial` and `metric` are documented as short words: the "View all" button sits beside the group header, which gives way first, and the switch's track is a fixed width
- `CoreKeyboardLabels.viewAll` and `groupHeader` say the screen reader reads `CoreKeyboardSemantics.viewAllLabel` and `groupHeader` instead, so the visible words must sit inside those labels (WCAG 2.5.3, Label in Name) for a voice control user to say what they see. The showcase sets follow it: "All keys" is read as "All keys, every function key group", and "Materials keys" as "Materials keys, selects the group"
- Figma's Function keys sheet (`62234:74174`) draws the title and the group headers but no unit-system row: the "Measurement System" label and its switch are coreui's own, which is why the ticket names them for localisation. Figma keeps the unit system in the More sheet's Preferences as "System of units"

### 🧪 Tests

- `core_keyboard_labels_test.dart`: the English constant equals the former literals; inside `CoreKeyboard` the strip shows the set's "View all" and group header, and the sheet it opens shows the set's title, measurement system label, the imperial face and then the metric face once the switch is tapped, and every group header, with none of the English left; a keyboard built without a set keeps the English on the strip and in the sheet; a sheet built on its own follows the set, and in a 320 dp sheet a long group header and a long measurement system label each end in an ellipsis inside the width, the label at least 8 dp short of the switch, and nothing overflows; `CoreValueEditorSheet` passes the set on from `show` and `showSingleValue`; a `CoreGeometryArea` table's entry sheet from `keyboardLabels`. `core_keyboard_a11y_test.dart`: with a French semantics set and a French label set, "View all" and the sheet meet the label guideline in both themes, the spoken labels of "View all" and of a sheet group header start with their visible words (WCAG 2.5.3), the sheet's title and measurement-system nodes read the set's words, and no node on the sheet reads "Function keys", "Measurement System", "Imperial", "Metric", "View all" or "… group". Keyboard, sheet, value editor and geometry area goldens are unchanged

## [0.104.0] - A slot for a strip note, in the warning style

### ✨ Features

- **CoreSuggestionArea.note**: the strip's own slot for a short warning — "12ft was not added." — in `textWarningStrong` at `bodyLargeRegular` (Body Large/Regular 16/24, as the ticket asks), up to two lines, the second ending in an ellipsis. While set it is what the strip shows, in place of the suggestions and the placeholder alike, so the app sets it on a refused key and clears it on the next one without touching its lists; before, the app had to put the note in `suggestionAreaPlaceholder`, in the placeholder's grey. At the default text size two lines fit inside the strip's minimum height, so a one-row strip does not move and the keyboard below stays put (at a larger text scale they are taller than it, as two chip rows are); a two-row strip folds to one row, as it does when its lists empty. Setting it folds an expanded row and reports that through `onExpandedChanged` the way a suggestion change does; clearing it brings the rows back collapsed. The note is a live region, so a screen reader hears the refusal. `null` or an empty string, the default, leaves the strip as it was. The text carries `CoreSuggestionArea.noteKey` (`calc_strip_note`) for Patrol (CA-1433)
- Showcase: the suggestion area screen gains "Strip note" and "Two-line note" switches, the one-line and two-line notes the ticket asks for

### 📐 Design notes

- The note uses `textWarningStrong` (orange 700 `#B03C00` light, orange 200 dark). It is the library token for Figma Text Color/Warning, the colour the ticket asks for. `textWarning` (orange 600) reaches only 4.2:1 on the light page background, under the 4.5:1 WCAG 1.4.3 asks of 16 px regular text; `textWarningStrong` reaches 5.8:1 light and over 7:1 dark

### 🧪 Tests

- The note shows in the warning colour at Body Large/Regular, two lines at most with an ellipsis, in place of the placeholder; it replaces the suggestions while set and they return when it is cleared; an empty note is no note; a two-line note leaves the strip at its 64 dp minimum height, and at twice the text size the strip grows with the taller note, inside the width; in two rows a note folds both rows to that height and they come back when it clears; setting it folds an expanded row and reports `false`, and clearing it brings the overflow control back. A11y: the note meets the contrast guideline in both themes and is a live region that reads the note. Light and dark goldens of the strip with a one-line note and with a two-line note ending in an ellipsis (412 × 64 each). The existing suggestion area goldens are unchanged

## [0.103.0] - The history panel's rule is a CoreDivider

### 🔧 Internal

- **CoreDisplayArea history panel**: the hairline between two previous-session cards is a `CoreDivider` in `lineDarkOutline`, where before it was a Material `Divider` set up by hand with a private thickness constant and a TODO. The rule sits centred in a `CoreSpacing.space4` slot, the 16 dp that `Divider` owned by default, so the cards are where they were and the stage goldens are unchanged; the TODO and the constant are gone. One thing no longer applies: an ambient `DividerThemeData.space` from the app used to size that slot, and now does not, as `CoreDivider` ignores divider themes by design (CA-1020)
- Showcase: unchanged. The display area screen's two previous sessions show the rule in the full-screen stage

### 🧪 Tests

- In the full-screen stage a `CoreDivider` in `lineDarkOutline` sits between each pair of session cards, one pixel tall and 7.5 dp from the card above and the card below, the cards found by their restore keys; `expandedPrevious` shows the last session alone with no rule. The restore group's `session`, `buildArea` and `revealPreviousSessions` helpers are hoisted to the file so both groups share them. The display area goldens, the three-stage and two-stage ones included, are unchanged

## [0.102.0] - A long name stays inside the row at phone width

### 🔧 Fixes

- **CoreDisplayArea label row**: a label longer than the row wraps onto a second line and ends in an ellipsis after that, where before it ran past the edge of the area; a label that fits is laid out as before. The typing dots sit beside the last line of a wrapped label, right after the label's longest line: the label is as wide as its longest line, and the dots keep the same height beside the last line that they have beside a one-line label, so every one-line label row is laid out as before (CA-1405)
- **CoreCalculatorChip**: inside a bounded width — the tape's `Wrap`, where a chip can be no wider than its row — a label longer than the space left ends in an ellipsis, so the chip stays inside the row and its value stays whole (`Pitch-rise per 12i… 6in/12in`): the value is the app's number, shorter than any row, and is the part that must be read. A chip without a label shortens its value instead. A screen reader still hears the whole text. In an unbounded width, such as a horizontal scroll view, nothing is shortened and the chip takes its full width as before; a line break in a label or value still breaks the line (CA-1405)
- Showcase: the calculator chip screen shows the two shortened chips in a 192 dp row, and the display area screen's Basic Geometry group gains a "Pitch-rise per 12in run" key, so the long name reaches the label row and the tape

### 📐 Design notes

- The app's S1b calculator page tests render at 800 dp; moving them to a phone's 390 dp is the app's side of CA-1405 and is not changed here

### 🧪 Tests

- Chip: in a 192 dp row a long name ends in an ellipsis, the chip fits the row and the value keeps its whole width; a chip without a name shortens its value; a short name keeps its full width; the screen reader hears the whole name; in a horizontal scroll view the chip takes its full width and the name is drawn whole; a value with a line break keeps both lines; a chip lays out under an `IntrinsicWidth` parent. Display area: at 390 dp with text at twice the size a long label wraps, stays inside the area, and the typing dots end before the row's edge and sit beside its last line, at the same height as beside a one-line label; a label too long for two lines ends in an ellipsis at the second. Light and dark goldens of the two shortened chips in a 192 dp row, and of a 390 dp display area at twice the text size with the long label and chip. The existing display area and chip goldens are unchanged

## [0.101.0] - A trailing slot on the empty tape row

### ✨ Features

- **CoreDisplayArea.emptyTapeTrailing**: a widget placed at the end of the row that shows `historyPlaceholder` while `chipsList` is empty — the calculator's System of units pill. The row makes room for it: the placeholder takes the width that is left between the close icon and the widget and wraps, so the two never overlap on a narrow phone, where an overlay let the text run under the pill. It leaves with the placeholder: not rendered once the tape has a chip, nor in `expandedPrevious` and `fullScreen`, where the close icon and its row are hidden. `null`, the default, leaves the row as it was. The close icon and the widget are centred on the first 48 dp of the row and stay at its top, and a widget taller than 48 dp starts at the row top: a placeholder that wraps past them, as it does beside a wide pill at the largest text size, grows the row downward and moves neither, so both stay inside the 228 dp collapsed area and can be tapped. A small `CoreButton` in the slot already meets the 48 dp tap target (CA-1375)
- Showcase: the display area screen puts an Imperial / Metric pill in the slot; it switches the keyboard's unit system and goes when the first chip lands

### 🧪 Tests

- The widget sits at the end edge of the placeholder row while the tape is empty, is left out once the tape has a chip and in the two stages that hide the close row, and comes back when the area collapses; at 390 dp a long placeholder wraps beside it and the widget keeps its own width at the end edge, with no overflow, and with text at twice the size it wraps beside a `CoreButton` pill the same way; the row without a widget is as before; a `CoreButton` pill in the slot meets the label and contrast guidelines in both themes and announces its own label and hint, and is centred on the close icon, while a widget taller than 48 dp starts at the row top with the close icon still centred on the first 48 dp; at 390 dp and 375 dp with text at 3.12 times the size, and at 320 dp at 3 times, the close icon and a `CoreButton` pill stay inside the collapsed area and take a tap; the stage is checked after each fling, so `fullScreen` is really reached; light and dark goldens of the empty state with the pill (412 × 228). The existing display area goldens are unchanged

## [0.100.0] - CoreSwitch disabled state and Show Hide look

### ✨ Features

- **CoreSwitch disabled state**: pass a null `onChanged` to disable the switch (it is now `ValueChanged<bool>?`; enabled switches do not change). A disabled switch ignores taps, Tab skips it, and it uses one set of colours for every type, as Figma draws it: `pageBackground` track with a `lineMid` border in both On and Off, `textDisable` label and an `iconGrayLight` thumb without a shadow. The thumb keeps the size and side of its own On or Off state, at the same gap from the edge as an enabled thumb: the border no longer pushes a disabled On thumb 1 dp to the right (CA-1342)
- **CoreSwitchType.showHide**: the Show Hide look of the share sheet, 72 x 32. Off is a `backgroundGrayLight` track with a `lineMid` border, "Hide" in `textDark` and an `iconGrayMid` thumb on the left, the Off thumb of the normal type. On is a `buttonSurface` track, "Show" in `textInverse` and a `textInverse` thumb on the right, like every On thumb: white in light mode, #101828 in dark mode. Both labels are Body Small Semibold and default to "Hide" and "Show"; the label always names the current state. The word sits against the 8 dp padding at the edge far from the thumb, as the storyboard draws it; the other types keep their centred label (CA-1342)
- **CoreSwitch semantics**: the switch reads as toggled or not and as enabled or disabled. The new optional `semanticLabel` is the name a screen reader reads first. The label, state, tap action and keyboard focus are one node. The default "Show" and "Hide" labels are English; pass localized labels in a localized app (CA-1342)

### 🔧 Fixes

- **CoreSwitch labels at large text**: a label that does not fit the track scales down instead of being cut, so the switch keeps its library size. Measured in Roboto, labels used to wrap and be cut from 1.3x text ("Show", "Private", "Unlock", "Imperial"), 1.5x ("Hide" needs 38.3 dp and its slot was 34.4 dp; "Public", "Metric") or 2.0x ("Lock") (CA-1342)
- **CoreSwitch focus ring**: the 2 dp `outlineFocus` ring now stands 2 dp clear of the track, as CoreButton's focus ring does. In light mode an On track (`iconDark`, or `buttonSurface` for Show Hide) is the same colour as `outlineFocus`, so the touching ring of 0.58.0 only made an On switch look thicker (CA-1342)

### 📐 Design notes

Show Hide is 32 high; the other labelled types stay 24 high. The Show Hide thumb is 14 in both states with 8 px padding, so it sits 9 dp from the left edge when Off (inside the 1 px border) and 8 dp from the right edge when On. Check the thumb padding against Figma node 57436:8960 when the design changes.

### 🧪 Tests

- Widget tests: Show Hide label, size and colours; disabled colours for every type in On and Off; the thumb side of a disabled switch; a tap on a disabled switch; Tab skips a disabled switch and draws no ring; the semantics of an enabled and a disabled switch, and that an enabled one is focusable. Goldens: Show Hide and a disabled grid of every look in On and Off (light and dark). Accessibility tests: a screen reader can toggle an enabled switch; a disabled one exposes no tap action. Large text: every labelled type, On and Off, keeps its label inside the track and on one line at its full width at 1.5x and 2.0x (15 of the 16 fail without the fix; normal "On" at 1.5x fits anyway). On thumb is `textInverse` for every type in light and dark. A disabled On thumb keeps the edge gap of an enabled one, for every type, compact and labelled. The Show Hide thumb sits at the Figma gaps. The Show Hide word sits against the far padding, enabled and disabled, On and Off, measured in Roboto (all 4 fail with the word centred). Focus: the ring is 2 dp clear of the track for normal and Show Hide, On and Off (fails without the gap). Goldens: Show Hide focused Off and On, light and dark; the normal focused goldens are redrawn with the gap

## [0.99.0] - CoreInlineErrorRow disabled action

### ✨ Features

- **CoreInlineErrorRow**: `isActionDisabled` gives the action its disabled look while the retry it starts is running, as the storyboard frame "Look-up, saved prices not read" says: the label stays, in `textDisable` and the same size and weight, with no spinner. A tap, Enter or Space calls nothing, Tab skips the action and no focus ring or pressed colour shows, and a screen reader reads it as a disabled button. The tap zone and the row do not change size or move. Only valid together with `actionLabel` (asserted) (CA-1411)
- Showcase: the Inline Error Row screen has a row that disables its action for two seconds after a tap, and the component doc lists the new property

### 🧪 Tests

- Disabled action: no `onAction` call on a tap by key or by label, `textDisable` in both themes with the size and weight kept, the row, zone and label unmoved, the message keeping its colour and live region, a disabled button with no tap action for a screen reader and an enabled one when not disabled, Tab, Enter and Space doing nothing and drawing no ring, no `buttonPress` colour on a press, the ring gone when an action becomes disabled while focused, `textLink` and the tap back after it is enabled again, and the assert without an action. A11y: the disabled action's 48 dp zone and label in both themes, asserted directly because Flutter's guidelines skip a disabled node. Goldens: the disabled action added to the light and dark variants images

## [0.94.0] - CoreInlineErrorRow

### ✨ Features

- **CoreInlineErrorRow**: a one-line error row. A `CoreIcons.error` icon at 16 dp in `iconRed` and the message in `bodySmallRegular` in `textError`, with 8 dp between them, as the storyboard draws it; the icon is centred on the message's first line, also when the message wraps and when the phone's text size is changed. The icon and message are one live region, so a screen reader announces the message when the row appears. An optional `actionLabel` with `onAction` adds a `textLink` action such as "Try again" in `bodyLargeSemiBold`, as the storyboard draws it, in its own button node, with a tap zone of at least 48 x 48 dp, 12 dp after the message; one without the other is rejected. The action is at most half the row wide and wraps beyond that. Tab reaches the action and Enter or Space calls `onAction`; focus draws a 3 dp `outlineFocus` stadium ring around the label, 12 dp wider at each side so it never moves the layout, and pressed turns the label `buttonPress`, as the library Text button does; a touch tap draws no ring. The label and the whole zone end at the row's end edge. The row cannot sit inside an intrinsic-size parent such as `IntrinsicHeight`. `actionKey` puts a `Key` on the action's tap zone so a test can find it (CA-1316)
- Showcase: an Inline Error Row screen in the example app, and a component doc

### 🧪 Tests

- Message and action styles and colours, the icon's size and `iconRed` colour in both themes, the 12 dp gap before the action, the 8 dp gap, the label ending at the row's edge in both directions and the last 2 dp of the zone tappable, no action unless given, one `onAction` call per tap on the action and none on the message, the 48 x 48 dp zone, wrapping with the icon centred on the first line, also at 1.3x and 2x text, a one-line message's icon on the line's centre, the two asserts, `actionKey` finding the action, a short label's 48 dp wide zone and a tap beside it, the row's height under a loose-height parent, no overflow at twice the text size, the message keeping at least half of a 320 dp row at twice the text size, and the icon on the start side in right-to-left; the message announced as a live region, with the unlabelled icon adding nothing to it, and the action as a separate button outside it. Keyboard: Tab then Enter, Tab then Space, the ring's size, colour and pixel and nothing moving, no ring on a touch tap, the pressed label colour and its release. A11y: tap target, label and text contrast guidelines in both themes. Goldens: light and dark, with every variant, and the focused action

## [0.93.0] - A function key announces its full name, and the group dots get their own tokens

### 🔧 Fixes

- **FunctionKeyTile**: a key with `KeyType.semanticLabel` is announced by it — the full name behind an abbreviated face, "Footing" for `Footng` — and a key without one, or with an empty one, by its face. The hint is `customHint` or nothing (the strip and the sheet pass no hint, so a function key on the keyboard announces its name alone). The face is left out of the node, so the name is announced once, not the name and then the face. The tile adds no words of its own: "function key" and "Tap to use … function" are gone, so nothing it announces is fixed English. Same on the strip and in the "View all" sheet (CA-1195 A)

### ✨ Features

- **AppColorsExtension.keyboardGroupGeometry / keyboardGroupShapes / keyboardGroupMaterials / keyboardGroupUnit / keyboardGroupTrigonometry**: one accent token per function-key group for the dot on the strip and in the "View all" sheet, from `CoreKeyboardColors` and `CoreDarkKeyboardColors`. Light: `orient800` `#015B7C` 7.21:1, `violet500` `#7A5AF8` 4.33:1, `orange500` `#EB5000` 3.54:1, `royalBlue500` `#2970FF` 4.14:1, `green500` `#009E69` 3.30:1 on the page background. Dark: `orient400` `#00AEE0` 6.87:1, `violet500` 3.93:1, `amber500` `#F79009` 7.56:1, `royalBlue500` 4.10:1, `emerald500` `#12B76A` 6.77:1. Every dot reaches 3:1 (WCAG 1.4.11) and no two match in either theme. The prototype's amber and green reach only 2.25:1 and 2.51:1 on the light sheet, so they take the nearest palette step that passes; its teal reaches 2.36:1 on the dark one, and `orient700`, the nearest step that passes, does so at 3.03:1 with no margin, so the dark Geometry dot takes `orient400`, the teal the dark keyboard already uses for its main key (CA-1195 B)
- Showcase: the colour screen gains a "Function-key group dots" section and the keyboard screen's groups use the new tokens

### 📐 Design notes

- `ControlAction.moreOptions` stays deprecated, not deleted (CA-1195 C): the app still carries its `case ControlAction.moreOptions:` arm until CA-1087 replaces its calculator bloc. The deletion is a breaking change and follows in its own release once that arm is gone

### 🧪 Tests

- Tile: a `semanticLabel` is exactly what the Semantics node announces, a key without one or with an empty one exactly its face, the hint is the caller's or absent, a screen reader tap presses the key once, and a named and a bare key meet the tap target and label guidelines in both themes; the same read on the strip and in the "View all" sheet. Tokens: the five values in each theme, 3:1 on the page background, five different colours per theme, `copyWith`, and `lerp` toward five other dots; the colour swatch goldens gain the five tokens and grow 100 px so the shadow row stays whole. Keyboard and value editor goldens are unchanged

## [0.92.0] - The keyboard's screen-reader strings come from the app (2/2: the keyboard, the sheet and the value editor)

### ✨ Features

- **CoreKeyboard**, **CoreFunctionKeyBottomSheet** and **CoreValueEditorSheet** (as `keyboardSemantics`, on both constructors and both `show` helpers) take a `CoreKeyboardSemantics` and hand it to every key, the drag handle, the "View all" button and its hint, the unit system switch, the group headers and their drag handles. With a set supplied, no screen-reader label or hint on the keyboard, the collapsed keyboard or the "View all" sheet is an English literal from coreui, except what is named here: the function-key tile's own words are CA-1195's (#259); the visible "Function keys", "… group" and "Measurement System" texts and the switch's "Imperial" / "Metric" faces are read as part of their nodes and are CA-1370's; the visible "View all" is seen and not read (CA-1198, 2/2)
- The "View all" button's own node carries the set's label and hint, where before they merged into the strip and the focused button announced its visible "View all"; the node keeps the button's enabled and focusable state
- **CoreSizesTableData.keyboardSemantics**: the entry sheet a `CoreGeometryArea` table opens hands it to the keyboard it embeds, so that path takes the app's set too
- `parenSemanticLabel` / `parenSemanticHint` and `reorderSemanticsLabelBuilder` stay as they were and, when set, win over the set's `controlLabel`, `controlHint` and `reorderHandle`. `CoreFunctionKeyBottomSheet.defaultReorderSemanticsLabel` is deprecated: it is `CoreKeyboardSemantics.english.reorderHandle`
- Showcase: the keyboard, value editor, geometry area, display area and suggestion area screens pass the showcase set to every keyboard and entry sheet they show

### 🧪 Tests

- Inside `CoreKeyboard` every digit, operator, unit (imperial and metric), control and result key, the drag handle, "View all" and its hint follow the set exactly; the sheet's switch, group header and drag handle, and those of a sheet built on its own, contain the set's label; a screen reader tap on "View all" opens the sheet; the paren label, the paren hint and the reorder builder win over the set; a keyboard built without a set keeps the English; `CoreValueEditorSheet` passes the set on from `show` and `showSingleValue`, and a `CoreGeometryArea` table's entry sheet from `keyboardSemantics`. A11y: every key kind (found by its own key) and "View all" meet the tap target and label guidelines in both themes with caller-supplied labels, and their nodes measure at least 48 dp; the drag handle announces the caller's label (its 12 dp height is older code; CA-1361 gives it a 48 dp tap area). Keyboard and value editor goldens are unchanged

## [0.91.0] - The keyboard's screen-reader strings come from the app (1/2: the object and the keys)

### ✨ Features

- **CoreKeyboardSemantics**: one object for every string a screen reader announces on the keyboard — a builder per key kind (digit, operator, unit, control label and hint, result label from the key's face) and the strings of the result hint, the drag handle, the "View all" button and its hint, the unit system switch, the group headers and their drag handles. Each key widget (`CoreDigitInput`, `CoreOperatorButton`, `CoreUnitButton`, `CoreControlButton`, `CoreResultButton`) and `CoreNumberKeypad` take it as `semantics`; `CoreKeyboard`, its "View all" sheet and `CoreValueEditorSheet` take it in 0.92.0 (CA-1198, 1/2)
- The parameter is optional and defaults to `CoreKeyboardSemantics.english`, the strings the keys announced before, so no caller breaks. That default is an exception to the 0.15.0 rule that a user-facing string reaches the screen only through the app's localisation, which CA-1198 allows: the English lives in one constant that an app replaces with its localisation in one place, at the cost that a call site which forgets the set stays English with no warning. A per-key `semanticLabel` / `semanticHint` on `CoreControlButton` stays as it was and, when set, wins over the object's `controlLabel` / `controlHint`
- Showcase: the number keypad screen passes a showcase set

### 🔧 Fixes

- **A key's visible face is left out of its semantics node**: each key drew its face (`7`, `Feet`, `( )`, `=`) with a plain `Text`, which Flutter merged into the key's node, so a screen reader read the supplied label and then the English face ("Pieds, Feet"). The face is now excluded and the node carries the supplied label alone (CA-1198, 1/2)

### 🧪 Tests

- Each key kind announces exactly the caller-supplied label, the English face not read, and the hint where it has one, when built alone; a per-key label or hint on a control key wins over the set; a result key with a caller-supplied face gets no hint; the English constant equals the former literals, every `ControlAction` included; `CoreNumberKeypad` passes the set to its digit and backspace keys. Keyboard goldens are unchanged

## [0.89.0] - CoreQuickSheet fixed height

### ✨ Features

- **CoreQuickSheet**: `isFixedHeight` (default `false`) keeps the sheet at one height, so it no longer grows or shrinks when its content changes and the controls at the top stay under the thumb. The child gets the full height below the drag handle, so a caller can wrap one part in `Expanded` to fill the spare height and keep a footer at the bottom. Content that does not fit scrolls only if that `Expanded` part is a scroll view, such as a `ListView`. `fixedHeightRatio` lets the caller set that height as a share of the screen (for example 0.64, as in CUJ 7); it defaults to 0.9, and values above 0.9 are capped at 0.9, so the 90% limit is kept, and with the option off the sheet sizes to its content exactly as before (CA-1343)
- Showcase: a Fixed Height Sheet demo in the quick sheet screen, at 64% with `useSafeArea: true` so the footer stays above the home bar

### 🧪 Tests

- Widget tests: height is 90% of the screen by default and the caller's ratio when one is passed (also with a bottom inset), a ratio above 90% is capped, a ratio without the option or of 0 is an error, height unchanged when the content changes, filling part and footer, a child that does not fill still gets all the height below the handle, long content scrolls, default still wraps its content
- Goldens: fixed height with short content (filled, footer at the bottom), with long content, and at a 64% ratio, on a 400 x 800 dp view

## [0.88.0] - CoreUnderlineTextField text that wraps to several lines

### ✨ Features

- **CoreUnderlineTextField.maxLines**: lets the value wrap. The field grows with its text up to `maxLines` lines, then the text scrolls inside it, and the return key adds a new line. The underline sits 8px under the last line (4px with `labelTrailing` at the regular or compact size, as on one line), as the Figma Line Multi-line variants draw it. As on one line, the screen reader node is at least 48px tall while the row is drawn as tall as its lines. The default, 1, is unchanged (CA-1347)
- The error row and the hint row the ticket asks for were already part of the field (`errorText`, `helperText`), so they are only covered with new multi-line tests and goldens
- **No Material needed**: the field brings its own transparent `Material`, so outside a `Scaffold` or `Material` it no longer throws "No Material widget found" and its label, prefix, unit, helper line and error draw as they do under a `Scaffold` (one line or several)
- **Height questions**: a multi-line field gives the same height to intrinsic and dry layout as to normal layout, so inside `IntrinsicHeight` a field with one line of text is 53px, as on one line (was 77px), and `getDryLayout` no longer throws
- Docs: `compact` now says it draws the same as `regular` (since 0.55.0); the class, `size` and enum docs still said its underline sat 2px closer
- Showcase: a "Several lines" section in the Underline Text Field screen, and the component doc describes `maxLines`

### 🧪 Tests

- Widget tests for wrapping, the 8px gap under the last line, the stop at `maxLines` with scrolling, the new line on return, the error replacing the hint, the drawn height matching one line, and the unchanged default (53px, 8px gap)
- Accessibility tests: a multi-line field on one line has a 48px node, at every size, with and without a label (padded, since the tap target guideline skips a node at the screen edge)
- Widget tests: every size, one line and four, builds and takes text with no Material above it, and its label, prefix, unit, helper line and error have the same style as under a `Scaffold`: not monospace, no double underline (fails without the fix)
- Widget tests: in `IntrinsicHeight`, `maxLines` 1 and 4 with one line of text are both 53px; dry layout matches layout (fails without the fix)
- Goldens for short text, long text, hint and error on a multi-line field; focused at the regular and large size; disabled at every size; in light and dark

## [0.87.0] - CoreKeyboard drag handle: press feedback is visible

### 🔧 Fixes

- **CoreKeyboard drag handle**: pressing or focusing the handle showed nothing. Its `InkWell` drew them on a `Material` behind the keyboard, and the keyboard's `pageBackground` was painted over them. The `InkWell` now has its own transparent `Material`, so the theme's highlight, splash and keyboard-focus overlay show over the handle row in light and dark. Tap, drag and the handle's label are unchanged (CA-1389)

### 🧪 Tests

- Pressing the handle paints ink on a layer inside the keyboard background, not behind it (fails on the old code). New goldens for the handle pressed and focused (Tab), light and dark

## [0.82.0] - CoreCheckRowItem.checkRow, disabled rows and a keyboard focus ring

### ✨ Features

- **CoreCheckRowItem.checkRow**: a second look for the row, the Figma List item "Check row" (62505:74872) for lists such as the CUJ 8 "Send to" sheet: 40 dp avatar (`backgroundBlueLight`, two initials such as "JS" in `bodyLargeSemiBold` `textLink`, as the storyboard's Send to list draws them; new `CoreCheckRowItem.initialsFor`), name `bodyLargeMedium` `textHeadline`, second line `bodyMediumRegular` `textBody`, 12 dp above and below, 20 dp at the sides, 12 dp gaps, `iconDark` tick, no fill when selected, and a 1 dp `lineLight` divider inset 20 dp on the bottom edge that adds no height. `showDivider: false` drops it on the last row; only this constructor takes `showDivider`, so a Dropdown cell cannot get one. The default `CoreCheckRowItem(...)` keeps the library Dropdown cell look of 0.46.0 (CA-1318), so current callers do not change. A screen reader reads the Check row's name and second line ("Judy Smith, Homeowner · judy.smith@gmail.com"), so two people with the same name sound different; `semanticLabel` still overrides it (CA-1344)
- **CoreCheckRowItem.enabled** (both looks, default `true`): `false` ignores taps, Tab skips the row, a screen reader reads it as disabled, and the name, second line and default initial use `textDisable`. A custom `leading` or `avatarTextColor` is not dimmed; the box keeps its look (CA-1344)

### 🔧 Fixes

- **CoreCheckRowItem keyboard focus**: Tab used to show Material's grey focus overlay, which is not a library colour. Both looks now draw the 2 dp `outlineFocus` ring other coreui parts use, just inside the row and following its radius, for keyboard focus only; a touch after Tab clears it. Enter or Space toggles the row

### 📐 Design notes

The Check row's pressed fill is `backgroundGrayMid`, Background/Grey Mid as the library draws it (node 66801:224029). Neither library part draws a focused state.

### 🧪 Tests

- Unit tests: `initialsFor` for two words, three words, one word, extra spaces and a blank name
- Widget tests: the Check row shows two initials and the Dropdown cell one; the Check row's styles, sizes (64 dp, 68 dp with a second line), tick colours, divider, no selected fill; press fill read as pixels on the page and inside a coloured parent; the screen reader label (name and second line in the Check row, name only in the Dropdown cell, `semanticLabel` wins); for both looks two taps toggle twice, a disabled row ignores two taps and dims its text, reads as disabled, Tab draws the ring with no grey, Enter toggles, a touch after Tab clears the ring, Tab skips a disabled row; at least 48 dp high for each look, also with a small leading widget; the initial stays inside the 40 dp avatar at 200% text
- Accessibility tests: the Check row (selected and not, padded off the screen edge) meets the tap target and contrast guidelines in both themes. A disabled row has no test here: Flutter's tap target and contrast guidelines skip disabled nodes, so it could not fail; the widget tests check its `textDisable` colour
- Goldens (light and dark): Check row default, a second line that wraps at 360 dp ("Homeowner · judy.smith@gmail.com", 88 dp), selected, disabled, disabled selected, last row, Dropdown cell disabled and disabled selected; Check row pressed; Check row and Dropdown cell focused

## [0.81.0] - Receipt toast View: press and focus looks

### 🔧 Fixes

- **Toast.receipt** second action (`View`): it had no `Material` of its own, so it threw "No Material widget found" on a parent without one, and it showed no press look and only Material's grey focus tint over the whole 48 dp box. It now has its own `Material`, and like the alert's text button its label turns `buttonPress` while pressed and Tab focus draws the 3 px `outlineFocus` ring around the label (CA-1321)
- **Toast text button focus ring**: the ring is a `StadiumBorder`, not a 40 px spacing value used as a radius. It looks the same (CA-1321)
- **Toast text with no Material**: a `Toast` placed with no `Material` above it (a `MaterialApp` without a `Scaffold`, for example) drew its title, description and receipt text in monospace with a yellow double underline. The toast's row now has its own transparent `Material`, so every toast type draws its text as it does under a `Scaffold`. `CoreToast` was not affected: its overlay already wraps the toast in a `Material` (CA-1321)

### 🧪 Tests

- View turns Button Press while pressed and fires once over two presses; Tab rings its label and Enter takes it; it works in a coloured parent with no `Material`; with the short label and a long one its ring stays clear of Undo and of the message text, and the alert View ring stays clear of the close x. New goldens: receipt View pressed and focused, light and dark; the alert View focused goldens are redrawn for the stadium ring
- Every toast type (error with a title, warning, info with a title, success, receipt with Undo, acknowledgement) with no `Material` above it: each text has the same style as under a `Scaffold`, not monospace and no double underline. All 6 fail without the fix

## [0.80.0] - Alert text button

### ✨ Features

- **Toast alerts**: `Toast.error`, `warning`, `info` and `success` take an optional `actionLabel` with `onAction`: a text button in `textLink` beside the close x, such as `View`, with a 48 x 48 target. The label is at most 120 dp wide and ends in an ellipsis on one line, so a long or translated label keeps the message and the x in the alert. Taking it fires `onAction`, then `onClose`. It never pops a route, so a `View` that opens a page leaves that page on screen; only the x pops the route when there is no `onClose`, so pass `onClose` to remove an alert that has an action. On a titled alert the text button sits on the first title line with the x. An assert keeps `actionLabel` and `onAction` together. Like the library Text button, a pressed label turns `buttonPress` and Tab focus draws a 3 px `outlineFocus` ring 12 px beside and 5 px above and below the label. The button has its own `Material`, so it works on a coloured parent or with none (CA-1321)

### 🧪 Tests

- Alerts: no text button without `actionLabel`, a long `View` label (34 characters at 100% text, 16 at 200%) in a 360 dp screen ends in an ellipsis at 120 dp with no overflow, the message keeps its width and the x stays inside the alert, `onAction` then `onClose`, a `View` with no `onClose` that opens a page leaves the page on screen, without `onClose` `View` fires on every tap and the alert stays, on a titled alert `View` centred on the first title line, the text button's 48 px target, the pressed colour on two presses with one action, Tab focus with the ring's place and Enter to take it, and a coloured parent with no `Material`. A11y: the text button's target and label in both themes. Goldens: the toast sheet (light and dark) shows `View` on two error alerts; new, `View` pressed and focused in light and dark

## [0.73.0] - Alert body text uses textDark

### 🔧 Fixes

- **Toast alert body**: the body of a titled error, success, warning or info alert now uses `textDark`, not `textBody`, so it can be read in the sun. The title and the small alert already used `textDark`. The icon keeps its kind colour. The receipt keeps `textLink` and the acknowledgement does not change. Apps that show a titled alert will see darker body text in the light theme and brighter body text in the dark theme

### 🧪 Tests

- On all four alert kinds, in light and dark, the title and body of a titled alert and the body of a small alert use `textDark`. Goldens changed for the body text: `toast_component` and `core_preference_option_sheet_info`, light and dark

## [0.66.0] - CoreChip close button: 48 dp target, keyboard focus, own label

### 🔧 Fixes

- **CoreChip close (×)**: the × was a bare 20 dp `GestureDetector`, so it had a 20 x 20 tap area and Tab could not reach it. It now has a 48 x 48 tap target at the chip's end, which overlaps the end of the text so the chip keeps its look. A chip with a × is at least 48 dp high, so a small chip with a × (42 dp before) sits centred in 48 dp. Tab moves from the chip to the ×. Pressed, the chip shows its pressed look. Focused, a 2 dp `outlineFocus` ring is drawn around the × and the chip border stays at rest, so Tab on the chip and Tab on the × look different (CA-1322)
- **Breaking for tests**: the `close_icon` key moved from the × icon to the × button's `InkWell`. A test that finds `close_icon` and expects a `CoreIconWidget` now finds an `InkWell`; tapping it still removes the chip (CA-1322)
- **CoreChip.removeSemanticsLabel**: new. Overrides the × button's screen-reader label, which was always the English "Remove" and the chip's text. Pass a localised string (CA-1322)

### 🧪 Tests

- The × target is at least 48 x 48 on every chip size, covers the icon and stays inside the chip; Tab on the chip draws no × ring; a second Tab rings the × and puts the chip border back at rest; Enter or Space on the focused × removes the chip once; pressing the × shows the pressed look; `removeSemanticsLabel` replaces the English label; a tap on the start of the label selects the chip and does not fire `onRemove`. New goldens for the × focused and pressed, and for one Tab on a chip with a × (the chip ringed, not the ×), light and dark

## [0.58.0] - CoreTabs press and focus looks, CoreSwitch keyboard focus

### ✨ Features

- **CoreTabs press**: a pressed tab fills its 40 px face with `backgroundGrayMid`, the library Press state. The selected tab keeps its indicator while pressed. Flutter's tint over the whole 48 px tap area and the 4 px gap is gone. The tabs carry their own transparent `Material`, so the fill also shows inside a coloured `Container` (CA-1320)
- **CoreTabs focus**: Tab focus draws a 2 px `outlineFocus` ring on the tab face. A touch tap draws no ring and clears one left by Tab, and the tab keeps its size. `CoreTabs.tabKey(index)` finds a tab's face in tests (CA-1320)
- **CoreSwitch keyboard**: Tab now reaches the switch, and Enter or Space toggles it. Keyboard focus draws a 2 px `outlineFocus` ring just outside the track, so the switch keeps its size. A touch tap draws no ring. The library draws no press look for the switch, so there is none (CA-1320)

### 🧪 Tests

- Tabs: inside a coloured parent, a pressed tab fills only its 40 px face and clears on release; a pressed selected tab keeps its indicator; Tab draws the ring on each tab in turn without moving it; a touch tap draws no ring; a touch tap after Tab clears the ring. Switch: Tab then Enter, Space and Enter toggles three times; Tab draws the ring outside the track without moving it; two touch taps toggle twice and draw no ring. The tests read real pixels through a new `pixelAt` test helper, which returns the 32-bit ARGB value to compare with a theme colour's `toARGB32()`; the coloured parent is `backgroundOrangeLight`. Goldens, light and dark: tabs pressed, focused and focused selected; switch focused

## [0.56.0] - CoreSheetHeader

### ✨ Features

- **CoreSheetHeader**: the library Sheet Header (Figma set `66335:151191`) at the top of a bottom sheet. Back=On, for a later step: a back arrow, a title and an optional subtitle; tapping the arrow calls `onBack`, and the header pops nothing itself. Back=Off, for the first step: leave out `onBack`, and there is no arrow. `style: CoreSheetHeaderStyle.metaLine` is the Logs look, with a meta line under the title. `showBottomLine` draws a 1 dp `lineLight` line under the header for content that scrolls. The title is `titleMediumSemiBold` in `textHeadline`, marked as a heading, and takes focus when the step opens. The subtitle is `textBody`: Body Medium with a back arrow, Body Small on the first step and for the meta line. Each line is cut with an ellipsis. The arrow is 24 dp in `textLink`, centred on the title line, with a 48 × 48 dp tap area. The text has 4 dp above it and 8 dp under it; it starts at 48 dp with the arrow, 20 dp without, 16 dp for the meta line (CA-1238)
- **CoreSheetHeaderStyle**: `standard` and `metaLine` (CA-1238)
- Showcase: a Sheet Header screen in the example app, with the header also opened inside a `CoreQuickSheet`, and a component doc

### 🧪 Tests

- The arrow's tap, its 48 × 48 dp tap area, its 24 dp size and its place on the title line; the title offset and 20 dp right inset; the height with and without a subtitle; Back=Off without an arrow, its 20 dp inset and small subtitle; the meta line's 16 dp sides; the bottom line only when asked; focus on the title when the step opens; a back arrow without a label is rejected; the one-line ellipsis; colours in both themes and text styles. A11y: tap target, label and text contrast guidelines in both themes, the arrow announced as a labelled button and the title as a heading. Goldens: light and dark, with every variant

## [0.55.0] - Off-grid gaps move to the 4px spacing steps

### 🔧 Fixes

- **CoreUnderlineTextField**: every gap is a 4px step, as design decided for the whole library. 0.54.0 (CA-1323) already moved most gaps; this moves the rest. The label badge sits 4px after the label (was 5). The caret is 16px tall on regular and compact (was 17); it stays 2px wide, a line width. Compact's underline sits 8px under the value (was 6), so compact draws the same as regular, 53 high (was 51). The side inset and prefix gap stay 0, as 0.54.0 set them (CA-1238)
- **CoreStatusBadge**: the side padding is 11 dp inside the 1 dp outline (was 10), so the outline and the padding make the 12 dp Figma draws from the outer edge to the text. The neutral badge keeps 11 dp. The warning badge is 2 dp wider (CA-1238)

### 📐 Design notes

- Design decided on 2026-10-25 to keep the library on the 4px grid: no off-grid spacing tokens. The local constants that waited on CA-1238 are gone; each user takes the nearest 4px step

### 🧪 Tests

- Underline field caret height, label badge gap and compact height and underline gap; status badge width. Goldens: every underline field golden (light and dark) and the status badge (light and dark)

## [0.54.0] - Text fields and calculator keyboard match the design library

### 🔧 Fixes

- **CoreUnderlineTextField spacing**: regular puts the value 4 px under the label (was 3) and the underline 8 px under the value (was 10), with a 4 px gap before the unit (was 5); a regular field is 53 high (was 54). Large uses 4 px and 8 px (were 6 and 6) and stays 66 high. The side inset and the prefix gap are 0 for every size (were 2), so the label, value and helper line start flush with the field. Compact is still regular with the underline 2 px closer: 4 / 6 / 4 px, 51 high (was 52) (CA-1323)
- **CoreTextField**: the floating label is Body Small Regular in `textDark` (was Body Large Semibold in `outlineFocus`), and the focus border is `outlineHover` (light `#003A54`, was `textDark`). With an error the floating label is `textError`, as the library Error state draws it. The helper icon and text sit on one row; the icon was above the text (CA-1323)
- **SingleItemSelector focus**: Tab focus still shows the field's own focused look, which is now an `outlineHover` border and a `textDark` label (was Text Dark border, Outline Focus label, from 0.45.0). `CoreTextField.showsFocus` draws the same look (CA-1323)
- **CoreKeyboard keys**: unit keys have 20 px corners (were 12). Number keys are Title Large Medium (were Regular); a `textStyle` passed to `CoreDigitInput` still wins. A pressed key keeps its shape and only shows the flash; unit keys no longer turn into a pill and the other keys no longer change to 16 px corners. Keys stay 56 high (CA-1323)

### 📐 Design notes

The Figma Line field draws 12 px above the label. That space belongs to the form, as the component doc says, so the field does not add it.

### 🧪 Tests

- Underline field offsets, heights, insets and gaps for each size; text field floating label style, its contrast on the fill in both themes, its error colour, the helper icon and text on one row, and focus border; unit key radius at rest and pressed, number key weight, and a pressed number key keeping its shape. Goldens: underline field (light and dark), value editor sheet, text field, keyboard and the keyboard button grid

## [0.53.0] - Suggestion strip chips match the design library

### 🔧 Fixes

- **CoreChipSize.large** (the suggestion strip chips): the library Suggestion Strip Chip. 48 high with its 1 px border (was 46), 16 px at each side, also after a close icon (was 12 on the left, 20 on the right) and no shadow (was `CoreShadows.small`). The label is Body Medium Regular in `textDark` (was Medium in `textBody`), 8 px before the value (was 4), and the whole value is heavy, not only the unit. Small, medium and mini chips keep their size padding (CA-1322)
- **CoreChip side padding**: medium and mini chips had 12 px before the text and 20 px after it, because the label row added 8 px at its end on top of the padding. That 8 px is now only the gap before a close icon, so every size has the same space at both ends (CA-1322)
- **Bind suggestion chip**: the dashed outline is 1.5 px at rest (was 1), `CoreChipTheme.dashedStrokeWidth`; focused it still thickens to 2. Its label, value and unit are `outlineFocus` (were `textDark`), as the library Bind chip draws them. The outlines of Deterministic (2 px `lineHighlight`) and the other kinds (1 px `lineMid`) already matched (CA-1322)

### 💥 Breaking changes

- Visual only: a large chip is 48 high (was 46), loses its shadow and changes its label and value styles, so any golden that shows a suggestion strip chip changes. `CoreChipTheme` is internal (not exported from `ripplearc_coreui.dart`), so its new signatures, `labelGap` / `dashedStrokeWidth` and the removed `shadow()` affect no consumer. `CoreChip.surfaceKey` is new, for test finders (CA-1322)

### 🧪 Tests

- Large chip: 48 high, the label and value insets and gap, 16 px at both ends with a close icon, the dashed chip's `outlineFocus` text, no shadow, and the label and value styles in both themes. The dashed outline's resting stroke. Every size has the same space at both ends of its text, left to right and right to left. Goldens: the chip component and outline sheets (light and dark), and every suggestion area golden. The outline and two-rows goldens grow a little to fit the wider and taller chips, and their mini and medium chips lose the extra 8 px after the text

## [0.52.0] - Date filter chip keeps focus after a clear

### 🔧 Fixes

- **CoreDateFilterChip**: after the x clears the filter, focus moves to the inactive chip instead of being lost with the active pill. It moves whenever the caller rebuilds without a range after the ×, however late, not only in the same frame, unless another control has focus by then, so a later "Reset all" keeps its focus (CA-1322)
- **CoreFilterChip**: takes an optional `focusNode`, so a parent can move focus to it (CA-1322)

### 🧪 Tests

- Date chip: a tap on the x focuses the inactive chip once the caller rebuilds without a range; when the caller keeps the range, a later "Reset all" keeps its focus; Tab, Tab and Enter on the x also lands focus on the inactive chip. Filter chip: focus through `focusNode`

## [0.51.0] - Active date filter chip matches the design library

### 🔧 Fixes

- **CoreDateFilterChip, in use**: the library Chips Type=Tags With Remove. A 32 high `chipGrey` pill, radius 20, 12 px at the sides, the range in Body Medium Regular `textDark` (was SemiBold) and a 20 px circled x in `iconGrayMid`, 8 px after the dates (the x's 48 px target overlaps the range by 6 px). The range and the x are separate 48 high targets. Tapping the range reopens the date sheet; only the x (`CoreDateFilterChip.clearButtonKey`) fires `onClear`. Before, a tap anywhere on the pill cleared the filter. Holding the range or the x shows the library Press look (`pageBackground` fill, 1 px `lineDarkOutline` border). Tab focus on the range draws the pill border in `outlineFocus` at 2 px; Tab focus on the x draws a 2 px `outlineFocus` ring around the x inside the pill (`CoreDateFilterChip.clearFocusRingKey`) and leaves the pill border at rest, so the two stops look different. Nothing is drawn outside the pill, and the chip brings its own `Material`, so it draws the same on any parent. The dates keep Figma's 6 px above and below them inside the pill, so at 200% text the pill grows around them instead of the dates spilling out of a 32 px pill (CA-1322)
- **CoreDateFilterChip, right to left**: in a right-to-left app the × sits at the start of the pill and the dates after it (CA-1322)

### 💥 Breaking changes

- Tapping the active pill no longer clears the filter; it reopens the date sheet. To clear, tap `CoreDateFilterChip.clearButtonKey`. Callers and tests that tap the pill to clear must change (CA-1322)

### ✨ Features

- **CoreDateFilterChip**: `rangeSemanticHint` (default `'Opens the date range sheet'`) is read after the range by screen readers (CA-1322)
- **CoreDateFilterChip**: `pillKey`, for widget-test finders (CA-1322)

### 📐 Design notes

`CoreInputChip` is not changed, so email tokens keep their look; the date chip no longer uses it.

### 🧪 Tests

- Date chip: a tap on the pill opens the sheet and does not clear, a tap on the x clears, and both targets are 48 high. In a right-to-left app the x is at the start. Tab focus on the range marks the pill only, then on the x marks the x ring only; the press look; no `Material` above the pill; the x fires `onClear` on each of two taps; the dates stay inside the pill at 200% text. A11y: the range and the x announce as separate labelled buttons; Tab, Tab, Enter clears. Goldens: the date chip in light and dark and, new, range focused, x focused, pressed, on a white parent, and at 200% text

## [0.50.0] - Filter chip matches the design library

### 🔧 Fixes

- **CoreFilterChip**: the library Filter chip. A 32 high pill on `pageBackground` with a 1 px `lineDarkOutline` border, radius 20 and 12 px at the sides (was a grey `backgroundGrayMid` box, 48 high, radius 12). The arrow is the Figma 10 dp wide drop-down in `textDark`: a 24 dp glyph (was 16 dp in `iconDark`). The 48 x 48 touch area stays. The inactive `CoreDateFilterChip` uses it, so it changes too. A focused chip draws its pill border in `outlineFocus` at 2 px, with no tint over the touch area. The chip brings its own `Material`, so it draws the same on any parent. Pressed, the pill fills `backgroundGrayMid`, as the library List control chip does; the library draws no Press state for the Filter chip. The pill height is a minimum, so at 200% text the pill grows and the label is not cut (CA-1322)
- **Docs**: `core_filter_chip.md` describes the chip, its sizes and its pressed, focused and large-text looks (CA-1322)

### 🧪 Tests

- Filter chip: the 32 high pill inside a 48 high touch area; Tab focus changes the pill border and keeps its size; the chip works with no `Material` above it; Tab then Enter opens it; the press fill on two presses in a row; a 200% label fits in the pill. Goldens: the filter chip states and, new, the filter chip in dark, focused in light and dark, pressed in light and dark, at 200% text, and on a coloured parent; the date chip in light and dark

## [0.49.0] - Toast and alerts match the design library

### 🔧 Fixes

- **Toast.acknowledgement**: 48 high, like the library Toast (was 50). The tick and `CoreShadows.floating` do not change (CA-1321)
- **Toast alerts without a title**: the library's Small alert. The surface is drawn 40 high (was about 70) with 12 px at the sides, and the text is Body Medium Medium (14 px, was 16). The close x keeps a 48 x 48 target (CA-1321)
- **Toast close control**: a plain `CoreIcons.cross` in `iconDark`, labelled `closeLabel` for screen readers. The word `Close` and the circled x are gone. Without `onClose` the x pops the current route, as before. The x takes keyboard focus (Tab, then Enter or Space). Pressed, it turns `buttonPress`; focused, it draws a 2 px `outlineFocus` circle around the icon, with no tint over the 48 x 48 target. With a title, the text keeps the Large alert styles, and the icon and the x sit on the first title line, as the Large alert draws them (CA-1321)

### 📐 Design notes

The library toast shadow has no token yet, so the acknowledgement keeps `CoreShadows.floating`. The light 'Saved to history' card (the receipt) is not changed here.

### 🧪 Tests

- Acknowledgement height. Alerts: the plain x and its label, on a titled alert the x centred on the first title line, a tap at the corner of the x's target, the pressed colour on two presses in a row, Tab focus with its ring and Enter to close, a coloured parent with no `Material`, the 40 px surface with a 48 px target, and the text styles with and without a title. `CoreToast` tests find the close button by key. Goldens: the toast sheet in light and, new, dark, without the debug banner; new, the pressed and the focused x in light and dark; the preference sheet's info card (light and dark) shows the plain x on its title line

## [0.48.0] - App bar, tabs, segmented button and switch match the design library

### 🔧 Fixes

- **CoreAppBar title**: a `titleText` next to a `leading` widget, or with `implyLeading: true`, is Title Large Semibold (20 px), as the Figma "Back with Headline" bar draws it. Otherwise it stays Title Medium Semibold (18 px), as on the landing page bar. That bar is 48 high in total: pass `height: CoreSpacing.space12` and no vertical padding (CA-1320)
- **CoreTabs**: Flutter's 16 px label padding is gone, so a tab is its own 12 px side padding around the label ('Tab 1' is 60 px wide, was 91). Each tab has a 4 px gap after it, also the last one, so the bottom line runs 4 px past the last tab. The indicator is sized to the tab so it stops short of the gap, has square ends (it had Material 3's round top corners) and sits inside the bottom of the 40 px tab. Each tab is drawn 40 px high at the bottom of a 48 px tap area (the tab row was 44 px), so screens with tabs move down 4 px. The bottom line is `lineDarkOutline` (light `#98A2B3`); it was Flutter's default `#CAC4D0` (CA-1320)
- **CoreSelectButton**: track padding and the gap between segments are 4 px (were 8), segment padding 16 px at the sides (was 20 x 8). The track is drawn 40 high (was 52) and a segment at least 32 with its label centred, whatever the text line height, inside a 48 high component: each segment is a tap target at least 48 x 48, including the 4 px above and below the track. A pressed segment fills `backgroundGrayMid` (the library Press state) and Tab focus draws a 2 px `outlineFocus` border inside the segment (7.2:1 on the light track, 13.9:1 on the dark one; `lineHighlight` was 1.4:1); there is no tint over the touch area. `CoreSelectButton.tapTargetKey` finds a segment's target in tests (CA-1320)
- **CoreSelectButton docs**: `core_select_button.md` gives the new track, padding and gaps, the pressed and focused looks and the 48 x 48 tap targets (it still described the old 8 px padding) (CA-1320)
- **CoreSwitch off knob**: the knob has its own colour, separate from the border. Normal is `iconGrayMid` (light `#667085`, dark `#98A2B3`), the same as its border, as design decided: a lighter knob was under 3:1 on the track and looked disabled. Lock is `statusError` (light `#F04438`, was the `#D92D20` border red). Imperial and the borders do not change (CA-1320)

### 📐 Design notes

The centred-title app bar has no Figma library type; ask design before using it on a new screen. A segment is drawn 32 px high, as the Figma library draws it, with the extra tap space around it in code, as the library asks for parts under 48 px.

### 🧪 Tests

- App bar: title style with and without a leading widget and with `implyLeading`, the 48 px back bar, and an a11y check that its back button keeps a 48 x 48 target in both themes. Tabs: divider colour, label padding, the gap between tabs, a square-ended indicator exactly as wide as the tab, and a 48 px tap area around the 40 px tab (a tap 1 px inside its top edge selects the tab). Segmented button: track and segment height and the gap, a 32 px segment with a taller text line, a 48 x 48 target for every segment in the scroll view, a tap just above the track, the press fill and the Tab focus border. Switch: off knob and border colour for each type. Goldens: the back-with-title app bar (light and dark), tabs, segmented button (and, new, focused and pressed) and switch (light and dark)

## [0.47.0] - CorePreferencesSheet rows match the library Setting List

### 🐛 Fixes

- **CorePreferencesSheet** rows: 12 dp padding on every side (was 16 dp at the sides), a 1 px Line Light line at the bottom of each row, and the label in Text Dark (was Text Headline). A text value is Body Medium Semibold (was Body Large Semibold). A read-only value (`isMuted`) is Text Body (was Text Disable, which made a read-only setting look disabled). A row is 48 dp high with its bottom line inside it (was 49) and 12 dp between the label and the value (was 8). The press and focus looks now show: the ink sits above the grey row fill, which used to cover it, and a pressed row fills Background Blue Light, the library Pressed state. The switch row's pill matches the library Switch row: Body Small Regular text (was Body Medium Semibold), a 14 dp dot (was 8) 4 dp inside the border and 4 dp before the text (were 12 and 8), and 24 dp high (was 26), so a pill row is 48 dp like the others (was 50). The pill grows with large text (CA-1318)
- **CorePreferenceRow.isDisabled**: the library Value row Disabled state. The label and the value are Text Disable and the row ignores taps (CA-1318)

### 📐 Design notes

The row fill stays Background Grey Mid. Figma uses Background Grey Light, but in code that token is the same as the page colour, so the row would not show. The option sheet already matched and is unchanged.

### 🧪 Tests

- Row height 48 with the bottom line, the 12 dp label-to-value gap, the ink inside the fill with a Blue Light highlight, label colour, a disabled row in Text Disable and inert; text value style, the read-only colour and the pill text style; the pill dot, gaps and height, a pill row 48 dp high, the pill growing with 2.0 text. The tests find the pill, its dot and the ink layer by key (`PreferenceValueView.pillKey`, `dotKey`, `PreferenceRowTile.inkLayerKey`). Goldens regenerated, light and dark, now with a disabled row; new, a pressed row in light and dark

## [0.46.0] - CoreCheckRowItem matches the library Dropdown cell

### 🐛 Fixes

- **CoreCheckRowItem**: rows are 48 dp high with 12 dp padding on every side (were 72 dp, with 16 dp at the sides). A selected row is filled Background Blue Light with a 48 dp radius; it had no fill. The check box is a bare 24 dp icon 12 dp from the end edge (it sat in a 48 × 48 box, 28 dp from the edge), and the whole row is still the 48 dp tap target. The name is Body Medium Regular (was Body Large), the default avatar initial is Text Headline (was Icon Orient) and the avatar sits 8 dp before the text (was 12). The row draws no pressed or hover tint, as the library Dropdown cell has no such state and `core_display_area.md` already said; keyboard focus still shows. At large text sizes the avatar initial scales down to fit its 24 dp circle instead of being cut (CA-1318)

### 🧪 Tests

- Row height, check box size and end inset, avatar inset and gap, selected fill and radius on both the Material and the InkWell, unselected row without fill, name style and initial colour, no pressed or hover tint, the initial inside the avatar at 200% text. Goldens regenerated, light and dark

## [0.45.0] - Selection sheets match the library Dropdown list

### 🐛 Fixes

- **CoreMultiSelectSheet**: the checked box was Flutter's default purple (`#6750a4`), not a library colour. Rows now draw the library check box icon, 24 dp, in Icon Dark when checked and Icon Grey when not, with a Body Medium label in Text Headline (was Body Large), 12 dp padding and a 48 dp height. A checked row is filled Background Blue Light (`backgroundBlueLight`) with a 48 dp radius, as the library "Plain Selected" cell draws it. The search field is `CoreSearchBox` with `CoreSearchBoxType.sheet` (was an outlined `CoreTextField`), and the title is Title Medium Semibold (was Body Large Semibold) (CA-1318)
- **SingleItemSelector**: the field is the library `CoreTextField` with a chevron (was a plain `OutlineInputBorder` and a Material arrow), and the sheet title is Title Medium Semibold (was Headline Medium Semibold). With nothing selected the label sits above the field and the grey `hintText` shows inside it, as the library empty Text Field draws it. Tab focus shows the field's own focused look (Text Dark border, Outline Focus label). A tap draws the ripple on top of the filled field, which used to hide it; the selector brings its own `Material` for it, found in tests by `SingleItemSelector.inkLayerKey`. A disabled selector dims its chevron (`iconGrayLight`) and tells screen readers it is disabled (CA-1318)
- **CoreTextField**: `showsFocus` draws the focused border and label without taking focus, for a field that only shows a choice whose tap target holds the focus, such as `SingleItemSelector`. `floatsLabel` keeps the label above the field so an empty field that never takes focus shows its `hintText` (CA-1318)

### 🧪 Tests

- Multi-select: title style, Sheet search bar, row label style and 48 dp height, check box icon and colours, the Blue Light fill on a checked row. Goldens regenerated, light and dark, with and without the keyboard
- Single selector: Tab focus turns on the field's focused border and label, and Enter opens the sheet. A tap draws the ripple on top of the field; an empty field shows the hint; a disabled selector dims its chevron and reads as disabled. Goldens now in light and dark for the field states and the open sheet, unselected and selected, and, new, the focused field

## [0.44.0] - CoreSearchBox matches the library Search Bar

### 🐛 Fixes

- **CoreSearchBox**: draws the library Search Bar. It had no border and no search icon, and its fill matched the page, so the field could not be seen. It now has a 1 px Line Mid border (Outline Focus when focused), a search icon 8 dp before the text, a plain x clear icon in place of the circled one, and a Text Body hint (was Text Disable). Typed text is Text Headline (`textHeadline`). A disabled field draws its icon in `iconGrayLight`. The clear x takes keyboard focus: Tab reaches it and Enter clears; pressed it turns `buttonPress`, focused it draws a 2 px `outlineFocus` circle, with no tint over its 48 dp target. The box brings its own transparent `Material`, so it works on any parent (CA-1318)
- **CoreSearchBoxType**: `pill` (the default, for pages) has a pill radius, 24 dp icons in Icon Dark, Body Medium text and the xs shadow. `sheet` (for bottom sheets) has 12 dp corners, 20 dp icons in Icon Grey and Body Large text. The app's two search pages keep the default, so they get the Pill look with no change. The app's "Look up a rate" sheet (`your_rates_lookup_sheet.dart`) draws its own border around the box, so it moves to `sheet` when the app takes this version

### 🔀 Migration

- Inside a sheet, pass `type: CoreSearchBoxType.sheet` and remove any outer border

### 📐 Design notes

The ticket text gives the Pill a 12 dp gap between the search icon and the text. The Figma Pill node (345:9195) draws 8 dp, the same as the Sheet, so both use 8 dp.

### 🧪 Tests

- Pill and Sheet icon sizes and colours, shadow, corner radius, border, focus border and hint colour. Typed text colour, the disabled icon colour, the clear x's press colour on two presses, Tab focus with its ring and Enter to clear, and a field with no `Material` above it. Goldens: light and dark, both types in default, filled and disabled states, a disabled Pill with text, and the focused Pill; new, the focused Sheet and the pressed and focused clear x

## [0.43.0] - CoreButton matches the design library

### 🔧 Fixes

- **Primary pressed fill**: `buttonPress` is now Orient/700 (`#006D8F`) in the light theme, as the Figma library draws it. It was Orient/600 (`#0089B4`), on which white text reaches only 4.0:1. The dark theme is unchanged (CA-1319)
- **Primary and secondary focus**: a focused primary or secondary button keeps its `buttonSurface` fill and draws a 3 px `outlineFocus` ring 5 px outside the button, with a 2 px transparent gap. It used to switch to the hover colour, which looked the same as pressed. The ring does not change the button's size or its touch area. `CoreButton.focusRingWidth` and `CoreButton.focusRingOffset` hold the two values (CA-1319)
- **Large padding**: 20 px on each side (`space5`). It was 24 px (CA-1319)
- **Small text**: Small buttons use Body Medium Semibold. Every size used Body Large Semibold (CA-1319)
- **Social login button**: the logo sits at the left edge, 20 px in, and the label is centred on its own. The label is inset 32 px on both sides (the 24 px logo plus the Figma 8 px gap), so it stays centred and at least 8 px from the logo; at large text sizes a long label ends in "…" instead of running under the logo. The label is Body Large Medium (was Semibold), the side padding 20 px (was 24), the border 1 px `lineMid` (was 2 px). Pressed, it fills `backgroundGrayMid` and keeps the `lineMid` border (the border used to turn `outlineHover`). Disabled, it has no fill, a 1 px `lineMid` border and a `textDisable` label (was a grey fill and `textBody`). With `fullWidth: false` it is as wide as its content (CA-1319)
- **Social height**: a social button is 48 px tall in any parent. It used to stretch to all the height its parent offered, for example 100 px in a `Center` (CA-1319)
- **Small and Medium tap area**: a Small (36 px) or Medium (40 px) button keeps its look and now sits in a 48 x 48 px tap area, so it takes 48 px of layout. Rows of Medium buttons, such as the display area value pills, sit 8 px taller (CA-1319)
- **Large text**: the button heights are minimums, so at 200% text a Small or Medium label grows the button instead of being cut (CA-1319)
- **Test finder**: `CoreButton.fillKey` finds the button's fill and border in widget tests (CA-1319)

### 📐 Design notes

The ticket and the Figma library give the pressed colour for the light theme only, so the dark `buttonPress` (`orient200`) stays. The primary and secondary buttons draw the focus ring; the social focus look is unchanged. A wider large button changes the Undo button of the toast and the large custom-child button by 8 px.

### 🧪 Tests

- Pressed primary fill, focused primary fill and ring (position, width, none when unfocused), a focused secondary keeps its colours and draws the ring, a forced parent height still filling the button, Large padding, Small and Large label styles. A11y: contrast for the small primary and focused primary buttons in both themes, the focus ring keeps the 48 px touch area, and white text reaches 4.5:1 on the light pressed fill. Social: 48 px height, logo 20 px from the left edge, centred label, a long label 8 px clear of the logo at 200% text in a 328 px button, label style, 1 px border, pressed fill and border, disabled label colour, a narrow social button as wide as its content, a social button 48 px tall in a 300 px parent. Small and Medium: drawn 36 / 40 px inside a 48 px tap area that answers taps at its top and bottom edges; a Small label is not cut at 200% text. A forced parent height now also checks the fill height
- Goldens: new focused primary (light and dark), social pressed and social disabled (light and dark), social long label at 200% text. Updated: large, medium, small, custom child, social (Google and Apple, light and dark, pressed, disabled, 200% text), toast, colour tokens, and the display area goldens with Medium value pills

## [0.42.0] - CoreStatusBadge and its colour, radius and icon size tokens

### ✨ Features

- **CoreStatusBadge**: a small pill that tags a value with its status, in three looks Figma draws: the 24 dp orange warning pill (optional 14 dp info icon), the 20 dp compact warning badge, and the 22 dp grey neutral tag. `variant` (`CoreStatusBadgeVariant.warning` / `neutral`) and `size` (`CoreStatusBadgeSize.regular` / `compact`) select the look, and an assert refuses the pairings Figma does not draw. The heights are minimums, so a badge grows with the user's text size. The label is passed in by the app and is cut with an ellipsis when it does not fit. `onInfoTap` with `infoSemanticLabel` turns the info icon into a labelled button, as the storyboard has it open the explanation of the tag; without them the icon is decorative (CA-1159)
- **AppColorsExtension.textWarningStrong** (light `orange700` `#B03C00`, dark `orange200` `#F7B999`): orange text that reaches 4.5:1 on the orange badge fills in both themes. The existing `textWarning` reached only 3.98:1 in the light theme and 4.24:1 in the dark one (the orange text token that CA-1159 added)
- **AppColorsExtension.lineOrange** (light `orange200`, dark `orange300`): the orange outline of the warning badge
- **AppColorsExtension.textGrayMid** (light `gray500`, dark `gray300`): the grey text of the neutral tag. The dark value is `gray300` because `gray400` reaches only 4.06:1 on the dark grey fill
- **CoreRadius** (`radius6`, `radius8`): corner radius tokens, exported from the package
- **CoreIconSize.size14**: the 14 dp info icon size
- Showcase: a Status Badge screen in the example app and a component doc

### 📐 Design notes

The 10 and 11 dp side padding and the 22 dp neutral height wait on CA-1238. The ticket text lists a "✓ Your rate" variant. The storyboard has a cost saved as your default carry no badge, so it is not built. Figma also draws "Estimated" and "Your rate", but no screen uses them, so neither is built.

### 🧪 Tests

- Badge, regular warning pill: label, height, width, padding, icon on and off, icon size and gap, fill, outline, radius, text style, light and dark colours, growth at a large text size, no overflow when squeezed, and the info tap (hit area, a tap in the right padding, labelled button, same size as the decorative icon). Compact and neutral looks: height, padding, fill, outline, radius and label colour. The asserts. A11y: one announced label, no actions on a decorative icon, a labelled button on a tappable one, the text contrast guideline, 3:1 icon contrast on the regular warning pill (the only look with an icon), and 4.5:1 label contrast for every variant and size in both themes. Goldens: light and dark with all four states
- Tokens: all three new colours in both themes, through `copyWith` and `lerp`; 4.5:1 contrast of `textWarningStrong` on both orange fills and of `textGrayMid` on the grey fill, in each theme; `CoreRadius` and `CoreIconSize.size14` values. The colour and icon size swatch goldens gain the new tokens

## [0.41.0] - CoreUnderlineTextField

### ✨ Features

- **CoreUnderlineTextField**: a text field drawn as a label over a value with a single rule beneath it and no border, for the dense stacked forms of the "New material, labor or equipment cost" screens (CA-1158). A sibling of `CoreTextField`, not a replacement. The underline is `lineDarkOutline` at rest and `outlineHover` on focus, 1px, and `statusError` for an error. It takes a placeholder (`hintText`), a controller or `initialValue`, a `focusNode`, `keyboardType`, `textInputAction`, `inputFormatters`, `maxLength` (no counter), `autofocus`, `onChanged`, `onSubmitted` and `onTap`, and owns no user-facing string
- **CoreUnderlineTextFieldSize**: `regular` (12/16 label over a 16/24 value, 1px underline, 54px tall), `compact` (the same with the underline 2px closer to the value, 52px tall, for the fields of an open editor panel such as waste, burden, delivery and note) and `large` (14/20 label over a 24/32 semibold value, 2px `lineMid` underline, 66px tall) for a form that asks a single question
- **Prefix, suffix and unit**: `prefixText` (`$`), `suffixText` (`%`) and `unitText` (`days`, `/gal`) are drawn by the field around the typed text, so an empty field still reads `$` with a caret, backspace can never delete it, and the controller holds only what the user typed. The value hugs its text when something follows it, and the prefix, value, suffix and unit share one text baseline as the design draws them
- **Slots**: `labelTrailing` (a badge beside the label, which keeps the field's height), `inlineAccessory` (a unit chip 12px after the value) and `trailing` (a lookup button at the far end of the row). The row grows to fit a taller widget and centers the value against it
- **Helper and error lines**: `helperText` draws an info icon and a 12/16 line 8px under the underline, which adds 24px to the field. `errorText` (null or empty means no error) replaces it, turns the label, underline, icon and line to the error colors, keeps the underline red on focus, and is announced as a live region. The caller decides when to show it
- **States**: `enabled: false` dims the field and stops focus and taps; `readOnly` keeps the normal look and refuses edits; `selectAllOnFocus` selects the value so the first digit typed replaces it; `showCursor` turns the caret off for a value on an own number pad. The caret takes 2px of room only while it shows
- **Text size**: the label row and the value row are minimum heights, so they grow with the user's text size and the label is never cut or drawn over the value
- Underline text field showcase screen in the example app and a component doc

### 📐 Design notes

The focus underline is `outlineHover` (`#003A54` in light mode), which is the value the design draws; `outlineFocus` is the caret. The disabled colors follow the Figma Text Field `Line Disable` variant. The design draws the `%` of a waste field as part of the value; the storyboard calls it a soft fixed suffix with no cursor, so `suffixText` is soft and a waste field passes `showCursor: false`. The placeholder is `textDisable` as drawn, about 2.5:1 on a white page, below the 4.5:1 WCAG asks of text; it is the token `CoreTextField` already uses for its hint. The text field's accessibility node is 48px tall though the value row is drawn 24px or 32px tall, so the field meets the minimum tap target without changing the design's spacing.

### 🧪 Tests

- Content, sizes and offsets against the design's numbers, growth at a large text size, colors in both themes, underline rest and focus, tap-to-focus on the label and underline, a replaced focus node, prefix, suffix, unit, hugging, slots, helper and error lines, disabled and read-only, select-all on focus, `onTap`, and caret room
- A11y: tap target, label and contrast in both themes for all three sizes, the announced label and value, error as a live region, disabled and read-only flags, and a 48px accessibility node
- Goldens in light and dark: rest, focused (12 states), affixes and slots, compact, helper and error lines, and disabled and read-only

## [0.40.0] - CoreNumberKeypad

### ✨ Features

- **CoreNumberKeypad**: the app's own number pad for a plain number field. Four rows of pill keys (`7 8 9`, `4 5 6`, `1 2 3`, `. 0 ⌫`) and, under them, an outlined put-back button and a filled confirm button whose labels the caller sets (`Clear` or `Back to 10%`, and `Add to estimate`). Each key and button has its own callback (`onDigitPressed` with the digit, `onDecimalPressed`, `onBackspacePressed`, `onClearPressed`, `onConfirmPressed`), so the keypad knows nothing about the field. `isConfirmEnabled` greys out the confirm button. `CoreNumberKeypad.height` (368 dp) is there for a sheet that reserves room for the keypad (CA-1253)
- **CoreDigitInput.textStyle** replaces the label style, which by default is `titleLargeRegular` scaled to the key's height. The colour stays `textHeadline`
- **CoreControlButton.isNeutral** draws the key on the digits' grey with a dark grey face, so it does not compete with a filled button beside it
- Number keypad showcase: a value typed with the keypad, cleared and added

### 📐 Design notes

Built from the storyboard's number pad (CUJ 4 "Keys up", `cuj456_screen.css` `.kbd`), which is newer than Figma and has no Figma variant yet. Keys are 68 dp tall with 4 dp gaps and a 16 dp side inset, and the buttons sit 16 dp below the keys. The backspace key is grey like the digits, not the calculator's dark blue, so the confirm button is the only filled key (storyboard, approved by the owner 2026-10-03). The ticket and Figma show it dark blue. The digits use `titleLargeMedium` (20 dp), not the calculator's height-scaled 23.8 dp. The keys reuse the calculator's `CoreDigitInput` and `CoreControlButton`, so they press and give haptic feedback the same way.

### 🧪 Tests

- Keypad: each digit, the decimal point, backspace, both buttons, a disabled confirm button that ignores taps and reads disabled while the other keys still work, the key order, 124 x 68 keys and 188 x 68 buttons on a 412 dp phone, narrower keys on a 320 dp phone, and no overflow at 200 % text with a long put-back label. Keys: `textStyle` replaces the scaled style and keeps the colour, the default still scales, `isNeutral` colours in both themes, and delete stays dark blue without it. A11y: tap target, label and contrast guidelines in both themes, confirm enabled and disabled. Goldens: light and dark

## [0.39.0] - CoreDetailsRow

### ✨ Features

- **CoreDetailsRow**: a rounded grey row that folds a detail of a form away — a label, a bold value, an optional link-style action after a dot, and a chevron. A tap anywhere on the row but the action calls `onToggle`; while `expanded`, `child` shows under the row inside the same card. The caller owns `expanded`, so the action can open the row too. `actionLabel` and `onAction` come together (asserted). It replaces the Delivery row the app draws by hand in the equipment form (CA-1252)
- Details row showcase: a Delivery row with an action and a Waste row without one

### 📐 Design notes

Built from the storyboard's `.mod` / `.modx` (`cuj456_screen.css`) and the Figma "Details Row" set `65708:169539`: a 48 dp row, 12 dp corners, a 1 dp `lineLight` edge on `backgroundGrayLight`. The label starts 16 dp in, as in Figma; the chevron's 48 dp square ends at the card's edge, which centres the icon 24 dp in, as in the storyboard. The dot sits in an 18 dp slot (Figma's 10 dp box with 4 dp each side). The whole row is the toggle's tap zone; the action's zone is at least 48 dp wide. The storyboard's Estimated tag on a folded row (round 18, Q33) is not part of this row yet.

### 🧪 Tests

- Row: label and value in one line, the action after a dot and no dot without one, a tap on the value, the chevron or the empty middle toggles, the dot's 18 dp slot, a tap on the action calls `onAction` and does not toggle, the panel hidden while folded and under the row while expanded, the chevron's turn, a 48 dp row with the chevron 24 dp in, a long value that ends in an ellipsis and keeps the action, the action assert, and the toggle and action semantics with the expanded state. A11y: tap target, label and contrast guidelines folded and expanded in both themes; each text colour holds 4.5:1 and the chevron 3:1 on the card. Goldens: light and dark

## [0.38.0] - CoreOutlinedIconButton

### ✨ Features

- **CoreOutlinedIconButton**: a square icon button, a 36 dp box with a 1 dp `lineMid` edge, 8 dp corners and a 20 dp `iconGrayMid` icon, centred in a 48 dp square that takes the taps. It replaces the look-up button the app draws by hand beside the Rate and Amount fields of the equipment form. `icon`, `onTap` and `semanticLabel` are required: the button has no visible text, so the label is its only name (CA-1252)
- Button showcase: the look-up button

### 📐 Design notes

Built from the storyboard's `.iconbtn` (`cuj456_screen.css`): 36 dp, 8 dp corners (`CoreSpacing.space2`), a 1 dp `--line-mid` edge and a 20 dp magnifier. The box has no fill, so it takes the colour of the sheet under it. The button takes 48 × 48 dp of layout, so a row that holds it is at least 48 dp tall.

### 🧪 Tests

- Button: the icon's size and colour, the 36 dp box with its edge and corners, the 48 dp tap square, a tap on the box and a tap on the margin each call `onTap` once, and one button node named by the label. A11y: tap target, label and contrast guidelines in both themes; the icon holds 3:1 on the page in both themes. Goldens: light and dark

## [0.37.0] - CoreListRow.action

### ✨ Features

- **CoreListRow.action**: a leading `icon` and a `title`, the icon in `iconDark` and the title in `textLink` at `bodyLargeSemiBold` (16 sp, as Figma's Action row), e.g. "+ New equipment cost" under a list of recent rates. The icon sits in the same 20 dp slot as `.selectable`'s check, so its title lines up with every selectable row's (the plain row has no slot). Takes no subtitle or value, and `onTap` is required (CA-1204)
- List row showcase: the action row under the plain list

### 🧪 Tests

- Action: the icon in `iconDark`, the title in the link colour at 16 sp, the title at the same x as a selectable row's, tap, and a screen reader hears a button with no selected state. A11y: tap target and label guidelines in both themes. Goldens: light and dark gain the action row

## [0.36.0] - CoreListRow.selectable

### ✨ Features

- **CoreListRow.selectable**: a row in a pick-one list. It keeps a 20 dp check slot even when unselected, so rows don't shift when the pick moves. A selected row fills `backgroundBlueLight`, turns its title `textLink`, shows the check and reports its selected state to a screen reader (CA-1204)
- List row showcase: a pick-one list from the Equipment "Look up a rate" screen

### 📐 Design notes

Built from the storyboard's Equipment "Look up a rate" frame (`cuj6-equip-4-lookup`). It shares the plain row's geometry.

### 🧪 Tests

- Selectable: the empty check slot keeps its width so selected and unselected titles start at the same x, the selected fill, check and title colour, and the selected state, picked or not. A11y: a selected row meets the tap target and label guidelines in both themes, and every text colour holds 4.5:1 on the selected fill in both themes. Goldens: light and dark gain selected and unselected rows

## [0.35.0] - CoreListRow

### ✨ Features

- **CoreListRow**: a tappable list row with a title, an optional subtitle under it, and an optional value at the end (`value` plus a smaller `unit`, e.g. `$145.00 /day`). The row pads its content by `CoreSpacing.space2` and is at least 48 dp tall; the list around it supplies the page inset. The default screen-reader label is the visible texts in order, or `semanticLabel`. The value takes at most half the row and shrinks rather than overflow at large text sizes; the title wraps (CA-1204)
- List row showcase: plain rows from the Equipment rate screens

### 📐 Design notes

Built from the storyboard's Equipment "Your recents" frame (`cuj6-equip-1-recents`), which the app built as one-off rows in CA-1151. The 2 dp gap between title and subtitle is the storyboard's; `CoreSpacing` has no step that small.

### 🧪 Tests

- Row: texts, no leading slot and no fill on a plain row, a unit without a value is dropped from the row and its screen-reader label, an empty subtitle is left out of the label, tap, 48 dp minimum height, default and custom screen-reader labels with the tap action kept, and a wide value at 200 % text on a 320 dp row shrinks instead of overflowing. A11y: tap target and label guidelines in both themes, and every text colour at 4.5:1 on the page in both themes. Goldens: light and dark

## [0.34.0] - The acknowledgement toast

### ✨ Features

- **Toast.acknowledgement**: the dark toast that reports a finished task — "Added to Bedroom 2". A 24 dp `statusSuccess` circle with a 15.6 dp wide white tick (65 % of the circle) and one line of `bodyMediumSemiBold` text on `backgroundDarkGray`, with a 12 dp corner radius and the new `CoreShadows.floating`. It has no action and no close button, and it is a live region, so a screen reader reads it when it appears (Figma component `65687:157849`, CA-1256)
- **CoreToast.showAcknowledgement**: shows it in the overlay and removes it after `duration`, 4 s by default
- **CoreShadows.floating** (0/8/24, `CoreShadowColors.shadowGrey28`): the shadow that lifts a dark surface off the page
- Toast showcase: an acknowledgement preview and a button that shows a live one

### 📐 Design notes

In the dark theme Figma's `Background/Dark Grey` and `Text/Inverse` both resolve to gray900, the dark page colour, so the toast would vanish. The dark theme draws it on `backgroundGrayMid` with `textHeadline` text, and the tick turns dark (`textInverse`): white on the dark theme's green400 is 2.3:1, under the 3:1 a graphic needs. The padding and gap use the nearest `CoreSpacing` steps (12/16, 12) instead of 13/15 and 11, and a 50 dp minimum height keeps the frame's 384×50.

### 🧪 Tests

- Widget: the acknowledgement shows its message with no close button and nothing to tap, announces the message once as a live region, stands off the page in both themes, and keeps its tick at 3:1 against the circle in both themes. A11y: it meets the guidelines in both themes. CoreToast: `showAcknowledgement` shows no close button and leaves after 4 s, or after the `duration` it is given. Golden: `toast_component` gains the acknowledgement

## [0.33.1] - Light success green matches Figma

### 🐛 Fixes

- **CoreStatusColors.success** and **CoreIconColors.green** (light theme) are green500 (`#009E69`), not green600. Figma draws `State Color/Success` and `Icon Color/Green` as Green/500, and the dark values already matched. These two tokens draw graphics only (a tick, a switch track, an icon), where green500 on white is 3.4:1 against the 3:1 a graphic needs (CA-1256). One use falls short: the light success toast draws its tick on `alertGreen` (green100), which is 2.75:1 (it was 4.06:1). The tokens still follow Figma
- **CoreFunctionKeyBottomSheet**: the `Imperial` label is text, so it uses `textSuccess` (green600, 4.5:1 or better on white) instead of `iconGreen`, which would fail 4.5:1 now. Its colour does not change
- `CoreCheckRowItem` docs and showcase: the avatar initials use `textSuccess` for the same reason
- **CoreAvatar** centres its child. The fixed-size `Container` had no `alignment`, so it stretched a `Text` child to the full circle and drew the letter at the top left; every default `CoreCheckRowItem` avatar showed this. A child that centred itself, such as an icon, does not move

### 🧪 Tests

- Goldens regenerated where the light green shows: color tokens, avatar, check row item, function key sheet, preferences sheet, switch and toast
- The check row golden draws the initials in `textSuccess`, as the docs say, and its light and dark goldens are regenerated for the centred letter

## [0.33.0] - The empty estimate summary card, and long names

### ✨ Features

- **CoreEstimateSummaryCard.empty** (`title`, `note`): the card before the line can total. It has four parts instead of five: the caption, a dash in place of the amount (`CoreEstimateSummaryCard.emptyAmount`), the rule, and the note naming the missing field, e.g. "Needs a rate before it can total" (storyboard "Unpriced state", CA-1255). A screen reader skips the dash and reads the note
- **CoreEstimateSummaryCard** fits long text. A long estimate name ellipsises first, so "total  $2,993.62 →" stays whole. The new total takes at most half the row, and the before text at most 70 % of what is left, and both shrink to fit instead of clipping. The line total shrinks to its 40 dp slot the same way
- Estimate summary card showcase: the empty card

### 🧪 Tests

- Widget: the empty card shows the dash and the note and no totals, and is 117 dp tall (four parts). A long name ellipsises while the before text and the new total stay whole, with the new total against the right padding. On a 200 dp card the amounts shrink to one line inside the padding. A11y: every text on the empty card is at least 4.5:1 on the fill in both themes, and the empty card reads the note but not the dash. Goldens: `core_estimate_summary_card` gains a long name and the empty card

## [0.32.0] - The estimate summary card

### ✨ Features

- **CoreEstimateSummaryCard**: the "Adds to this estimate" card above a cost form's Add button (Figma "Estimate Change" `66335:151611`, used by the material, labor and equipment forms, CA-1255). It shows the caption, the line total in 32/40 semibold with -0.32 letter spacing, an optional extra charge, a rule, then the estimate's name and its total before the change on the left and the new total on the right. Every string arrives formatted and localised. The card is 125 dp tall without an extra charge, as in the frame: radius 14, padding 13/15/12/15 and a 1 dp gap between rows, on `backgroundBlueLight`. It is one live region, so a screen reader reads the new totals as the user types
- **CoreEstimateSummaryCharge** (`label`, `amount`): the "incl. delivery  +$85.00" row, a 24 dp row under the amount
- **lineBlue** (`CoreBorderColors`, `CoreDarkBorderColors`, `AppColorsExtension`): the rule on a `backgroundBlueLight` panel. Light is Figma's `Boarder Color/Line Blue` `#C7ECFA`, which sits between blue50 and blue100 and has no palette step. Dark is blue800, one step lighter than the dark panel's blue900. The storyboard asks for the rule to be coloured from the panel, not from the grey used on white
- Estimate summary card showcase: the card with and without an extra charge

### 📐 Design notes

Figma draws the "Bedroom 2 total  $2,993.62 →" text in `textDisable`, which is 2.4:1 on the blue fill in light and 2.6:1 in dark, under WCAG's 4.5:1. The card uses `textBody` (7.2:1 and 8.9:1) instead. The padding, radius and gaps are Figma's own numbers, because none of them is a `CoreSpacing` step.

### 🧪 Tests

- Widget: the card shows every string, is 125 dp tall without a charge and 150 with one, puts the charge under the amount and the new total against the right padding, and draws the amount at 32 with -0.32 spacing. In both themes it uses the blue fill, radius 14, a `lineBlue` rule and `textBody` for the before text. A11y: every text on the card is at least 4.5:1 on the fill in both themes, checked one text at a time because the merged node lets Flutter's contrast guideline pass any grey; the card is one live region that reads the caption, the amount, the charge and the new total. Theme: `lineBlue` in light and dark. Goldens: `core_estimate_summary_card` light and dark, and the colour token sheets gain `lineBlue`

## [0.30.0] - CoreCalculatorChip inert state and the stale answer

### ✨ Features

- **CoreCalculatorChip.inert** (default `false`): dims the chip to `CoreCalculatorChipTheme.inertOpacity`, makes it ignore `onTap` and `onLongPress` and reports it disabled to a screen reader, while keeping the look of its `type` — a `×5` keeps its operator and an answer keeps its label. The chips before an open bracket, and the chips after a reopened one, wait like this until the bracket closes (UX design doc term 2.22, Section 7 "Editing a bracket", walkthrough 12.8). Unlike `disabled` it is a state over any type, not a look of its own (CA-1189)
- **CoreCalculatorChipType.stale**: an answer that is out of date because a chip before it is being edited. The `result` fill under a dashed `lineDarkOutline` edge (prototype `.t-stale`), showing `CoreCalculatorChip.stalePlaceholder` (`—`) in place of a number so no out-of-date figure can be read; the label stays, so it reads `Calc —`. Takes no `value` (asserted) and stays interactive unless `inert`. The dash marks a chip that is unfinished (prototype decision Q3), and dashes grey rather than teal because nothing is being typed into it. The placeholder is punctuation a screen reader skips, which would leave "Calc" and no sign that the answer is pending, so a stale chip requires `semanticsLabel` ("Calc, pending"; asserted)
- **CoreCalculatorChipTheme.factorColor** takes `inert` (default `false`): an inert chip draws its factor in the colour of its text, so the operator before a waiting `×5` stays as readable as the number
- **CoreCalculatorChip.effectiveOpacity** exposes the opacity the chip is drawn at, for tests
- Calculator chip showcase: the bracket section becomes the three tapes of walkthroughs 12.6 and 12.8 — an open bracket with the `2` waiting, the closed bracket with its `Calc 70`, and the reopened bracket with `×5` waiting and `Calc —`

### 📐 Design notes

The prototype dims a waiting chip to 55 % (`.t-frozen`), which drops the typed teal to 2.7:1 against the page. `inertOpacity` is 70 %, which keeps every variant's text and factor at or above the 3:1 floor WCAG 1.4.11 sets for user-interface components in both themes — a test composites all nine variants' value, label and factor over their fills at that opacity and asserts the ratio; WCAG 1.4.3 exempts an inactive control from the 4.5:1 text floor, and an inert chip reports itself disabled so the automated contrast guideline treats it as one. The factor holds the floor because an inert chip draws it in the text colour: the light theme's `iconOrient` and `iconRed` sit between 3.5:1 and 4:1 on their fills and would fall to 2.4–2.8:1 at 70 %. The teal edge of the typed variants holds 3:1 against the page and the fill as well; the grey and red hairlines of the filled variants are outside the floor, at 1.2–2.3:1 on their fills before any dim. The 70 % against the prototype's 55 % is open with design, recorded on CA-1189.

### 🧪 Tests

- Chip: an inert chip keeps its text and factor, ignores tap and long-press, and is drawn at `inertOpacity` while a live chip is not; inert over a result keeps its label. The `Opacity` the chip builds carries `effectiveOpacity`, inert and live, and an inert chip's factor takes the text colour. A stale answer reads its label and the placeholder and never a number, announces the caller's `semanticsLabel`, refuses a `value`, refuses to be left without a `semanticsLabel`, and stays interactive unless inert. Theme: the stale tokens in light and dark; the dashed outline resolves for `dashed`, `bracketOpen` and `stale` only. A11y: stale meets text contrast in both themes; an inert chip reports `isEnabled` false with no tap or long-press action; an inert tape passes the guidelines in both themes; and for all nine types in both themes the dimmed value, label and factor composited over the dimmed fill keep at least 3:1, as does the teal edge of the four typed variants against the page and the fill. Goldens: light and dark gain `Stale`, `Inert` and `Stale + inert` cells

## [0.29.0] - CoreCalculatorChip bracket looks

### ✨ Features

- **CoreCalculatorChip**: two bracket variants for the one chip that holds a whole bracket (UX design doc term 2.22, Section 7, walkthroughs 12.6 and 12.8). `CoreCalculatorChipType.bracketOpen` is the bracket still being typed into: the `active` green under a dashed teal edge, drawn without its closing bracket. `CoreCalculatorChipType.bracketClosed` is the same chip once closed: solid teal on `backgroundBlueMid`, with its closing bracket, and a tap on it is how the bracket reopens. The chip draws the brackets itself — `value` is the text inside them, so `3×4` reads `(3×4` while open and `(3×4)` once closed and the missing bracket can never disagree with the type; `displayedValue` exposes the drawn text. The operator before the bracket is the `factor`, as on every other chip. A closed bracket requires a `value` (asserted): the calculator removes an empty bracket rather than draw one (CA-1189)
- **CoreCalculatorChip.semanticsLabel** replaces the screen-reader label built from `label` and the drawn value, and **`tapSemanticLabel`** is the tap hint ("double tap to …"), which requires `onTap` as `longPressSemanticLabel` requires `onLongPress`. A bracket's state is punctuation a screen reader skips, so the app says it in words — "open bracket, 3 times 4", and "reopen the bracket" on the closed chip. Both are localised by the caller
- **CoreCalculatorChipTheme.isDashed** and **`edgeColor`**: one place decides which variants dash and what colour their edge is; `borderColor` (transparent when dashed) and `dashedOutline` both read them, so a variant can no longer be solid and dashed at once, or neither
- Calculator chip showcase: a Bracket section with the open and the closed chip

### 🐛 Fixes

- **CoreCalculatorChip**: a chip with a value but no factor and no label drew the `space1` gap meant to separate the value from what precedes it, so its value sat 4 dp off-centre — visible on the `Dimension error` cell and on a bracket that starts a chain. The gap is drawn only when a factor or a label precedes the value; the two error cells in the chip goldens shift by 4 dp

### 📐 Design notes

The bracket chips follow the prototype (`.t-group` / `.t-group-open`); there is no Figma variant. The open fill is the prototype's `#cffce4` exactly (`backgroundGreenMid`); the closed fill is the nearest token to its `#d6eeff` (`backgroundBlueMid`, `#dcf5ff`). Both sit flat like the other filled chips — the prototype draws no shadows — and keep the 1 px edge every variant shares against the prototype's 1.5 px.

### 🧪 Tests

- Chip: an open bracket draws `(3×4` and nothing ending in `)`, a closed one `(3×4)`, a bracket just opened reads `(`; the semantics label reads the bracketed text; a tap on a closed bracket reaches `onTap`; long-press fires on both. Theme: both variants' tokens in light and dark; the dashed outline resolves for `dashed` and `bracketOpen` only. A11y: both variants meet text contrast in both themes. Goldens: light and dark gain the two bracket cells

## [0.28.0] - CoreKeyboard bracket key

### ✨ Features

- **CoreKeyboard**: the bottom-left key is the `( )` bracket key, `ControlAction.paren`, in the place the ⋮ control held. It reaches the consumer through `onControlAction` like the other controls and carries the stable test key `calc_key_paren`. The key is a toggle the tape reads, not the key: its face never changes, the first press opens a bracket and the next press closes it (UX design doc 1.3 and key card 3.6). `parenEnabled` (default `true`) dims the key, drops its tap action and reports it disabled to a screen reader, so the value editor can keep a bracket out of a single number — `CoreValueEditorSheet` passes `false` (CA-1189)
- **CoreControlButton**: `enabled` (default `true`) is the same switch on a control built on its own; a disabled control announces no hint, and disabling it while a finger is down releases the press without firing. `ControlActionX.label` is the text face of a control (`( )` for the bracket key, `null` for the icon controls) and `ControlActionX.icon` returns `null` for the bracket key
- **CoreKeyboard.parenSemanticLabel** and **`parenSemanticHint`** replace the bracket key's English screen-reader label and hint with the app's localised strings. **CoreControlButton.semanticLabel** and **`semanticHint`** do the same for a control built on its own, and **CoreValueEditorSheet.parenSemanticLabel** (also on `show` and `showSingleValue`) names the key the editor keeps disabled. All are optional: left out, the key announces the English `Bracket button` the way the other keys announce theirs
- Keyboard showcase: a switch above the keyboard disables the bracket key the way the value editor does, and the bracket key takes its screen-reader label and hint from the showcase

### ⚠️ Breaking change

- **ControlAction** gains `paren`, so an exhaustive `switch` over it no longer compiles until it handles the new case — the calculator bloc's `moreOptions` arm did nothing, and the bracket handler is its replacement. **CoreKeyboard** no longer renders the ⋮ control and never sends `ControlAction.moreOptions`; the value stays, deprecated, so an existing `moreOptions` arm keeps compiling, and its removal is tracked by CA-1197

### 🧪 Tests

- Keyboard: the bracket key sits left of the zero key, sends `paren` on every press and keeps its face; `parenEnabled: false` silences the bracket key and no other; the `moreOptions` key is gone. Control button: the `( )` face, the semantics label and hint, a disabled control ignores taps and carries no tap action. Value editor: the bracket key is disabled. A caller's `semanticLabel` and `semanticHint` replace the English defaults on a control, the keyboard and both value editors, and the hint stays withheld while disabled. A11y: the bracket key meets the tap-target and label guidelines in both themes, enabled, disabled and labelled by the caller. Goldens: the keyboard and value-editor goldens change at the bottom-left key only; the buttons grid adds an enabled and a disabled bracket key

## [0.27.0] - Receipt toast and display-area session restore

### ✨ Features

- **Toast.receipt**: the self-dismissing confirmation the calculator shows when a session is banked — "**Saved to history** · Calc 60ft²" with `Undo`. One line of text rather than a stacked title and description, an outlined `backgroundBlueLight` surface with a `space3` radius and no shadow, and an action instead of a close button. `description` is the lead and `highlight` the tail after a middot; `onAction` fires at most once and cancels the auto-dismiss; `onClose` is required, because it is the only way a receipt leaves the screen. `duration` defaults to 5 s and `null` holds the toast until something else removes it (CA-1042)
  - The action is a 48 dp `CoreButtonSize.large` pill rather than the ~29 dp the design draws, because a tap target under 48 dp is an accessibility defect; the frame is open with design
  - The receipt announces itself as a live region, and it does **not** start its timer while `MediaQuery.accessibleNavigationOf` is true — it carries no close button, so a timed window a screen-reader user cannot reach in time is worse than no window
  - A long translated action label ellipsises itself instead of squeezing the message: the action may take 60% of the width it shares with the message, which leaves the message the other 40%
- **Toast.receipt**: `secondaryLabel` / `onSecondary` add the quieter second action (`View`) beside `Undo`. The two travel together — asserted in the factory and checked again at build, because an assert is gone in release and a control a screen reader cannot announce is worse than none. Either action answers the toast: whichever is tapped first reports, cancels the auto-dismiss and dismisses, and the other is locked out. `View` is an `InkWell` with its ink turned off, so the whole 48 dp box answers a tap and keyboard, D-pad and switch users can reach it; it renders in `bodyLargeSemiBold` at 85 % of `textLink` (CA-1042)
- **CoreDisplayArea**: `onPreviousSessionTapped(String id)` reports a tap on a previous-session card so the consumer can restore that tape, with `restoreSemanticsLabel` naming the control for a screen reader — asserted non-null whenever the callback is given. `CoreHistorySessionData.id` is the new optional identifier; a session without one, or with an empty one, stays the plain card older callers already pass. Ids must be unique across `previousSessions`. The card is an `InkWell` with its ink suppressed but its focus highlight kept, so keyboard, D-pad and switch users can reach it, and its contents sit under an `IgnorePointer`, an `ExcludeFocus` and a `MergeSemantics`, so a chip in a past session is inert to touch, to the keyboard and to a screen reader alike — it can neither win the gesture arena, nor stay a tab stop, nor sit in the tree as an enabled button that answers nothing (CA-1042)
- **CoreToast.showReceipt**: puts a receipt in the overlay and wires its dismissal to that entry. The widget owns the timer and `CoreToast` starts none of its own, so the 5 s window is never cut short by the 3 s default the other toasts use; `disableTimers()` and `cleanup()` behave as they do for every other toast. `showError`, `showSuccess` and `showWarning` keep their 3 s `CoreToast` timer (CA-1042)
  - `CoreToast.showCustomToast` takes a nullable `duration`: a `null` leaves the entry up until something else removes it, for a toast that owns its own dismissal. The 3 s default is unchanged, so every existing call behaves as before
- Showcases: the display-area demo answers a restore tap with `CoreToast.showReceipt` naming the session that came back, so the tappable card and the receipt — the two halves of CA-1042 — demo together instead of echoing through a Material `SnackBar` (CA-1042)

### ⚠️ Behaviour change

- **Toast**: an untitled toast is announced once instead of twice. Its semantics label is the title alone, and the description reaches the screen reader through the text it labels; before, an untitled toast used its description as the node label as well, so the description was read out and then read again (CA-1042)
- **Toast.receipt**: the second action renders at 85 % of `textLink` rather than the design's 75 %. At 75 % it composites to `#3C839D` on the receipt surface — 4.02:1, under the 4.5:1 WCAG AA floor — and the component's own contrast guideline fails on it. Open with design
- **CoreToast**: every overlay removal now goes through one idempotent path, and each `onClose` and timer carries the entry it was built with rather than reading whichever entry is current. Two defects go with it. Two toasts shown in the same frame left the first orphaned in the overlay, because an entry inserted in that same frame has not mounted yet and the old `mounted` check skipped it. And `cleanup()` followed by a new toast threw "An OverlayEntry should be removed only once" in debug builds, because `cleanup()` removed the entry but left it in `_entry` for the next call to remove again. A close tapped on a toast that has already been replaced is now ignored instead of taking the replacement off the screen (CA-1042)

## [0.26.0] - CorePreferencesSheet and CorePreferenceOptionSheet

### ✨ Features

- **CorePreferencesSheet**: a bottom sheet body listing settings grouped into `CorePreferenceSection`s, each row showing its label and current value and opening a single-choice sub-sheet (CA-1041). The sheet holds no persistent state — it reports through `onChanged(key, optionId)` and the caller re-supplies `sections`, so the stored preference stays the single source of truth
  - **`CorePreferenceValue`** is sealed with two variants, because the rows do not all read the same way: `CorePreferenceTextValue(label, isMuted:)` renders `textLink` text (or `textDisable` when the preference is still a stub) and `CorePreferencePillValue(label, isOn:)` renders an outlined pill with a green or grey state dot, as `System of units` and `Thousands separator` do
  - **`initialKey`** deep-links to one row: it is scrolled into view before the first frame the user sees and marked for `CorePreferencesSheet.emphasisDuration`, the path a tapped fraction in a result takes to Fractional resolution. An unknown key opens the list at the top
  - A row with fewer than two options is inert — it renders its value and opens nothing
- **CorePreferenceOptionSheet**: the single-choice sub-sheet. Selection is local until the user taps Update, at which point `onUpdate` receives the chosen id and the sheet pops itself, so backing out of a setting leaves it unchanged. Update stays disabled until the pick matches one of `options`, so a `selectedOptionId` left over after the option set changed shows no ticked row and cannot be committed
  - **`CorePreferenceInfo { title, description, semanticsLabel, closeLabel }`** on a row adds an info button to the sub-sheet's header; opening it replaces the Update button with a `Toast.info`. The footer holds the taller of the two states, so the explanation does not grow the sheet under the thumb that opened it — a row carrying an explanation reserves that height from the start, a row without one stays as tight as the button (Figma `62481:80137` and `62481:80158` are the same 354px container). The four fields travel as one object rather than loose optional parameters, so the button cannot be configured without its labels — an interactive control with no semantics label is invisible to a screen reader (RULE 14)
- **CorePreferencesSheet** forwards `optionKeyOf` and `optionUpdateButtonKey` to the sub-sheet, so a consumer can drive open-row → pick → commit entirely by key rather than by matching option labels as text (RULE 8)
- The five preference model types (`CorePreferenceRow`, `CorePreferenceSection`, `CorePreferenceOption`, `CorePreferenceInfo` and both `CorePreferenceValue` variants) compare by value, so two equal-by-value instances are equal and hash alike. Lists compare element-wise, so a row is judged by the options it holds rather than by which list instance holds them
- Showcase: the calculator's display preferences (UX design doc, Appendix C) with deep-link buttons to Fractional resolution and to the last row

### 📐 Design notes

Built to Figma `62481:79132` ("Settings page"), which differs from the ticket's
description: rows carry no chevron, the option sheet marks its choice with a
check rather than a radio, and a choice is committed with a sticky Update
button. The deep-link mark has no design of its own. The option sheet's back
button uses `CoreIcons.arrowLeft`, as the design system has no chevron icon.

### 🧪 Tests

- Widget: an option reports nothing until Update commits it; a `selectedOptionId` matching no option cannot be committed; a pick the user made survives the same preference changing elsewhere, including when they land back on the value the sheet opened with; back leaves the preference untouched; the info button swaps Update for the explanation without changing the sheet's height, and needs both a title and a description; Update is disabled with nothing selected, commits the pick and dismisses the sheet, and stays disabled for a sheet opened on an id matching no option; `initialKey` lands on a row the fixture proves starts off-screen; an unknown key opens the list; the sheet does not update its own rows; a single-option row opens nothing
- A11y: rows, the back button, the info button, option rows and Update all meet tap target, label and contrast guidelines in light and dark; an option row is announced as a button and as selected, and the decorative tick is excluded from semantics so it is not announced twice
- Goldens: `core_preferences_sheet_{light,dark}.png` and `core_preference_option_sheet_{,info_}{light,dark}.png`

## [0.25.0] - CoreValueEditorSheet gains a single-value mode

### ✨ New

- **CoreValueEditorSheet**: `CoreValueEditorSheet.singleValue` /
  `showSingleValue` edit one labelled value with an optional unit — the sheet
  the calculator opens behind a dependent-key pill (sheet size, rate, waste,
  density) — committing a `CoreValueEditorResult` and reporting through
  `onSaved(String value, String? unit)` (CA-1040).
  - Both modes share one widget and one keyboard wiring: internally the sheet
    is a list of fields, and single-value is a one-element list.
  - New `unit` seeds the unit a commit reports when the user never taps the
    unit row. Single-value only — a debug assert rejects it on the
    multi-column constructor, where nothing would read it.
  - A unit key differs by mode: single-value records the selection and reports
    it separately, while multi-column keeps spelling it into the value the way
    `47.24in` does, since `SizeEntryResult` carries no unit. This covers the
    keyboard's own unit column (Yards/Feet/Inch) as well as the `unitOptions`
    row — it cannot be hidden, so it follows the same rule. Its `/` key, which
    exists to compose compound units inside the text, is ignored in
    single-value mode. The two controls report different vocabularies: the row
    gives back one of your `unitOptions`, the column its own label.

## [0.24.0] - CoreValueEditorSheet: the size entry sheet becomes public

### ⚠️ Breaking changes

- **CoreGeometryArea**: `CoreSizesTableData` gains required-with-`onSaved`
  `addResultLabel` and `editResultLabel`, which name the entry sheet's commit
  key (CA-1040). They are separate from `addLabel` / `editLabel`, which title
  the sheet: the design's sheet reads "Edit size" while its key reads "Update".
  - Migration: add both to every `CoreSizesTableData` that sets `onSaved`. A
    debug assert names the omission.
- **CoreValueEditorSheet**: `resultLabel` is required, replacing the widget's
  hard-coded `'Add'` / `'Update'`. Reachable through the deprecated
  `SizeEntryBottomSheet` typedef, so existing callers must supply it.
  `unitGroupLabel` is likewise required whenever `unitOptions` is set — this
  package ships no user-facing English.
- **CoreGeometryArea**: `CoreSizesTableData.unitOptions` and `unitGroupLabel`
  replace the entry sheet's hard-coded `m` / `cm` / `mm` row. They are
  user-facing strings, so the package no longer ships a default: a table that
  does not supply `unitOptions` renders no unit row.
  - Migration: pass `unitOptions` and a localized `unitGroupLabel` on any
    table whose entry sheet should keep its unit row; a debug assert names the
    omission.
- **CoreKeyboard / CoreResultButton**: `customLabel` was declared and
  documented but never read, so `customResultLabel` had no effect and the
  result key always rendered its `resultType` — the commit key showed "=" where
  the design asks for "Update". It is now honoured and rendered verbatim,
  preserving sentence case ("Update", not "UPDATE"). This changes what every
  existing `customResultLabel` caller displays, with no code change on their
  side, so audit those call sites on upgrade. An empty `customLabel` still
  falls back to `resultType`. Its screen-reader hint no longer claims the key
  calculates a result when the caller named it something else.

### ✨ New

- **CoreValueEditorSheet**: `SizeEntryBottomSheet` is promoted out of
  `CoreGeometryArea`'s private parts and exported from the barrel (CA-1040).
  `SizeEntryBottomSheet` remains as a deprecated typedef for one release.
  - New `validator` rejects a value, showing the message beneath the offending
    field and keeping the sheet open; editing that field clears it.
  - The sheet now survives being rebuilt with a different number of `titles`,
    which it could not do while it was private and only ever opened as a modal.

## [0.23.0] - CoreGeometryArea renders several independently-configured tables

### ⚠️ Breaking changes

- **CoreGeometryArea**: the single-table parameters are replaced by
  `tables: List<CoreSizesTableData>`, so the calculator's detail panel can render
  the sizes, rates-and-waste and density tables together, each with its own
  callbacks (CA-1039)
  - Removed: `sizesTableTitles`, `sizesTableData`, `sizesTitleLabel`,
    `addSizeLabel`, `editSizeLabel`, `dragHandleLabel`, `onSizesReordered`,
    `onSizeDeleted`, `onSizeSaved`, and the `defaultSizesTitleLabel` /
    `defaultAddSizeLabel` / `defaultEditSizeLabel` / `defaultDragHandleLabel`
    constants
  - Migration: wrap the former arguments in a single `CoreSizesTableData`. Column
    titles become `CoreSizesColumn`s, `sizesTableData` becomes `rows`, and the
    `onSize*` callbacks lose their prefix — `onSaved`, `onDeleted`, `onReordered`.
    Also supply the new required `id`: unlike the rest it has no predecessor to
    map from, so it cannot be inferred from the old call — see ✨ New below
  - `CoreSizesTableData.title` is required and has no English default. Titles
    interpolate the result they describe (`'Sheet quantities for 180ft²'`), so
    they cannot be a package-level constant. This continues the 0.15.0 move of
    localization ownership to the consuming app
- **Affordances are now driven by their callbacks.** A table renders drag handles
  only when `onReordered` is given, allows swipe-to-delete only when `onDeleted`
  is given, and shows the add action only when `addLabel` is set, which in turn
  needs `onAdd` or `onSaved` to act on. Previously drag handles and the add
  action rendered unconditionally and a swipe was always armed, even with no
  callback to receive it
  - Migration: a table that should stay reorderable or deletable must pass those
    callbacks explicitly

### ✨ New

- `CoreSizesTableData` — one titled table: `id`, `title`, `columns`, `rows`,
  optional `addLabel` / `editLabel` / `dragHandleLabel`, and optional `onAdd`,
  `onSaved`, `onDeleted`, `onReordered`
  - `id` is a stable, locale-independent identity that must be unique among
    sibling tables. It keys the table's widget so state follows the table rather
    than its position when the list changes, and is deliberately separate from
    the display strings: two tables can legitimately share column headers (a
    rates and a waste table both showing `Per unit`), and a title changes
    whenever the result it interpolates does
- **Row actions**: a table with `onSaved` renders a pencil on every row and one
  with `onDeleted` renders a trash button, matching the detail-panel design. The
  pencil opens the same pre-filled entry sheet the row tap already opened; the
  trash calls `onDeleted` directly, as the swipe does
  - `editRowSemanticsLabelBuilder` / `deleteRowSemanticsLabelBuilder` build each
    button's label from its row, so a screen reader hears which row it acts on
    rather than ten identical `'Edit'`s. Required alongside their callbacks
  - Each button is a 48 dp tap target around a 20 px icon, clearing
    `androidTapTargetGuideline`, and claims horizontal drags that start on it so
    a swipe beginning on a button cannot delete by gesture
  - A table rendering both reserves 96 dp of row width, mirrored in the header.
    Wide tables scroll horizontally sooner: the four-column fixture now exceeds a
    412 dp surface where it previously fit
- `CoreSizesColumn` — one column of a table; currently its header title
- `CoreSizesTableData.onAdd` — when provided, the app owns the add flow and the
  built-in `SizeEntryBottomSheet` is not opened

### 🧪 Tests

- Widget coverage for independent per-table callbacks: swiping a row in a table
  without `onDeleted` deletes nothing, while the deletable table still reports
  its id
- Coverage for each affordance disappearing with its callback — hidden drag
  handles, hidden add action
- Each user-facing label is asserted alongside the callback that makes it
  reachable, so a nullable label cannot silently ship an unlabelled drag handle
  or a titleless entry sheet
- Golden and a11y fixtures moved onto shared table builders; the drag and delete
  goldens now pass the callbacks their affordances require

## [0.22.0] - Stable test keys on calculator keys, strip chips and dependent-key pills

### ✨ Features

- **CoreKeyboard**: every key carries a stable `Key` for Patrol and widget tests. Digits, operators, units and controls take `calc_key_<enum name>` (`calc_key_seven`, `calc_key_add`, `calc_key_feet`, `calc_key_clearAll`) from the new `DigitTypeX.testKey`, `OperatorTypeX.testKey`, `UnitTypeX.testKey` and `ControlActionX.testKey`; the result button carries `CoreResultButton.testKey` (`calc_key_result`). The key sits on the rendered button inside each `Core*Button`, so a button built on its own carries it too (CA-1044)
- **KeyType.testKey** (optional) and `KeyType.resolvedTestKey`: a function-key tile carries `testKey`, or `calc_key_<id>` (`calc_key_Length`) — on the strip and in the "View all" sheet alike
- **SuggestionData.testKey** (optional): a strip chip carries it, or the row's default — `CoreSuggestionArea.chipTestKey(index)` (`calc_strip_chip_0`) on the primary row and the toggle layout's single row, `CoreSuggestionArea.conversionChipTestKey(index)` (`calc_strip_conversion_0`) on the two-row layout's conversions row, so the rows never share a key. Element identity is unchanged: the label / value / unit / kind / index key that keeps a chip's tap highlight bound to its data now sits on a `KeyedSubtree` around the chip
- **CoreDependentKeyData.testKey** (optional): a pill carries it, or `CoreDisplayArea.dependentKeyTestKey(index)` (`calc_dep_pill_0`)
- Display area showcase: the Rate, Waste, O.C and Shown-as pills carry `calc_dep_pill_rate` / `_waste` / `_oc` / `_shown_as`

No behaviour or layout change: keys only.

### 🧪 Tests

- Keyboard: every digit, operator, control, unit (imperial and metric) and the result button is found by its key, a function key by `resolvedTestKey` with `testKey` winning over the id default, and a tap through the key fires the callback; a tile on its own and the "View all" sheet's tiles carry the same keys; the enum keys and `resolvedTestKey` are unit-tested
- Suggestion area: chips take the index default per row, the two-row conversions row its own prefix and the toggle layout's conversions list the single-row prefix; `testKey` overrides; a tap through the key accepts the suggestion; duplicates still get distinct keys
- Display area: pills take the index default; `testKey` overrides and a tap through it fires `onPressed`
- Goldens unchanged

## [0.21.0] - Calculator a11y: live regions and dependent-key pill hints

### ✨ Features

- **CoreSuggestionArea**: the area is a live region. Its semantics node is labelled with the suggestions on screen — the active list in `toggle`, both rows in `twoRows` minus the conversions row while `secondRowHidden` — so a screen reader announces a new rung or a fresh set of conversions without moving focus; each chip keeps its own node inside the region. `suggestionsSemanticsLabelBuilder(List<SuggestionData>)` (optional) builds that text; `CoreSuggestionArea.defaultSuggestionsSemanticsLabel` joins each suggestion's `semanticsLabel` — or label, value and unit — with commas (`Area: 220 ft², Cost: $84.25`). The placeholder is a live region too, so an emptied strip is heard as well (CA-1043)
- **CoreDisplayArea**: the value text is a live region — a computed result, a typed value or the `errorTitle` is announced when it changes. `CoreDependentKeyData.semanticsHint` is announced after a pill's label and says what a tap does (`Edits the rate`, `Changes how the pitch is shown`), the spoken counterpart of the trailing ✎ / ⇄ icon; no default, in line with the row holding no strings of its own
- **CoreButton**: `semanticsHint` passes through to the button's semantics node
- Display area showcase: the Rate, Waste, O.C and Shown-as pills carry hints

### 🧪 Tests

- Suggestion area a11y: the region carries the live-region flag and the joined chip text; the text follows a suggestion change, the toggle's active list and `secondRowHidden`; the builder overrides it; the placeholder is a live region; the existing guideline tests run against the new tree
- Display area a11y: the value node is a live region whose label follows the value, and the error title, on the same node; pills announce their hint
- Button: `semanticsHint` reaches the semantics node

## [0.20.0] - CoreKeyboard group swipe and CoreFunctionKeyBottomSheet reorder callback

### ✨ Features

- **CoreKeyboard**: a horizontal swipe on the function-key strip selects the previous (swipe right) or next (swipe left) group in `allGroups` through the existing `onGroupSelected`, wrapping at either end. One gesture selects exactly one group; a drag shorter than `CoreKeyboard.groupSwipeThreshold` (`space16`, 64 dp) is ignored, and a tap on a key never counts as a swipe — a swipe that starts on a key cancels that key's tap instead. The "View all" sheet stays the non-gesture equivalent (CA-1038)
- **CoreKeyboard**: `onGroupsReordered` and `reorderSemanticsLabelBuilder` pass through to the built-in "View all" sheet. The keyboard keeps a rebuild hook rather than an order, so when the consumer applies a reorder — as a new `allGroups` list or in place — the sheet that is still open re-renders in the new order. Both indices reported by the callback are in range for `allGroups`
- **CoreFunctionKeyBottomSheet**: `onGroupsReordered(int oldIndex, int newIndex)` reports a drag once the group is dropped; `newIndex` is already the final index, so `groups.insert(newIndex, groups.removeAt(oldIndex))` applies it. The sheet no longer keeps a private copy of the order — it renders `groups` as given, so the stored preference is the single source of truth. Drag handles render only when the callback is set, so a read-only sheet offers no gesture it cannot honour
- **CoreFunctionKeyBottomSheet**: `reorderSemanticsLabelBuilder(groupLabel)` replaces the hard-coded drag-handle label; `defaultReorderSemanticsLabel` keeps the previous English string when the builder is omitted
- Showcases: the keyboard sheet applies reorders to its group list; the display-area and suggestion-area calculators now track the swiped group and apply reorders, so the strip follows the gesture

### ⚠️ Behaviour change

- **CoreFunctionKeyBottomSheet** without `onGroupsReordered` shows no drag handles and cannot be reordered. Previously the handles were always shown and dragging reordered a private copy that no consumer could read back — a reorder that was lost on the next rebuild. Wire the callback to keep the handles

### 🧪 Tests

- Keyboard: swipe left / right select the neighbouring group exactly once, wrap at both ends, a key tap never swipes, a swipe that starts on a key cancels the tap and the key's action, a sub-threshold drag is ignored, a single group ignores swipes; the "View all" sheet forwards the reorder and the handle label and re-renders in the consumer's new order while open
- Sheet: the drop reports `(oldIndex, finalIndex)` and the rendered order stays the consumer's; a host that applies the callback renders the new order; no handles without the callback; the handle label defaults to the previous string and follows the builder
- Goldens: the sheet golden wires the callback so the handles stay and the image is byte-identical; keyboard goldens unchanged

## [0.19.0] - CoreDisplayArea dependent-key row

### ✨ Features

- **CoreDisplayArea**: `dependentKeys: List<CoreDependentKeyData>` renders a row of pills under the value instead of the single `dependentKeyLabel` / `dependentKeyValue` pair, because an answer can depend on more than one assumption at once — a cost shows `Rate` and `Waste` together (CA-1037)
  - **`CoreDependentKeyData { label, value, kind, onPressed, semanticsLabel }`** with **`CoreDependentKeyKind { editable, toggle, offer }`**: `editable` opens an editor for an assumption and carries the ✎ icon; `toggle` respells the value on screen (`Shown as: in/12in`) and carries the new ⇄ `CoreIcons.swapHorizontal` icon; `offer` is a one-time rewrite (`Re-input 38.30° as 38°30′`) with no icon and a space instead of a colon, so it reads as a sentence
  - The row is end-aligned and scrolls horizontally with the trailing pill anchored in view when the pills outgrow the width; pills are separated by `space2`
  - Each pill is a `CoreButton` exposing `button: true` with its label (or the consumer's `semanticsLabel`), drawn with a 1 px `lineMid` hairline rather than the secondary button's 2 px outline, as in the Figma Dependent Key Chip spec (`66225:151236`); the row holds no default strings, in line with the 0.15.0 localization rule
  - `resolvedDependentKeys` (`@visibleForTesting`) exposes the list `build` renders, so tests assert the adapter without reaching into the widget tree
- **CoreIcons.swapHorizontal** (`Icons.swap_horiz`) added for the toggle pill
- **CoreButton**: optional `borderColor` and `borderWidth` override the variant's border in every state (`null` keeps the variant's own), plus `CoreButton.hairlineBorderWidth` (1 px) for chip-style edges such as the dependent-key pill
- Display area showcase: a **Cost** key prices the current Area and shows `Rate` + `Waste` editable pills that recompute the cost on tap; the Pitch result carries a `Shown as` toggle that cycles `in/12in` → degrees → grade

### 🔧 Fixes

- **CoreButton**: a raised secondary button (`variant: secondary` with `shadows`) painted its card `buttonInverse` — white — in the dark theme too, so the dependent-key pill's `textBody` / `textDark` text was near-invisible on it (contrast 1.47:1). In dark mode the card now takes the same elevated `backgroundGrayLight` surface the social variant already uses; the light theme is untouched. Surfaced by the new pill contrast test; the old single pill had the same defect

### 🔧 Deprecations

- **CoreDisplayArea**: `dependentKeyLabel`, `dependentKeyValue` and `onPressedDependentKey` are deprecated. They still render — as one `editable` pill appended after `dependentKeys` — so existing callers get a deprecation warning only; the adapter is removed in the next minor release

### 🧪 Tests

- Widget tests: the row renders every pill with its label and value; kind-specific trailing icons (✎ / ⇄ / none) and offer punctuation; per-pill `onPressed`; `button` semantics with the default and the overridden label; a disabled pill without `onPressed`; the row anchors its trailing pill in view and scrolls the leading pills in; the adapter appends the legacy pill and `resolvedDependentKeys` reflects both sources; the value section shows for pills alone
- A11y: pills meet label and contrast guidelines in light and dark; each kind is announced with its own label
- Goldens: `display_area_dependent_keys_{light,dark}.png` (cost result with `Rate` + `Waste`, a `Shown as` toggle and an offer overflowing the width), viewport scoped to the collapsed display area. The existing dependent-key goldens (`more_than_two_rows`, expansion stages) migrated to `dependentKeys` and are byte-identical

## [0.18.0] - CoreSuggestionArea two-row layout

### ✨ Features

- **CoreSuggestionArea**: new `layout` parameter — `CoreSuggestionLayout { toggle, twoRows }`, default `toggle` so existing callers compile and render unchanged (CA-1035)
  - `twoRows` shows both lists at once: `aiSuggestions` on row 1 (the rung that fired), `conversionSuggestions` on row 2, no AI / conversion toggle. Each row keeps its own `+N` overflow chip and expands on its own; a single non-empty list renders as a single row rather than an empty shelf. This is the calculator's default (prototype `strip: 'tworow'`); the toggle layout survives behind the app's "Strip layout" preference
  - `secondRowHidden` (default `false`) folds the conversions row away so the display area's dependent-key band can take the space. The fold is an `AnimatedSize` over the new public `CoreSuggestionArea.animationDuration` (300 ms — the display area's stage timing, so the two surfaces move together); a hidden row is collapsed if it was expanded, and with only conversions present the placeholder shows. Ignored in `toggle`
  - `onExpandedChanged` reports `true` while either row is expanded and `false` once both are collapsed; a suggestion or layout change collapses both rows, as before
  - `conversionsExpandToggleSemanticsLabelBuilder` / `conversionsCollapseToggleSemanticsLabel` (optional) give the conversions row its own overflow semantics labels so a screen-reader user can tell the two rows' `+N` controls apart; they fall back to the shared labels
  - the conversions row is visibly secondary, as in the calculator prototype's two-row strip: a leading tag (`CoreIcons.ruler` + `conversionsRowTagLabel`, default `'as'`, decorative) says "conversion" once, and every chip on the row is a value-only `CoreChipSize.mini` — `as  264in  7.33yd` under `Area: 410.67ft²  Cost: $84.25`. The row is a semantics container labelled `conversionsRowSemanticsLabel` (default `'Convert to other units'`); both strings are overridable per locale. The `toggle` layout keeps full-size labelled conversion chips
- **CoreChip**: gains `CoreChipSize.mini` — the large chip's page-background surface and `lineMid` outline at the medium chip's padding, no shadow, value and unit in `bodyMediumSemiBold` instead of the heavy unit. `CoreChipTheme.onPageSurface(size)` names the large/mini surface rule, and the chip's text styles now resolve through `CoreChipTheme.labelStyle` / `valueStyle` / `unitStyle` (`unitFontWeight` = w800) so a size can vary them
- Suggestion area showcase gains a "Two rows" switch and a "Hide conversions row" switch above the strip; two rows is the showcase default. Chip showcase gains a mini chips row

### 🧪 Tests

- Widget tests: default layout is `toggle`; two rows render both lists with no toggle and the conversions row below the primary row; single-list two-row renders one row; `secondRowHidden` folds the row away and back, animates over the shared duration rather than snapping, shows the placeholder when only conversions exist, and is ignored in `toggle`; independent per-row overflow with `onExpandedChanged` aggregation; a suggestion change or a runtime layout change collapses both rows; hiding the conversions row while it is expanded reports collapsed and brings it back collapsed, and reports nothing while the primary row is still open; the conversions row falls back to the shared overflow labels
- Widget tests: the conversions row renders one tag then value-only mini chips below the full-size row, `conversionsRowTagLabel` is configurable, and the toggle layout keeps full-size labelled conversion chips
- A11y: both rows meet tap-target, label and contrast guidelines in light and dark; no toggle is announced in two-row mode; each row announces its own overflow controls; the conversions row announces its group label (configurable) and not the decorative tag, and a value-only chip still announces its value and unit
- CoreChip: mini renders at the medium height; theme tests for the mini padding, surface, outline, focus fill and semibold value/unit against the heavy unit of the other sizes, in light and dark
- Goldens: `suggestion_area_two_rows_{light,dark}.png` (deterministic + predictive over an `as` tag and three mini conversions), viewport scoped to the two rows; `core_chip_outline_{light,dark}.png` gains a solid mini chip; every other suggestion-area golden verified byte-identical

## [0.17.0] - CoreSuggestionArea suggestion kinds, bind styling, localisable toggle label

### ⚠️ Breaking changes

- **CoreSuggestionArea**: `toggleSemanticsLabel` is now a **required** parameter. The AI / conversion toggle's screen-reader label (`'Toggle suggestion mode'`) was the last hard-coded semantics string in `suggestion_area/`; like the sibling `expandToggleSemanticsLabelBuilder` and `collapseToggleSemanticsLabel` it has no English default, so a user-facing string cannot reach the screen without passing through the consuming app's localization layer (CA-1036)
  - Migration: `toggleSemanticsLabel: AppLocalizations.of(context).toggleSuggestionMode`

### ✨ Features

- **SuggestionData**: gains `kind` — `SuggestionKind { deterministic, predictive, bind, conversion, memory }`, default `predictive` — so the app can attach the right accept behaviour without re-deriving it from label text, and an optional `semanticsLabel` that overrides the chip's announced text (`'12.57yd²'` → "Convert to 12.57 square yards"). A suggestion update that only swaps a `kind` or `semanticsLabel` now also collapses an expanded area (CA-1036)
- **CoreSuggestionArea**: a `SuggestionKind.bind` offer renders with the dashed offer outline and a trailing `bindSuffix` (default `'?'`, overridable per locale) appended to its last text segment — `Height: 8ft ?` — because accepting a bind relabels an existing chip instead of adding a result, and the look says so. The looks follow the Figma Suggestion Strip Chip spec (`66225:151222`): a `deterministic` rung renders with the 2 px `lineHighlight` outline, a `memory` recall with a leading `CoreIcons.history` icon (an empty `label` shows the value alone), and the bind chip keeps the strip's plain fill
- **CoreChip**: gains `outline` (`CoreChipOutline { solid, dashed, highlight }`, default `solid`) and `semanticsLabel`. The dashed outline reuses `CoreDashedBorderDecoration` (0.16.0) as the chip's `foregroundDecoration` over the chip's usual fill, with the solid border painted transparent so the chip measures the same and the stroke following the focus border width; `CoreChipTheme.dashedOutline(outline:, isFocused:, colors:)` resolves it. The highlight outline is a solid `lineHighlight` border at the focus width (`CoreChipTheme.borderWidthFor(outline:)`), with the padding giving the extra width back so the chip measures the same
- Suggestion area showcase: digits typed with no function key start an unnamed entry, and the strip offers `bind` chips for the dimensions still missing (prototype off-script rule); Area suggestions are tagged `deterministic`, conversions `conversion` with spoken semantics labels

### 🧪 Tests

- Suggestion area widget tests: default kind, bind outline + suffix (value and unit placement, custom suffix), solid kinds unchanged, bind accept callback, `semanticsLabel` override, custom toggle label, and kind-only change collapsing an expanded area; a11y tests for the bind chip's tap target, label, contrast and announced text in both themes
- CoreChip widget tests: default solid outline, dashed and highlight chip text, `semanticsLabel` override, and theme resolution for the dashed chip's unchanged fill and transparent border, the highlight border colour, width and state priority, and the focus stroke width in light and dark
- Suggestion area widget tests: deterministic renders the highlight outline; memory renders the history icon and hides an empty label
- Goldens: `suggestion_area_bind_{light,dark}.png` (bind offer beside a deterministic chip) and `core_chip_outline_{light,dark}.png` (highlight, solid and dashed at large, dashed at medium), viewport scoped to one chip row; existing suggestion area and chip goldens are byte-identical

## [0.16.0] - CoreCalculatorChip result, dashed and error variants + long-press

### ✨ Features

- **CoreCalculatorChip**: three new `CoreCalculatorChipType` variants for the calculator tape, so the app no longer has to borrow `disabled` for an answer or hand-build a chip for an error (CA-1034)
  - `result` — filled chip for an answer the app computed (prototype: outlined = typed, filled = computed). Shares the muted grey pair of `disabled` by design (prototype `.t-result`) but stays interactive so a long-press can open provenance
  - `dashed` — dashed `outlineFocus` outline over `backgroundBlueLight` for a bind offer ("Height: 8ft ?") or a chip being edited in place; text and factor keep the editable teal
  - `error` — `alertRed` fill inside a new `alertRedOutline` stroke (`red200` light / `red700` dark, the Figma spec's error border) with a regular-weight `textDark` value for the dimension-error chip that backspace repairs
  - `editable`, `dashed` and `error` carry `CoreShadows.small` as in the Figma Calculator Chip spec (`58781:24269`); the filled `disabled`, `active` and `result` chips stay flat
  - `onLongPress` fires for every variant except `disabled`; `longPressSemanticLabel` is exposed as the semantics long-press hint only while the callback is set, so screen readers never announce an action that is not there
  - `CoreCalculatorChipTheme.dashedOutline(type:, colors:)` resolves the dashed decoration (null for every other type); the solid border is painted transparent at the same width so all six variants measure the same
- **CoreDashedBorderDecoration**: new shared `Decoration` for dashed rounded outlines, applied as a container's `foregroundDecoration` so the solid `BoxDecoration` border stays untouched
- **AppColorsExtension**: new `alertRedOutline` token (`red200` light / `red700` dark) for the stroke around an `alertRed` surface
- Calculator chip showcase regrouped by tape meaning (typed / computed / tentative / error) with a long-press provenance demo

### 🧪 Tests

- Widget tests: tap and long-press gating per variant, long-press semantics action + hint (present with the callback, withheld without it and when disabled), dashed outline resolved only for `dashed`, and token resolution for the three new variants in light and dark; text contrast checked for the new variants in both themes
- Decoration unit tests for equality, step interpolation and painting
- Goldens: the single light golden is replaced by light + dark goldens covering all six variants

## [0.15.0] - Localization ownership moves to the consumer

### ⚠️ Breaking changes

- **KeyType / GroupNameType**: both gain a required `id` — a stable, locale-independent identifier separate from the displayed `label`. `GroupNameType` equality and `hashCode` now key on `id` alone, so a group stays the same group (and the same `Map` key) when the app switches locale and re-renders its label. `KeyType.groupName` is documented as holding the group's `id` (CA-898)
  - `onKeyTapped` is unchanged: it already hands over the whole `KeyType`, so consumers read `key.id` for domain logic and `key.label` only for display
  - Migration: pass `id` at every `KeyType` / `GroupNameType` call site. Using the existing English label as the `id` keeps current domain matching working with no other change
  - `GroupNameType.id` must be non-empty and unique among sibling groups — equality depends on nothing else, so a shared `id` collapses two groups into one `Map` key. The constructor asserts against the empty string, the shape a missed migration takes
- **CoreDisplayArea**: `closeSemanticLabel` and `historyPlaceholder` are now **required**. The English defaults (`'Close'`, `'Here will show what you type'`) and the `defaultCloseSemanticLabel` / `defaultHistoryPlaceholder` constants that exposed them are gone, so a user-facing string can no longer reach the screen without passing through the consuming app's localization layer (CA-654)
  - Migration: pass localized strings at every call site, e.g. `closeSemanticLabel: AppLocalizations.of(context).closeButton`. Callers that relied on the constants for test assertions should assert against their own localized value instead

### 🧪 Tests

- Display-area widget, golden, and a11y call sites updated to pass both strings explicitly; goldens are byte-identical since the default text is unchanged
- `GroupNameType` identity tests: equal across differing labels, unequal across differing ids, still resolving as a `Map` key when the label is localized, and an empty `id` rejected at construction
- `KeyType` identity test: `id` is independent of the displayed `label`

## [0.14.1] - Dark-theme colour audit: switch contrast, tooltip theming, AppColorsExtension dedup

### 🔧 Fixes

- **CoreSwitch**: the normal (non-error) inactive thumb fill moves from `lineDarkOutline` to `iconGrayMid` so it clears WCAG 1.4.11 (3:1 non-text contrast) against the track in both `CoreTheme.light()` and `CoreTheme.dark()`; the error-state thumb is unchanged (F10 in the dark-theme colour audit)
  - `_getInactiveThumbColor` now delegates to `_getBorderColor` instead of duplicating its body
- **CoreTooltip**: theme-dependent colours and typography are captured in `_showTooltip()` from the widget's declaring context and threaded into the overlay, instead of being re-resolved against the root navigator's overlay context. A tooltip inside a locally themed subtree (e.g. a `Theme(data: CoreTheme.dark())` wrapper under a light `MaterialApp`) now renders with its local theme. This matches Flutter's own `Tooltip`, which also resolves theme values at show time (F7 in the dark-theme colour audit)

### 🔧 Internal

- **AppColorsExtension**: `create()` / `createDark()` now delegate to `CoreTheme.lightAppColors()` / `CoreTheme.darkAppColors()` instead of holding a second copy of the token map. Output is unchanged (F11 in the dark-theme colour audit)

### 🧪 Tests

- `test/theme/theme_extensions_test.dart` pins `AppColorsExtension.create()` / `createDark()` field-for-field against `CoreTheme.lightAppColors()` / `darkAppColors()`, and asserts the dark factory returns the dark palette rather than the light one
- Switch goldens: a dark golden is added (`switch_component_dark.png`) and the light golden is refreshed for the new inactive-thumb colour
- `CoreTooltip` gains a regression test for the locally-themed-subtree case

## [0.14.0] - CoreDivider hairline rule

### ✨ Features

- **CoreDivider**: new 1px hairline rule that replaces the hand-tokened Material `Divider` call sites in the consuming app (the search-results end-of-results footer and the auth pages' "or" separators), which each re-applied `thickness: 1` + `lineLight` with private constants (CA-1016)
  - Exactly `CoreDivider.thickness` (1px) tall with no built-in whitespace — unlike Material's `Divider` and its default 16px `height`, vertical rhythm stays at the call site as `CoreSpacing` tokens; in a `Row` via `Expanded` the rule adds no vertical extent, so the label-separator row is sized by the text alone
  - Color defaults to the theme extension's `lineLight`, so the rule tracks `CoreTheme.light()` and `CoreTheme.dark()`; `color` overrides it for surfaces that need a different line token
  - Every Material `Divider` parameter is pinned — including `radius: BorderRadius.zero` — so a consuming app's ambient `DividerThemeData` cannot restyle the rule
  - `indent` / `endIndent` inset the rule from either edge; pass `CoreSpacing` tokens
  - `resolvedColor(context)` (`@visibleForTesting`) exposes the color `build` paints, so tests assert color resolution without reaching into the widget tree
  - Purely decorative: exposes no semantic node, matching Material's `Divider`
  - Defaults are derived from the two consumer call-site families, not measured from Figma directly; CA-1016 names the pagination-footer frame (`65869:151824`) as the design source for review cross-checking
- Divider showcase screen added to the example catalogue (full-bleed, inset, custom color, label separator, end-of-list footer)

### 🧪 Tests

- Widget tests pin the 1px-tall/full-width geometry, the text-only row height and centering in the label-separator `Row`, and color resolution across both themes plus the explicit override
- A11y test pins the purely-decorative contract — no announceable semantics node — in light and dark
- Goldens for the three rule variants (full-bleed, inset, `lineMid` override), light + dark

## [0.13.1] - CoreSearchBox exposes test keys on the inner text field and clear button

> Version note: 0.13.1 is a deliberate patch even though the change is a Feature — it is additive-only, and 0.14.0 is already claimed by the open CA-898 (#158) and CA-654 (#157) branches. Whichever of #157/#158/#159 merges last reconciles the version headers.

### ✨ Features

- **CoreSearchBox**: exposes `CoreSearchBox.textFieldKey` (`core_search_box_text_field`) on the inner text field and promotes the existing clear-button key to `CoreSearchBox.clearButtonKey` (`core_search_box_clear_button`, string unchanged), so app widget tests can target both with `find.byKey` instead of fragile `find.byType(TextFormField)` descendant finders. Both keys are shared statics, matching `CoreInputChip.removeButtonKey` — scope with `find.descendant` when a screen renders more than one search box (CA-952)

### 🧪 Tests

- Widget tests pin both key strings, assert the keyed widget is the single rendered text field, and pin the shared-static behavior across two instances; the suite migrated to the shared `buildTestApp` harness with `CoreTheme.light()` and every finder now goes through the key constants

## [0.13.0] - CoreDateFilterChip active pill reuses the CoreInputChip primitive

### ✨ Features

- **CoreInputChip**: adds `removeOnChipTap` (default false) — when true, tapping anywhere on the chip invokes `onRemove` and the whole chip is exposed as a single semantic button labeled with `removeSemanticLabel`; the close (×) icon stays visible as the removal affordance but is no longer a separate tap target (CA-830)

### 🔧 Changes

- **CoreDateFilterChip**: the active pill is now a `CoreInputChip` with whole-chip tap-to-remove instead of a hand-built container, so it adopts the chip family's visual treatment (pill radius, `chipGrey` background, semibold label, size-20 close icon). Consumers with goldens of the active pill will see pixel drift and should regenerate (CA-830)

### 🧪 Tests

- Unit + semantics tests for the whole-chip tap-to-remove mode (tap anywhere removes, single button node, icon stays, no-op without `onRemove`); default-mode chip goldens are byte-identical
- CoreDateFilterChip active-pill goldens regenerated (light + dark)

## [0.12.0] - CoreAppBar

### ✨ Features

- **CoreAppBar**: new top app bar that implements `PreferredSizeWidget`, so it drops straight into `Scaffold.appBar` (CA-823)
  - Separating shadow comes from `CoreShadows.medium` via `BoxDecoration`, with Material elevation held at zero, so the shadow is drawn exactly once instead of doubling
  - `CoreAppBarElevation { none, shadow, material }` covers the un-shadowed bar, the CoreShadows bar, and surfaces that must match a Material-elevated sibling
  - **`padding` is additive to `preferredSize`** (`preferredSize.height == height + padding.vertical`), so padding never shrinks the content box. This is the failure mode behind the 48x40 tap target in CA-822; the constructor also asserts `height >= CoreSpacing.space12` (48) so leading and action tap targets can always meet the 48x48 guideline
  - `height` defaults to `CoreSpacing.space14` (56) — measured from the consuming app, where 56 is the preferred size of 9 of the 12 existing bars (`HeaderRow` uses 64; the two estimation bars use an off-grid `kToolbarHeight + 5`). The class doc carries a caveat that Figma's reusable "Action Bar" component instead measures 64 total with t8/b8/l4/r16 baked-in padding, so CA-823 migration sites should pass `height`/`padding` explicitly rather than treating the code-derived default as spec-confirmed
  - `decorationShadow` (`@visibleForTesting`) exposes the shadow the bar's decoration paints, resolved from `elevation` and consumed by `build` itself, so tests assert elevation behavior without reaching into the widget tree
  - `scrolledUnderElevation` is held at zero in every mode, so the bar does not darken or re-tint when content scrolls under it
  - Accepts an arbitrary `title` widget (custom rows, icon clusters) or a `titleText` convenience styled `titleMediumSemiBold` in `textHeadline`; supplying both asserts
  - Colors resolve from the theme extension (`pageBackground`, `textHeadline`, `iconDark`), so the bar tracks `CoreTheme.light()` and `CoreTheme.dark()`
  - `implyLeading` defaults to **false**, so the bar never sprouts a Material back button just because the route is poppable — the app bar design has no back button. `leading` is rendered independently of the flag, so an explicit close/back icon is never silently dropped
  - Holds no user-visible strings — `leading` and `actions` pass their own `semanticLabel` through, keeping localization in the consuming app

### 🧪 Tests

- Widget tests: preferred-size arithmetic, both asserts, elevation modes, theming fallback and override, action rendering and callbacks, and leading behaviour over a real pushed route (no implied back button by default, opt-in via `implyLeading`, explicit `leading` rendered regardless)
- Golden tests: five bar shapes (flat/no-shadow, custom title row, back button with project title, Material elevation, plain title) in both light and dark, with the viewport scoped to each bar's own `preferredSize` so every golden contains exactly the bar and no empty body space
- A11y tests: tap-target and label guidelines in both themes, including at the minimum permitted height
- Title contrast is asserted from the resolved tokens rather than sampled pixels; the pixel-sampling guideline reads the AppBar title's antialiased glyph edges and reports a blend of text and background rather than the token colors

## [0.11.2] - Keep CoreMultiSelectSheet visible above the keyboard

### 🔧 Fixes

- **CoreMultiSelectSheet**: the sheet now pads itself by the keyboard's view inset and lets the item list shrink, so the search field, list, and action buttons stay visible above the keyboard while the user types (CA-842)

### 🧪 Tests

- Widget test: presents the sheet through `CoreQuickSheet.show` (the real presentation path), simulates the keyboard opening, and asserts the search field, list items, and Apply button all sit above the keyboard
- Golden tests: keyboard-open sheet in both light and dark themes

## [0.11.1] - CoreBottomNavBar action button semantic label

### 🔧 Fixes

- **CoreBottomNavBar**: adds `actionButtonSemanticLabel` parameter — when provided, the trailing circular action button is wrapped in a `Semantics` node so screen readers can announce it; when null (default) behavior is unchanged (backward compatible, no golden change)

### 🧪 Tests

- Semantics test: verifies label and `isButton` flag appear on the trailing button's semantics node
- A11y test: confirms the labeled trailing button meets tap-target and label guidelines in both light and dark themes

## [0.11.0] - Parameterize CoreBottomNavBar for 2–4 tabs

### ✨ Features

- **CoreBottomNavBar**: now accepts 2–4 tabs (previously required exactly 4)
  - Assert updated to `tabs.length >= 2 && tabs.length <= 4`
  - Layout computation derives tab-row and nav-bar base widths dynamically from `tabs.length`, so pill, active-tab, and inactive-tab proportions are correct for any supported tab count
  - 2-tab design verified against Figma spec (CA-874)
  - Inactive tab icons corrected from `iconGrayMid` to `iconWhite` for contrast on dark track
  - Active tab label uses `textLink` token (semantic fix; same hex value in all themes)
  - Existing 4-tab layout unchanged; goldens regenerated for icon color fix

### 🧪 Tests

- Boundary assert tests: rejects < 2 tabs and > 4 tabs
- 2-tab rendering tests: active label only visible, correct icon count
- 2-tab interaction test: tap second tab fires `onTabSelected(1)`
- New golden: `core_bottom_nav_bar_2tab_default.png`

## [0.10.2] - Accessibility

### ✨ Features

- **CoreInputChip**: add optional `removeSemanticLabel` for a localizable remove-button announcement; when null, keeps the default `'Remove <label>'` English label

## [0.10.1] - Dark-mode contrast fixes

### 🔧 Fixes

- **Accessibility / Dark mode**
  - **CoreButton (social variant)**: background changed from `buttonInverse` (gray25 — near-white) to `backgroundSecondaryDark` in dark mode, preventing invisible content when text and icon tokens also resolve to near-white
  - **DimensionCard**: same background-swap fix applied; card surface is now `backgroundSecondaryDark` in dark mode instead of `buttonInverse`
  - **SizeCard**: same background-swap fix applied; card surface is now `backgroundSecondaryDark` in dark mode instead of `buttonInverse`
  - All three fixes mirror the existing `CoreSelectButton` dark-mode guard pattern; contrast ratios now meet WCAG AA (≥ 4.5:1 for text, ≥ 3:1 for UI components)

### 🧪 Tests

- Social button: WCAG contrast a11y test + light & dark golden tests
- DimensionCard / SizeCard: WCAG contrast a11y tests added to `core_geometry_area_a11y_test.dart`
- Dark-mode golden tests added for `CoreGeometryArea` (collapsed and expanded)

## [0.10.0] - Search & Filter Components

### ✨ Features

- **UI Components**
  - **CoreDateFilterChip**: Filter chip for a date-range filter. With no selection it renders a plain `CoreFilterChip` that opens a `CoreDateRangeSheet` on tap; with a selection it renders an active pill showing the formatted range with a clear ×. Surface-agnostic: each caller supplies its own label, accessibility labels, and widget keys.
  - **CoreDateRangeSheet**: Modal bottom sheet for picking an inclusive, whole-calendar-day `DateRange`. Offers predefined ranges (Today, Last 7 days, Last 30 days, This month) plus a Custom range option that opens `CoreDatePicker` twice — once for the start date, once for the end date. Resolves with the chosen `DateRange`, or `null` on cancel/dismiss.
  - **CoreMultiSelectSheet**: Modal bottom sheet body for selecting multiple values from a searchable list of `{id, label}` items. The caller supplies the (already filtered) list and reacts to search and apply callbacks; present it with `CoreQuickSheet.show`.
  - **DateRange**: Value type representing an inclusive calendar-day range, shared by the date filter components.
  - All three components ship with showcase screens, widget tests, accessibility tests, and light + dark golden tests.

## [0.9.1] - Dart 3.8 compatibility patch

### 🔧 Fixes

- **Dependency constraints loosened for Dart 3.8 compatibility**
  - `flutter_svg`: `^2.3.0` → `^2.2.3` — 2.3.0 requires Dart ≥3.9.0; 2.2.3 is the last release compatible with Dart 3.8. No coreui APIs from 2.3.0 are used.
  - `lottie`: `^3.4.0` → `^3.3.1` — same reason; only `Lottie.asset()` with stable params is used.
  - `ripplearc_linter` moved from `dependencies` to `dev_dependencies` — the linter has no runtime role and should never have been a transitive dependency for consumers; this was causing `analyzer ^8.4.0` to cascade to every app using coreui, breaking build tooling on Dart 3.8.

## [0.9.0] - Dark theme

### ✨ Features

- **Dark Color Tokens**
  - 9 dark token classes mirroring each light class (`DarkBackgroundColors`, `DarkTextColors`, `DarkIconColors`, `DarkBorderColors`, `DarkTabColors`, `DarkButtonColors`, `DarkInputColors`, `DarkSelectColors`, `DarkStateColors`) — all colors sourced from the Figma dark-mode palette
  - `CoreTheme.dark()` now returns a fully populated `ThemeData` with `brightness: Brightness.dark` and `scaffoldBackgroundColor` mapped to `gray50`; both `AppColorsExtension` and `AppTypographyExtension` are switched to their dark variants automatically
  - `AppTypographyExtension.createDark()` — all 19 text styles substituted with `CoreDarkTextColors.*` (gray25 for headlines, gray100 for titles, gray300 for body); components using `typography.someStyle` without `.copyWith` now render correctly in dark mode

### 🔧 Fixes

- **Accessibility**
  - `SingleItemSelector` modal title: uses `.copyWith(color: colors.textHeadline)` so text stays visible on the dark scaffold (was gray900 on gray900 — 1:1 contrast)
  - `SingleItemSelector` item text: uses `.copyWith(color: colors.textBody)` to ensure list items remain legible in dark mode
  - `CoreSelectButton` selected tab: text color switches to `textInverse` (gray900) when tab background is `tabsHighlight` (orient300), resolving the 1.6:1 contrast failure in dark mode
- **CoreLetterAvatar**: replaced `Image.asset` with a `BoxDecoration`-based `Container` wrapped in `AspectRatio(aspectRatio: 1.0)`; fixes `Semantics` label propagation that was blocked by `Image.asset` and correctly derives height from the available width constraint without a `RenderBox` infinite-constraint error

### Tests

- `CoreDatePicker Visual Regression - Dark` golden added — verifies header background (`blue900`), selected day fill (`orient200`), and month row text under `CoreTheme.dark()`
- Dark-mode goldens added for color tokens, letter avatar, and check row item; all light goldens refreshed against current Flutter SDK

## [0.8.0] - CoreInputChip

### ✨ Features

- **UI Components**
  - **CoreInputChip**: New non-toggleable input chip for displaying committed tokens (e.g. email addresses or tags) with a remove button.
    - Displays a text label in `bodyMediumSemiBold` with `TextOverflow.ellipsis` — safe inside `Wrap` rows and on narrow screens
    - Trailing close (×) button meets the 48 dp minimum tap-target requirement; tapping calls `onRemove`
    - `onRemove` is optional — omitting it hides the remove button entirely, enabling a read-only/locked-token display mode
    - Full accessibility support: chip container exposes a `Semantics(container: true)` node with the label text; remove button exposes a `Semantics(button: true)` node labelled `"Remove <label>"`; label `Text` is wrapped in `ExcludeSemantics` to prevent double-announcement
    - `CoreInputChip.removeButtonKey` static key for locating the tap target in tests
    - Widget tests, accessibility tests (both themes), and golden tests (light + dark, short label + email label)

## [0.7.2] - CoreCheckRowItem & CoreDatePicker

### Upgraded
- Flutter SDK bumped from `3.32.0` to `3.44.4`; Dart SDK constraint raised to `>=3.12.0 <4.0.0`.
- Gradle wrapper `8.13` → `8.14`.
- Android Gradle Plugin (AGP) `8.7.0` → `8.11.1`.
- Kotlin Gradle Plugin `2.1.0` → `2.2.20`.
- `flutter_lints` `^5.0.0` → `^6.0.0`.
- `flutter_svg` `^2.2.2` → `^2.3.0`, `lottie` `^3.3.1` → `^3.4.0`, `ripplearc_linter` `^0.4.0` → `^0.4.1`.
- Minimum supported iOS deployment target raised from `12.0` to `13.0` (example app).

### Fixed
- Fixed a drag-reorder regression in `CoreFunctionKeyBottomSheet` where migrating to Flutter's new `onReorderItem` callback (which now performs index correction internally) had left the widget's own manual index-correction logic in place, causing dropped items to land one position off from where the user released them.

### Changed
- Migrated `ReorderableListView`/`ReorderableListView.builder` usages (`_SizesTable`, `CoreFunctionKeyBottomSheet`) from the deprecated `onReorder` callback to `onReorderItem`, ahead of Flutter's planned removal of `onReorder`.
- Migrated widget tests off the deprecated `SemanticsNode.hasFlag`/`SemanticsData.flags` API to the new `flagsCollection` API, including the `isSelected`/`isEnabled` flags moving from `bool` to the new `Tristate` enum.
- `SingleItemSelector`'s bottom sheet item now wraps its `ListTile` in a `Material` widget with `Clip.antiAlias`, fixing the tap ripple/ink effect rendering outside the intended bounds.
- `CoreKeyboard`'s reveal/collapse `SizeTransition` migrated from `axisAlignment: -1.0` to `alignment: AlignmentDirectional.topStart`.

### Tests
- Existing `SingleItemSelector` widget tests now pass without framework exceptions
  after the `Material(clipBehavior: Clip.antiAlias)` wrapper fix.

## [0.7.0] - CoreCheckRowItem & CoreDatePicker

### ✨ Features

- **UI Components**
  - **CoreCheckRowItem**: New selectable list row — leading widget, title (+ optional subtitle), and a trailing checkbox.
    - Whole row is tappable; tapping toggles `selected` via `onChanged`
    - Defaults the leading widget to a 24×24 circle showing the first initial of `title` (derived from the first whitespace-delimited token, uppercased, e.g. `"John Doe"` → `"J"`; blank `title` renders an empty circle, no crash); `avatarBackgroundColor`/`avatarTextColor`/`avatarTextStyle` theme it (ignored when a custom `leading` is supplied); `avatarTextColor` is applied last and remains the single source of truth for the glyph colour
    - Trailing checkbox swaps between `CoreIcons.check` and `CoreIcons.checkBlank` based on `selected`
    - Optional `subtitle` for a second line (e.g. an email address)
    - Localizable `semanticLabel` param (defaults to `title`); exposed as a `Semantics(button: true, checked: selected)` node
  - **CoreDatePicker**: New modal calendar widget for picking a single date (CA-220).
    - Header with a localizable label and a large spelled-out selected date (`"Mon, Aug 17"`-style by default, fully overridable via `dateLabelBuilder`)
    - Month selector row with previous/next navigation; arrows disable themselves once an adjacent month would be entirely out of the optional `firstDate`/`lastDate` range
    - Day grid with selected (filled), "today" (outlined), and disabled (out-of-range) states
    - `CoreDatePicker.show` static helper presents the picker in a themed dialog and resolves with the confirmed `DateTime`, or `null` on cancel/dismiss
    - `monthLabelBuilder` and `weekdayLabels` allow full localization of all date text without subclassing
    - Each day cell exposes a `Semantics(button: true, selected: ...)` node with a full date label via `MaterialLocalizations.formatFullDate`

## [0.5.0] - Search components

### ✨ Features

- **UI Components**
  - **CoreSearchBox**: New borderless search input field.
    - Built-in leading search icon and auto-appearing clear button (shown only when the field has text)
    - Flat appearance with no visible border — designed for global or in-page search bars
    - Accepts an optional `TextEditingController` and `FocusNode`; manages its own when none are supplied
    - `onChanged`, `onSearch` (keyboard submit), and `onClear` callbacks
    - `enabled` flag renders the field non-interactive with a `backgroundGrayMid` fill
    - `clearSemanticLabel` localizable constructor param (defaults to `'Clear search'`)
    - `hintText` localizable constructor param for placeholder text
  - **CoreSearchRowItem**: New single-row item for search screens.
    - Two named constructors: `CoreSearchRowItem.recentSearch` (history icon) and `CoreSearchRowItem.suggestion` (search icon with bold-prefix query highlighting)
    - Trailing ↗ icon with independent `onTrailingTap` callback (e.g. fill the search field without triggering a search)
    - `showTrailingIcon` flag to hide the trailing icon
    - `semanticLabel` and `trailingSemanticLabel` localizable params for full screen-reader support
    - Custom variant via the default constructor: caller supplies any `leadingIcon` and a pre-built `label` widget

## [0.4.1] - CoreIconSize token

### ✨ Features

- **Design Tokens**
  - **CoreIconSize**: New icon size token with four canonical sizes — `size16` (16dp), `size20` (20dp), `size24` (24dp), `size32` (32dp).
    - Value-based naming reflects how icon sizes are referenced in design tooling and specs
    - Exported from the public barrel alongside other theme tokens
    - Golden test verifying each size using `CoreIconWidget`

## [0.4.0] - CoreFilterChip component

### ✨ Features

- **UI Components**
  - **CoreFilterChip**: New dropdown-style filter chip for filter rows.
    - Filled pill design using `backgroundGrayMid` (`#F2F4F7`) background token
    - Trailing dropdown arrow icon in `iconDark` (`#015B7C`) color
    - `label` (required) and `onTap` (optional) public API — chip is non-interactive when `onTap` is null
    - Full accessibility support: outer `Semantics` node exposes label and button role (only when enabled); `Text` and arrow icon wrapped in `ExcludeSemantics` to prevent double-announcement
    - Widget tests, accessibility tests, and golden tests (enabled, long label, disabled states)

## [0.3.9] - CoreToast title support

### ✨ Features

- **UI Components**
  - **CoreToast**: Added optional `title` parameter to `showSuccess`, `showError`, and `showWarning` methods.

### 🔧 Fixes

- **Code Quality**
  - Improved null safety in `CoreToast` descriptions to avoid displaying "null" strings.
  - Cleaned up redundant documentation and implementation comments.

## [0.3.8] - CoreQuickSheet component

### ✨ Features

- **UI Components**
  - **CoreQuickSheet**: New standardized bottom sheet component for consistent sheet presentation across the app
    - Automatic content-based height (up to 90% of screen)
    - Custom drag handle with consistent styling
    - Theme-aware background color (defaults to `pageBackground`)
    - Configurable dismiss behavior (`isDismissible`, `enableDrag`)
    - Optional safe area handling (`useSafeArea`)
    - Optional custom background color override
    - Rounded top corners (28px) per design spec
    - Returns values when dismissed for result handling

### 🔧 Fixes

- **Code Quality**
  - Fixed tooltip component forced unwrapping issue with overlay entry
  - Improved null safety in tooltip overlay insertion

## [0.3.7] - Add splash screen icons

### ✨ Features

- **Icons**
  - Added splash screen animation icons (splashFirstState, splashSecondState, splashThirdState)
  - New SVG icons available via CoreIcons for splash screen animations

## [0.3.6] - Accessibility improvements

### ✨ Features

- **Accessibility**
  - Added accessibility tests for all interactive components (CoreAvatar, CoreLetterAvatar, CoreKeyboard, CoreButton, CoreBottomNavBar, CoreLoadingIndicator)
  - Tests verify tap target size, semantic labels, and text contrast guidelines

### 🔧 Fixes

- **Design Tokens**
  - Updated text link color from orient600 to orient800 to match UI design specification

- **Accessibility**
  - Fixed CoreButton text overflow with ellipsis and FittedBox scaling for long labels
  - Fixed accessibility-related contrast and layout issues across components

## [0.3.5] - Code quality improvements

### ✨ Features

- **UI Components**
  - **CoreLoadingIndicator**: Added Lottie-based loading indicator component with customizable size and fit options

- **Dependencies**
  - Added **lottie** (^3.2.0) for animation support

- **Assets**
  - Added loading animation asset (`assets/animations/loading.json`)

## [0.3.4] - Code quality improvements

### 🔧 Fixes

- **Code Quality**
  - Fixed `avoid_static_colors` linter violations
  - Integrated shadow colors into theme system for consistent design token usage

## [0.3.3] - Theme extension naming consistency

### ⚠️ Breaking Changes

- **TypographyExtension** has been renamed to **AppTypographyExtension** for consistency with other theme extensions
- Update your code: `Theme.of(context).extension<TypographyExtension>()` → `Theme.of(context).extension<AppTypographyExtension>()`

## [0.3.2] - Code quality improvements

### 🔧 Fixes

- **Code Quality**
  - Fixed `avoid_static_typography` linter violations
  - Fixed `forbid_forced_unwrapping` linter violations
  - Fixed `specific_exceptions_types` linter violations

## [0.3.1] - Add transparent utility color

### ✨ Features

- **Design Tokens**
  - Added **transparent utility color** to the core color palette and **AppColorsExtension** for consistent use across apps.

## [0.1.0] - Initial Release

### ✨ Features

- **UI Components**
  - **CoreBottomNavBar**: A customizable bottom navigation bar component with responsive sizing and smooth animations.
  - **SuccessModal**: A bottom sheet that is displayed to the user when an operation is successful.
  - **Toast**: Provides a static interface to display toast messages, e.g., Toast.showSuccess, Toast.showError, Toast.showWarning.
  - **CoreButton**: Customizable button with support for primary, secondary, and social variants, multiple sizes, icons, and disabled state.
  - **CoreTextField**: Flexible text input with label, helper text, error handling, phone number input, prefix/suffix widgets, and country code selector.
  - **SingleItemSelector**: Single-select dropdown with bottom sheet support.
  - **CoreIconWidget**: Unified icon widget supporting both Material and SVG icons.

- **Design Tokens**
  - Color tokens (brand, gray, blue, red, etc.)
  - Typography tokens (font sizes, weights, styles)
  - Spacing tokens (consistent spacing system)
  - Shadow tokens (multiple shadow levels)
  - Icon tokens (Material and custom SVG icons)

- **Theming**
  - Light and dark theme support
  - Easily extendable theme data for custom branding

- **Assets**
  - Extensive icon set (SVG and Material icons)
  - IBM Plex Sans Hebrew font family included

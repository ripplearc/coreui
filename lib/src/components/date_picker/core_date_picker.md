# CoreDatePicker Component

`CoreDatePicker` is a modal calendar widget for picking a single date. It shows a header with a label and the selected date spelled out, a month selector with previous/next navigation, a day grid, and Cancel/OK actions.

## Usage

```dart
// Inline, as a controlled widget
CoreDatePicker(
  selectedDate: selectedDate,
  onDateChanged: (date) => setState(() => selectedDate = date),
  onCancel: () => Navigator.of(context).pop(),
  onConfirm: () => Navigator.of(context).pop(selectedDate),
)

// As a dialog via the show() helper
final picked = await CoreDatePicker.show(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(2020, 1, 1),
  lastDate: DateTime(2030, 12, 31),
);
if (picked != null) {
  setState(() => selectedDate = picked);
}
```

## Properties

| Property                      | Type                            | Required | Description                                                                          |
|--------------------------------|----------------------------------|----------|----------------------------------------------------------------------------------------|
| `selectedDate`                 | `DateTime`                       | Yes      | The currently selected date.                                                          |
| `onDateChanged`                 | `ValueChanged<DateTime>`         | Yes      | Called with the newly selected date when the user taps a day cell.                    |
| `onCancel`                      | `VoidCallback`                   | Yes      | Called when the user taps the cancel action.                                          |
| `onConfirm`                     | `VoidCallback`                   | Yes      | Called when the user taps the confirm (OK) action.                                    |
| `firstDate`                     | `DateTime?`                      | No       | Earliest selectable date, inclusive. Days before it are disabled.                     |
| `lastDate`                      | `DateTime?`                      | No       | Latest selectable date, inclusive. Days after it are disabled.                         |
| `label`                         | `String`                         | No       | Label above the selected date. Defaults to `'Select date'`.                           |
| `cancelLabel`                   | `String`                         | No       | Cancel button label. Defaults to `'Cancel'`.                                          |
| `confirmLabel`                  | `String`                         | No       | Confirm button label. Defaults to `'OK'`.                                             |
| `previousMonthSemanticLabel`    | `String`                         | No       | Accessibility label for the previous-month control.                                   |
| `nextMonthSemanticLabel`        | `String`                         | No       | Accessibility label for the next-month control.                                       |
| `dateLabelBuilder`              | `String Function(DateTime)?`     | No       | Formats the large header date. Defaults to `"Mon, Aug 17"`-style.                     |
| `monthLabelBuilder`             | `String Function(DateTime)?`     | No       | Formats the month selector label. Defaults to `"August 2025"`-style.                  |
| `weekdayLabels`                 | `List<String>?`                  | No       | Seven single-letter weekday labels starting from Sunday. Defaults to `S M T W T F S`. |
| `today`                         | `DateTime?`                      | No       | Overrides "today" for testing. Defaults to `DateTime.now()`.                          |

## `CoreDatePicker.show`

A static helper that presents `CoreDatePicker` inside a rounded dialog and manages the in-progress selection internally, resolving with the confirmed `DateTime` or `null` if the user cancels or dismisses the dialog.

## Behavior

- Tapping a day calls `onDateChanged`; the caller is responsible for updating `selectedDate` (the widget does not manage selection state itself, except inside `show()`).
- Days outside `[firstDate, lastDate]` are rendered disabled and are not tappable.
- The month selector's previous/next arrows disable themselves once navigating further would only reveal entirely out-of-range months.
- "Today" (independent of selection) is rendered with a highlighted outline; the selected day is rendered as a filled circle.
- A day's tap area is its whole grid slot: 48 dp tall and a seventh of the grid wide. The circle is drawn inside it, 4 dp in from the slot's shorter side, so 40 dp across in the 48 dp rows. The press is clipped to the circle, so it does not spread into the slot or the next day. In `show()`'s dialog the slot is 48.6 dp wide on a 412 dp screen, but 43.3 dp on a 375 dp screen and 41.1 dp on a 360 dp screen, where seven 48 dp days do not fit.
- The picker has its own `Material`, so used inline with no `Material` above it, its text keeps its style.
- `dateLabelBuilder`, `monthLabelBuilder`, and `weekdayLabels` allow full localization of all date text without subclassing.

## Accessibility

Each day cell exposes a `Semantics(button: true, selected: ...)` node with a full date label (via `MaterialLocalizations.formatFullDate`) and a tap action, so a screen reader can pick the day, and the previous/next month controls expose their own semantic labels via `previousMonthSemanticLabel`/`nextMonthSemanticLabel`.

The day numbers and weekday letters grow with the text size up to 1.3x and stay there above it: a day's 24 dp line would no longer fit its circle, which is 33 dp in the dialog on a 360 dp screen. The header and the buttons keep the full text size, and the dialog from `show()` scrolls when the picker is taller than the screen, so OK and Cancel can always be reached.

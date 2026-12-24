# CoreOptionRow Component

`CoreOptionRow` is one choice in a pick-one list: a radio, a label, and an optional description at the far end. Use a column of these rows when only one item can be picked, for example a unit in the app's Select unit sheet ("lf" with "Linear foot").

Design: Figma List item, Type=Option row: [Default `66471:305606`](https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/?node-id=66471-305606), [Selected `66471:305612`](https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/?node-id=66471-305612), [Pressed `66471:305619`](https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/?node-id=66471-305619), [Disabled `66471:305625`](https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/?node-id=66471-305625). Design library page `list-item.html`, Option row.

The row is full width and brings its own 20 dp sides, so the list around it adds no inset. That is unlike `CoreListRow`, whose 8 dp sides sit inside a padded list.

## Usage

```dart
for (final unit in units)
  CoreOptionRow(
    label: unit.symbol,       // 'gal'
    description: unit.name,   // 'Gallon'
    selected: unit == picked,
    onSelected: () => Navigator.of(context).pop(unit),
  ),
```

The library says: if the sheet has no footer button, close it on the tap; if it has one, keep the sheet open and wait for that button. The row only reports the pick. The caller does the closing.

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `label` | `String` | Yes | The choice, e.g. `gal`. Wraps when long. Must not be empty or only whitespace (an assert fails). |
| `description` | `String?` | No | Supporting text at the end of the row, e.g. `Gallon`. Null, empty or only spaces draws none. |
| `selected` | `bool` | Yes | Whether this row is the current pick. |
| `onSelected` | `VoidCallback` | Yes | Called on a tap, Enter or Space, also when the row is already selected. |
| `enabled` | `bool` | No (default `true`) | A disabled row ignores taps and Tab skips it. |
| `semanticLabel` | `String?` | No | Screen-reader label. Defaults to "description, label" (`Gallon, gal`), or the label alone. Must not be empty or only whitespace (an assert fails). |

## Sizes and states

| Part | Value |
|---|---|
| Row | full width, 54 dp high (padding 15 / 20 / 15 / 20 around the 24 dp radio), grows with large text |
| Gap | 12 dp between the radio, the label and the description |
| Radio | 24 dp `CoreIcons.radio` in `lineMid`; `CoreIcons.radioChecked` in `iconDark` when selected |
| Label | `bodyLargeRegular`, `textHeadline`; `bodyLargeSemiBold`, `textLink` when selected |
| Description | `bodyMediumRegular`, `textBody`, end-aligned |

| State | Look |
|---|---|
| Default | no fill |
| Selected | no fill; the radio fills and the label turns bold in the link colour |
| Pressed | `backgroundGrayMid` fill, even across the row, with no ripple under the finger. A mouse hover adds no tint |
| Keyboard focus | 2 dp `outlineFocus` ring just inside the row; a touch never shows it. The library draws no focused state; the ring is the one every coreui part uses (the same `RowFocus` part as `CoreCheckRowItem`) |
| Disabled | both texts `textDisable`, the radio at 50 % opacity, no taps, not in the Tab order |
| Disabled and selected | the filled radio in `iconDark` at 50 % opacity, the label bold in `textDisable`; a screen reader reads it as checked and disabled. The library draws no frame for this case |

The label keeps its own width, up to half of the space after the radio, and the description takes the rest, so a short code such as `yd³` leaves a long name on one line. Both wrap without overflow on a 320 dp screen, also at text scale 2.0. A row narrower than about 100 dp has no room for its gaps and overflows.

A row with a description measures that half with a `LayoutBuilder`, so it cannot be placed inside an intrinsic-size parent such as `IntrinsicHeight` or `IntrinsicWidth`: it throws there. A row without a description has no `LayoutBuilder`.

## Accessibility

The row is one radio node, like `RadioListTile`: checked or not, in a mutually exclusive group, focusable, with a tap action. It is not a button. The radio and the texts are excluded, so a screen reader reads the label once. Selection is shown by the filled radio and the bold label, not by colour alone.

The library's example announcement is "Linear foot, lf, radio button, 1 of 8". Flutter has no "n of m" for a plain list, so the row reads "Linear foot, lf" and the screen reader adds the role itself. Pass `semanticLabel` to change the text.

The unselected radio uses the library's `lineMid` (#D0D5DD, 1.47:1 on white). The checked radio is 7.53:1 and the focus ring is 7.53:1 on white.

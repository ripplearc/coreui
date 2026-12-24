# CoreTextLink Component

`CoreTextLink` is a text-only button in the link colour: no fill, no border, just the label. Use it for a small action that sits inside a row or next to other content, such as "Save as my default" at the end of the Verify screen's Rate row (storyboard CUJ 4 "5 · Verify") or "Try again" in [`CoreInlineErrorRow`](../inline_error_row/core_inline_error_row.md), which uses it.

Design: the library's Buttons · Type=Text, Size=Large, as the storyboard names it (`.savedef`: 48 dp minimum height, no padding, `bodyLargeSemiBold` in `textLink`, `textDisable` while a save runs).

## Usage

```dart
CoreTextLink(
  label: l10n.materialSaveAsDefaultLink,
  onPressed: isSaving ? null : saveAsDefault,
)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `label` | `String` | Yes | The visible text, already localised. Also the screen-reader label unless `semanticsLabel` is set. Must not be empty or only whitespace (an assert fails). |
| `onPressed` | `VoidCallback?` | Yes | Called on tap, Enter or Space. Null disables the link. |
| `semanticsLabel` | `String?` | No | Screen-reader label in place of `label`, e.g. one that names the price. Must not be empty or only whitespace (an assert fails). |

`CoreTextLink.focusRingKey` is the key of the focus ring, for widget tests.

## Styling

| State | Look |
|---|---|
| Rest | `bodyLargeSemiBold` in `textLink` |
| Pressed | the label turns `buttonPress`, with no fill and no ripple |
| Focused (Tab) | a 3 dp `outlineFocus` ring with a 17 dp radius, 12 dp wider than the label at each side and 5 dp above and below, painted outside the layout |
| Disabled | `textDisable`; the label and the tap box keep their size |

## Layout

The tap box is at least 48 x 48 dp and as wide as the label, so a 48 dp row holds the link without growing. The label is centred in the box. When the parent gives it less width than the label needs, the label wraps and the box grows taller; with large text it also grows past 48 dp. Give it a share of a row (`Flexible`, or a `ConstrainedBox` with a maximum width, as `CoreInlineErrorRow` does with half the row) so it cannot push the content beside it out. To put the link at the end of its share, wrap it in an `Align`:

```dart
Flexible(
  child: Align(
    alignment: AlignmentDirectional.centerEnd,
    heightFactor: 1,
    child: link,
  ),
),
```

## Keyboard

Tab reaches an enabled link and draws the focus ring; Enter or Space calls `onPressed`. A disabled link is skipped by Tab. A touch tap draws no ring.

## Accessibility

The link is one button node with its label. Disabled, it stays a button node, marked disabled with no tap action, so a screen reader reads it as disabled. Disabling it while a finger is still on it is safe: the press ends and the label shows the disabled colour. Both enabled label colours hold 4.5:1 on the page background in both themes. The disabled label is not held to 4.5:1: Flutter's contrast guideline skips disabled nodes.

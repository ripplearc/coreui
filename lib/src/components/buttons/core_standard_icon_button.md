# CoreStandardIconButton Component

`CoreStandardIconButton` is an icon button with no fill and no edge: the Type=Standard icon of the Buttons set (`14:434`). The calculator puts History, the clock icon, at the end of the display's top row with it.

The 24 dp icon sits centred in a 48 dp square that takes the taps.

## Usage

```dart
CoreStandardIconButton(
  icon: CoreIcons.history,
  semanticLabel: 'History',
  focusNode: historyButtonFocus,
  onTap: openHistory,
)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `icon` | `CoreIconData` | Yes | The icon. |
| `onTap` | `VoidCallback?` | Yes | Called when the button is tapped, or activated from a keyboard. `null` disables the button. |
| `semanticLabel` | `String` | Yes | The name a screen reader reads and the text of the tooltip. The button has no visible text, so this is its only name. It must not be empty (asserted). |
| `focusNode` | `FocusNode?` | No | For an app that moves the focus back to the button, e.g. when the list it opened closes. |

## States

| State | Icon | Behind the icon | Ring |
|---|---|---|---|
| Default | `iconDark` | nothing | none |
| Press | `iconDark` | a 48 dp circle, 8% of `backgroundDarkGray`; 8% of `textHeadline` in the dark theme, where dark grey does not show | none |
| Disable | `textDisable`; takes no tap and no focus | nothing | none |
| Focus | `iconDark` | nothing | 3 dp, `outlineFocus`, a circle inside the 48 dp square |

The pressed look is that of the calculator's Settings gear.

The ring shows for keyboard focus only, so a touch, or an app that moves the focus after a touch, draws none. It is drawn inside the square, so a parent that clips never cuts it.

## Styling

| Part | Value |
|---|---|
| Icon | 24 dp |
| Fill and edge | none until it is pressed, so it takes the colour of the surface under it |
| Tap area | 48 dp (`tapTargetSize`), which is also the layout size |
| Tooltip | `semanticLabel` on a long press, or with a mouse over the button |

## Accessibility

The button is one button node named by `semanticLabel`, and reads as disabled without an `onTap`. The tooltip is left out of the semantics tree, so the name is read once. The icon, also over the pressed layer, and the ring hold 3:1 on the page and on the two blues of the calculator display in both themes (WCAG 1.4.11).

`focusRingKey` marks the ring and `pressedLayerKey` the pressed layer for widget tests.

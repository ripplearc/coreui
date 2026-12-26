# CoreDragHandle

The drag handle at the top of a sheet or of the calculator keypad. The coreui sheets and the keypad named below all draw this one flat bar, so the user learns one sign for "you can drag this".

- Bar: 32 x 4 dp (`CoreSpacing.space8` x `CoreSpacing.space1`), radius 2, `iconGrayLight`.
- 8 dp above and 8 dp below the bar (`CoreSpacing.space2`), so the handle row is 20 dp high (`CoreDragHandle.height`).
- Focused: a 3 dp `outlineFocus` ring 5 dp outside the bar, the same width and gap as `CoreButton`.

`CoreQuickSheet`, `SingleItemSelector`, `CoreFunctionKeyBottomSheet`, `CoreValueEditorSheet` and `CoreKeyboard` draw it. A sheet built on `CoreQuickSheet` already draws it. With `enableHandleSwipe: true`, `CoreQuickSheet` also puts it in a full-width `CoreDragHandleArea`, and a swipe down there asks the sheet to close through `Navigator.maybePop`.

## Usage

```dart
Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    const CoreDragHandle(),
    // the sheet's content
  ],
)
```

The handle row is only 20 dp high. A handle that does something on a tap (close the sheet, collapse the keypad) gets a 48 dp tap area from `CoreDragHandleArea`, wrapped around the handle and the content under it:

```dart
CoreDragHandleArea(
  onTap: () => Navigator.of(context).pop(),
  child: Column(
    children: [
      const CoreDragHandle(),
      // the sheet's content
    ],
  ),
)
```

The top 48 dp of the child, 48 dp wide and centred, then takes the handle's tap and vertical drag. Where that area reaches into the content, the content goes first: a button, a key or a scrolling list under it keeps its own taps and drags, and the handle only gets the gestures nobody under it wants. The child is at least 48 dp high, so a collapsed keypad still has the whole area.

## Properties

### CoreDragHandle

| Property | Type | Required | Default | Description |
|---|---|---:|---|---|
| `focused` | `bool` | No | `false` | Draws the `outlineFocus` ring around the bar. The caller owns focus, for example through an `InkWell`'s `onFocusChange`. |

| Static | Value | Description |
|---|---|---|
| `barWidth`, `barHeight`, `barRadius` | 32, 4, 2 | The bar. |
| `verticalPadding` | 8 | The space above and below the bar. |
| `height` | 20 | The whole handle row. |
| `barKey`, `focusRingKey` | `Key` | Find the bar and the focus ring in tests. |

### CoreDragHandleArea

| Property | Type | Required | Default | Description |
|---|---|---:|---|---|
| `child` | `Widget` | Yes | — | The handle and the content under it. |
| `onTap` | `VoidCallback?` | No | `null` | A tap in the area that the content does not take. |
| `onVerticalDragStart` / `onVerticalDragUpdate` / `onVerticalDragEnd` | drag callbacks | No | `null` | A vertical drag that starts in the area. |
| `tapAreaWidth` | `double` | No | `48` | The width of the area, centred. `double.infinity` takes the full width, as on the keypad and for `CoreQuickSheet`'s handle swipe. |

## Accessibility

- The tap area is at least 48 x 48 dp.
- `CoreDragHandleArea` adds no semantics node. The widget that owns the handle gives it a label: the keypad's handle is announced as `CoreKeyboardSemantics.dragHandle`, and its node is 48 dp tall from the top of the handle, the same area as the touch area, while the bar's row stays 20 dp. Where content lies under that area, as the function key strip does on the open keypad, the content's own nodes come first, as its taps do, so touch exploration finds the handle on its 20 dp row there. The Function keys sheet closes from screen readers through the modal barrier, like any Material sheet.
- Focus ring contrast against the keyboard: 7.53:1 light, 13.94:1 dark.
- On the keypad the press band is `backgroundGrayMid`, so the mark stays readable while pressed: mark to band 2.34:1 light, 2.10:1 dark (at rest the mark is 2.58:1 and 3.57:1 on the keyboard).

## Not this widget

The calculator display area has its own small handle (`_DragHandle` in `core_display_area.dart`). It is not a sheet, so it keeps its own look.

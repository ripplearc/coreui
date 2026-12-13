# CoreDragHandle

The drag handle at the top of a sheet. The coreui sheets named below all draw this one flat bar, so the user learns one sign for "you can drag this".

- Bar: 32 x 4 dp (`CoreSpacing.space8` x `CoreSpacing.space1`), radius 2, `iconGrayLight`.
- 8 dp above and 8 dp below the bar (`CoreSpacing.space2`), so the handle row is 20 dp high (`CoreDragHandle.height`).

`CoreQuickSheet`, `SingleItemSelector`, `CoreFunctionKeyBottomSheet` and `CoreValueEditorSheet` draw it. A sheet built on `CoreQuickSheet` already draws it.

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

The handle row is only 20 dp high. A handle that does something on a tap, such as closing the sheet, gets a 48 dp tap area from `CoreDragHandleArea`, wrapped around the handle and the content under it:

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

The top 48 dp of the child, 48 dp wide and centred, then takes the handle's tap and vertical drag. Where that area reaches into the content, the content goes first: a button, a key or a scrolling list under it keeps its own taps and drags, and the handle only gets the gestures nobody under it wants. The child is at least 48 dp high, so a short child still has the whole area.

## Properties

### CoreDragHandle

`CoreDragHandle` takes no parameters.

| Static | Value | Description |
|---|---|---|
| `barWidth`, `barHeight`, `barRadius` | 32, 4, 2 | The bar. |
| `verticalPadding` | 8 | The space above and below the bar. |
| `height` | 20 | The whole handle row. |
| `barKey` | `Key` | Finds the bar in tests. |

### CoreDragHandleArea

| Property | Type | Required | Default | Description |
|---|---|---:|---|---|
| `child` | `Widget` | Yes | — | The handle and the content under it. |
| `onTap` | `VoidCallback?` | No | `null` | A tap in the area that the content does not take. |
| `onVerticalDragStart` / `onVerticalDragUpdate` / `onVerticalDragEnd` | drag callbacks | No | `null` | A vertical drag that starts in the area. |
| `tapAreaWidth` | `double` | No | `48` | The width of the area, centred. `double.infinity` takes the full width. |

## Accessibility

- The tap area is at least 48 x 48 dp.
- `CoreDragHandleArea` adds no semantics node. The widget that owns the handle gives it a label when screen readers need one. The Function keys sheet closes from screen readers through the modal barrier, like any Material sheet.

## Not this widget

The calculator display area has its own small handle (`_DragHandle` in `core_display_area.dart`). It is not a sheet, so it keeps its own look.

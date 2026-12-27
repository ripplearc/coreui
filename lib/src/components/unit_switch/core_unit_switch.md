# CoreUnitSwitch

One answer in two or more units, side by side on a grey track — the calculator's Row U. The unit the answer is shown in is checked; a tap on another unit asks to show the answer in it.

It is its own part of the design library (**Calculator Unit Switch**), not a form of `CoreSelectButton`.

## Usage

`CoreUnitSwitch` is controlled: a tap reports the unit, and the check moves once the parent passes the new `selectedIndex`. Place it beside the result title with `CoreDisplayArea.labelTrailing`.

```dart
CoreDisplayArea(
  closeSemanticLabel: l10n.closeButton,
  historyPlaceholder: l10n.historyPlaceholder,
  label: 'Volume',
  value: '2.96yd³',
  labelTrailing: CoreUnitSwitch(
    semanticsLabel: 'Show the answer in',
    units: const [
      CoreUnitOption(label: '80ft³', semanticsLabel: '80 cubic feet'),
      CoreUnitOption(label: '2.96yd³', semanticsLabel: '2.96 cubic yards'),
    ],
    selectedIndex: 1,
    onChanged: (index) => bloc.add(UnitPicked(index)),
  ),
)
```

## API

### `CoreUnitSwitch`
| Property | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `units` | `List<CoreUnitOption>` | Yes | The units, in the order they are drawn. One with an empty `label` is left out, and the others keep their index. Fewer than two with a label draw nothing. |
| `selectedIndex` | `int?` | Yes | The unit the answer is shown in. `null`, or an index that names no drawn unit, checks none. |
| `onChanged` | `ValueChanged<int>` | Yes | Called with the index of a unit that is not checked when it is tapped. A tap on the checked unit does not call it. |
| `semanticsLabel` | `String` | Yes | The name of the group for screen readers. Pass a localised string; an empty one leaves the group without a name. |

### `CoreUnitOption`
| Property | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `label` | `String` | Yes | The value with its unit, as drawn: `240ft²`. |
| `semanticsLabel` | `String` | Yes | The same in words: `240 square feet`. Pass a localised string; when it is empty, `label` is read. |

## Look

| Part | Size | Token |
| :--- | :--- | :--- |
| Track | 44 px high, 4 px padding, round ends (22 px), no shadow | `lineLight`, `CoreSpacing.space1` |
| Unit | 36 px high, 8 px side padding, round ends (18 px) | `CoreSpacing.space9`, `CoreSpacing.space2` |
| Value | 14/20 semibold | `bodyMediumSemiBold`, `textHeadline`; `textLink` when checked |
| ✓ | 12 px, 4 px before the value | `CoreIcons.check12`, `CoreIconSize.size12`, `iconDark` |
| Shape under the checked unit | the unit's 36 px box | `pageBackground`, `CoreShadows.small` |
| Pressed, only on a unit that is not checked | the unit's 36 px box | 8% of `backgroundDarkGray`; 8% of `textHeadline` in the dark theme, where dark grey does not show on the track |
| Keyboard focus | 2 px ring inside the 36 px box | `lineHighlight` |

There is no disabled look: an answer that has no other unit has no switch.

Heights are minimums, so the track grows with the text. Every unit keeps the room for the ✓, so moving the check moves no unit.

## Scrolling

The switch is as wide as its units. When they do not fit it takes the width it is given and swipes sideways. It scrolls by itself so that the checked unit is whole, 4 px from the edge of the track:

- when it first shows, when its width changes, and when new `units` arrive, at once. New `units` start again from the first one;
- when `selectedIndex` changes, and on a tap on the checked unit, over 180 ms.

A unit wider than the whole row shows its first digits. The row keeps its place when the checked unit is already whole. While the units stay the same, the white shape slides to the new unit in the same 180 ms. With "reduce motion" on, both are there at once.

A unit the edge cuts is drawn cut.

## Accessibility

- The units are one group named `semanticsLabel`. Each unit is a radio button of that group, announced with `CoreUnitOption.semanticsLabel` and whether it is checked. The drawn label and the ✓ are not read.
- Each unit has a tap area of at least 48 × 48 px, 6 px past its shape above and below. The 48 px width is wider than the 44 px a unit is drawn at least in the design: only a unit of one letter differs.
- Tab moves from unit to unit and scrolls to the one it reaches. Enter or Space picks it.

## Test keys

`CoreUnitSwitch.unitTestKey(index)` (`calc_unit_<index>`) is the tap area of a unit, for Patrol and widget tests. `faceKey(index)`, `trackKey` and `slidingShapeKey` reach the drawn parts.

# CoreListRow Component

`CoreListRow` is a tappable list row: a title, an optional subtitle under it, and an optional value at the end (for example `$145.00 /day`). It has three looks that share one geometry. The action row and the selectable row share a leading icon slot, so their titles line up (storyboard frame `cuj6-equip-4-lookup`); the plain row has no slot:

| Constructor | Leading slot | Use |
|---|---|---|
| `CoreListRow(...)` | none | A plain row, e.g. a recently used rate. |
| `CoreListRow.selectable(...)` | a check, shown only when `selected`; the slot keeps its width when empty | A pick-one list, e.g. "Look up a rate". A selected row fills light blue and its title turns the link colour. |
| `CoreListRow.action(...)` | `icon`, always shown | An action at the end of a list, e.g. "+ New equipment cost". The icon uses `iconDark` and the title the link colour. |

Design: Figma [List item set](https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/?node-id=62505-74872) (`62505:74872`). The plain row is its Recent row; `.selectable` is its Result row ([Selected, `66337:154975`](https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/?node-id=66337-154975)); `.action` is its [Action row](https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/?node-id=66337-154216) (`66337:154216`).

For a radio list (the library's Option row), use `CoreOptionRow` (`core_option_row.md`).

The value takes at most half the row and shrinks rather than overflow; the title wraps. An optional `valueSubtitle` adds a second line under the value, end-aligned with it, such as the price per ft² in the storyboard's sample rows (CUJ 4 "4 · Look up a rate"). The value column and the title column are centred on each other, so when both have two lines the price sits on the title line and the second value line on the subtitle line. The row pads its content by `CoreSpacing.space2` (8 dp) on each side and is at least 48 dp tall. The list around it supplies the page inset.

## Usage

```dart
// Plain: name, how long ago, and the price
CoreListRow(
  title: 'Scissor lift — 19ft',
  subtitle: 'Used last week',
  value: r'$120.00',
  unit: '/day',
  onTap: () => reuse(rate),
)

// Pick-one list
CoreListRow.selectable(
  title: 'Mini excavator — 1.5 ton',
  subtitle: 'Compact, tight-access digging',
  value: r'$145.00',
  unit: '/day',
  selected: picked == rate,
  onTap: () => setState(() => picked = rate),
)

// Second value line: the price per unit under the price
CoreListRow.selectable(
  title: 'ProClassic interior',
  subtitle: 'Sherwin-Williams · covers ~400 ft²/gal',
  value: r'$52.00',
  unit: '/gal',
  valueSubtitle: r'$0.13/ft²',
  selected: picked == rate,
  onTap: () => setState(() => picked = rate),
)

// Action
CoreListRow.action(
  icon: CoreIcons.add,
  title: 'New equipment cost',
  onTap: startNewCost,
)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `title` | `String` | Yes | Primary text, e.g. an item name. Wraps when long. |
| `subtitle` | `String?` | No | Secondary line under `title`. Null, empty or only whitespace shows no line. Not on `.action`. |
| `value` | `String?` | No | Value at the end of the row, already formatted, e.g. `$145.00`; null, empty or only whitespace shows none. Not on `.action`. |
| `unit` | `String?` | No | Smaller text after `value`, e.g. `/day`. Ignored without `value`. Not on `.action`. |
| `valueSubtitle` | `String?` | No | Second line under `value`, end-aligned with it, e.g. `$0.13/ft²`. Ignored without `value`; null, empty or only whitespace shows no line. Not on `.action`. |
| `selected` | `bool` | `.selectable` only | Whether this row is the current pick. |
| `icon` | `CoreIconData` | `.action` only | The leading icon. |
| `onTap` | `VoidCallback?` | `.action` only | Called when the row is tapped. Null disables the row. |
| `semanticLabel` | `String?` | No | Screen-reader label. Defaults to the visible texts joined by `. `, e.g. `Scissor lift — 19ft. Used last week. $120.00 /day`, with `valueSubtitle` last. A screen reader may say "slash day"; pass e.g. `120 dollars per day` to avoid it. |

## Styling

| Part | Typography | Colour |
|---|---|---|
| Title | `bodyLargeSemiBold` | `textHeadline`; `textLink` when selected or on `.action` |
| Subtitle | `bodySmallRegular` | `textBody` |
| Value | `bodyLargeSemiBold` | `textHeadline` |
| Unit | `bodySmallRegular` | `textBody` |
| Value second line | `bodySmallSemiBold`, 2 dp under the value, end-aligned | `textBody` |
| Leading icon | 20 dp, then a 12 dp gap | `iconDark` |
| Selected fill | radius 12 dp | `backgroundBlueLight` |
| Ink ripple | radius 12 dp | — |

The 2 dp gaps between title and subtitle and between value and its second line come from the storyboard (`.cs` and `.ceff`); `CoreSpacing` has no step that small.

## Accessibility

The row is one button node with the label above. A `.selectable` row also reports its selected state. Every text colour holds 4.5:1 on the page and on the selected fill, in both themes.

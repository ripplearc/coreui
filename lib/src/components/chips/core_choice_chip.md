# CoreChoiceChip Component

`CoreChoiceChip` is one choice out of a group laid out in a grid, such as the
markup presets "10%" and "20%" (Figma Choice Chips, node `65814:173150`). A category chip has a
second line, such as the name "Materials" over the rate "20%".

## Usage

```dart
LayoutBuilder(
  builder: (context, constraints) {
    final cell = (constraints.maxWidth - 2 * CoreSpacing.space2) / 3;
    return Wrap(
      spacing: CoreSpacing.space2,
      runSpacing: CoreSpacing.space1,
      children: [
        for (final preset in presets)
          SizedBox(
            width: cell,
            child: CoreChoiceChip(
              label: preset.label,
              selected: preset == current,
              onTap: () => apply(preset),
            ),
          ),
      ],
    );
  },
)
```

## Properties

| Property        | Type            | Required | Description                                                                        |
|-----------------|-----------------|----------|------------------------------------------------------------------------------------|
| `label`         | `String`        | Yes      | The first line. Empty or only spaces fails an assert.                              |
| `selected`      | `bool`          | Yes      | Whether this chip is the chosen one. The screen owns it.                           |
| `onTap`         | `VoidCallback?` | Yes      | Called on tap, Enter or Space, also on a selected chip. Null disables the chip.    |
| `detail`        | `String?`       | No       | A second line, such as a rate. Null, empty or only spaces draws one line.          |
| `semanticLabel` | `String?`       | No       | Screen-reader label. Defaults to `label`, then `detail`. Blank fails an assert.    |
| `focusNode`     | `FocusNode?`    | No       | Lets a screen move focus to the chip.                                              |

`CoreChoiceChip.pillKey` finds the pill and `CoreChoiceChip.focusRingKey` the
focus ring in widget tests.

## Design

| Part | Spec |
|------|------|
| Pill | 44 dp high, 52 dp with a `detail` line; corners of 22 dp, 26 with a `detail` line, so round ends at normal text size; 8 dp padding, 4 dp above and below with a `detail` line; the width of its cell |
| Not selected | `pageBackground` fill, 1 dp `lineMid` border, `textDark` text |
| Selected | `chipBlue` fill, 2 dp `textLink` border, `textLink` text |
| One line | `bodyMediumRegular`; `bodyMediumSemiBold` when selected |
| Two lines | `label` in `bodyMediumRegular` over `detail` in `bodyLargeSemiBold` |
| Tap area | at least 48 x 48 dp |

The sizes and the selected colours follow the CUJ 7 storyboard frames. The Figma
Choice Chips set draws a lighter selected fill with a 1 dp border. The two-line
text styles and the pressed fill follow the review of the Markup sheet's chip
(construculator-app #1195); the frames draw both lines one size smaller.

## Grid spacing

A one-line chip's box is 48 dp: 2 dp above and below the 44 dp pill. In a grid,
At normal text size, 8 dp between columns and 4 dp between rows gives the
storyboard's 8 dp between pills. Larger text fills the box, so the pills come
closer. The 52 dp chip has no extra space, so its rows need 8 dp.

## States

- **Pressed**: the pill fills with `backgroundGrayMid`, selected or not, with
  no splash. The border, the text and the box around the pill do not
  change.
- **Focused** (keyboard): a 2 dp `outlineFocus` ring 2 dp outside the pill.
  It is painted outside the chip, so the chip keeps its size. A touch tap draws
  no ring, and neither does moving focus to a chip on a touch phone, such as
  when a sheet closes.
- **Disabled** (`onTap` is null): `textDisable` text and a `lineLight` border;
  the fill is kept, as in the Figma Disable variants. No press look, Tab skips
  it, and a screen reader reads it as disabled.
- **Large text**: the pill grows. A line wraps between words and never splits
  one. When a word is wider than the chip, the whole text of that line of the
  chip (`label` or `detail`) shrinks to fit it.
- **Smallest size**: words are not drawn under 10 dp. A line still too wide
  then fades at its end. A text with a digit, such as an amount, has no
  smallest size: it keeps shrinking, so it is never cut.

The chip brings its own transparent `Material`, so it draws the same with no
`Material` above it.

## Accessibility

The chip is one button node with its selected state. Its label is
`semanticLabel`, or `label` followed by `detail` ("Materials 20%"). The visible
text is excluded from the semantics tree, so it is read once.

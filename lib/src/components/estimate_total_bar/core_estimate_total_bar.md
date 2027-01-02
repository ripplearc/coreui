# CoreEstimateTotalBar Component

`CoreEstimateTotalBar` shows the total of an estimate: a small label such as "Total", the amount under it, and an optional small note line under the amount. The estimate screen uses the note after a markup is set, for example "Cost $3,658.62 · Markup $550.96" (storyboard CUJ 7 sub-flow A, screen 2d). The note is only in the app; it is never printed on a document.

Design: the library's Estimate Total Bar (Figma layouts Two rows, One row, Note and Document Preview). The storyboard draws it as `.totalbar` on estimate screens and `.total-row` at the end of the document preview.

## Usage

The bar at the bottom of an estimate screen, with two buttons under the total:

```dart
CoreEstimateTotalBar(
  label: l10n.estimateTotalLabel,
  amount: formattedTotal,
  note: hasMarkup ? l10n.estimateCostAndMarkupNote(cost, markup) : null,
  actions: (
    CoreButton(label: l10n.addCostButton, onPressed: onAddCost),
    CoreButton(label: l10n.previewButton, onPressed: onPreview),
  ),
)
```

With one button to the right of the total (CUJ 7 screens 1, 1b and 2d):

```dart
CoreEstimateTotalBar(
  label: l10n.estimateTotalLabel,
  amount: formattedTotal,
  trailing: CoreButton(label: l10n.previewButton, fullWidth: false, onPressed: null),
)
```

The total at the end of the document preview:

```dart
CoreEstimateTotalBar.documentPreview(label: l10n.estimateTotalLabel, amount: formattedTotal)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `label` | `String` | Yes | The small label above the amount, already localised. Empty or only spaces fails an assert. |
| `amount` | `String` | Yes | The amount, already formatted. Empty or only spaces fails an assert. |
| `note` | `String?` | No | The small line under the amount, already localised. Null, empty or only spaces draws no line. Not on `documentPreview`. |
| `actions` | `(CoreButton, CoreButton)?` | No | Two buttons under the total, 12 dp below it, always side by side with the same width and height, also with `fullWidth: false`. See [The two buttons](#the-two-buttons). A button with a `child`, a size other than large, the social variant or `spaceOut` fails an assert. Not on `documentPreview`. |
| `trailing` | `Widget?` | No | To the right of the total, 16 dp from it, centred on it. It takes its own width, up to half of the row; a full-width `CoreButton` fills that half. When it needs more than half (for example a button at a large text size), or the amount or a word of the total does not fit beside it, it moves under the total, 12 dp below, at its own width at the end, and the total gets the full row. In right-to-left text it sits on the left. It cannot contain a `LayoutBuilder`: the bar throws. Not on `documentPreview`. |

Keys for widget tests: `CoreEstimateTotalBar.barKey` (the fill), `amountKey` and `noteKey`.

## Styling

| Part | Default bar | `documentPreview` |
|---|---|---|
| Fill | `pageBackground` | `pageBackground` |
| Edge | 1 dp `lineLight` line on top, and `CoreShadows.sticky` | 1 dp `lineLight` line on top, no shadow |
| Padding | 12 dp top, 16 dp sides, 8 dp bottom, above the bottom safe area (measured on CUJ 7 frames 1 and 2d) | 12 dp top, 20 dp sides, 8 dp bottom (`.total-row`) |
| Label | `bodyMediumRegular` in `textBody` | same |
| Amount | `headlineMediumSemiBold` in `textHeadline` | same |
| Note | `bodySmallRegular` in `textBody` | none |

The amount keeps the same size with or without the note (the storyboard's one size rule for money totals). The label and the note wrap onto more lines instead of being cut. The amount is always one line and is never cut or broken inside itself (CUJ 7: "A number never breaks inside itself."); it shrinks only when it is wider than the bar. The bar adds no tap area of its own; the buttons in the slots keep theirs. With `trailing`, the bar gives the same size when a parent measures it first, such as `IntrinsicHeight`, as when it lays it out.

The label, the amount and the note sit on the bar's own transparent `Material`, so with no `Material` above the bar they draw as they do on a `Scaffold`, not in Flutter's fallback style (a yellow double underline).

Figma's Layout=Note draws "Total cost" with a note to the right ("No markup yet — this is cost, not a price."). The storyboard, which is the source of truth, puts the note under the amount and keeps the label "Total"; this part follows the storyboard.

## The two buttons

The bar stays on screen, so it must stay short: the two buttons in `actions` never move under each other. The first is at the start, so it is on the right in right-to-left text. They are 12 dp apart and fit their labels in this order:

1. 20 dp side padding. The labels wrap between words. Both buttons grow to the same height when the lines of either label need more than 48 dp.
2. When a word of either label does not fit, both buttons use 8 dp side padding. No value between 20 and 8 is used.
3. When a word still does not fit, both labels get smaller by the same ratio, only as much as needed, and not past 16 dp. Text that is already smaller than 16 dp, at a small text size, keeps its size.

The icon keeps its size. A word that does not fit at that size breaks inside; ask the design side for a shorter word.

## Accessibility

The label, the amount and the note are read as one node, in that order: "Total", then "$4,209.58", then "Cost $3,658.62 · Markup $550.96". The buttons in the slots keep their own labels and their Tab order. All text holds 4.5:1 on the fill in both themes.

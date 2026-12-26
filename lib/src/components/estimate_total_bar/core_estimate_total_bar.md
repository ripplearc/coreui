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
  actions: Row(
    spacing: CoreSpacing.space3,
    children: [
      Expanded(child: CoreButton(label: l10n.addCostButton, onPressed: onAddCost)),
      Expanded(child: CoreButton(label: l10n.previewButton, onPressed: onPreview)),
    ],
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
| `actions` | `Widget?` | No | Under the total, across the full width, 12 dp below it. Not on `documentPreview`. |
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

## Accessibility

The label, the amount and the note are read as one node, in that order: "Total", then "$4,209.58", then "Cost $3,658.62 · Markup $550.96". The buttons in the slots keep their own labels and their Tab order. All text holds 4.5:1 on the fill in both themes.

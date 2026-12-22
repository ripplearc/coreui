# CoreDocumentRow Component

`CoreDocumentRow` is one row of the price list in the client document that the Preview screen shows (storyboard CUJ 7): a label at the start and an amount at the end. Each type has its own constructor.

| Constructor | Figma type | Used for |
|---|---|---|
| `CoreDocumentRow.summary` | Summary | One category's total on the Summary level, e.g. "Materials $1,436.62". A 1 dp line at its foot. |
| `CoreDocumentRow.category` | Category | The small heading over a category's lines on the Detailed level, with the category's total. Without `amount` it heads a category on the Quantities level. |
| `CoreDocumentRow.line` | Line | One line on the Detailed level, with an optional `detail` under the name, e.g. "410.67 ft²" or "16 h at $52.00/h". |
| `CoreDocumentRow.subtotal` | Subtotal | The Subtotal, with a 1 dp line above it. |
| `CoreDocumentRow.markup` | Markup | The markup line, e.g. "Markup 15%", with optional per-category `rates` under the label. |

Design: the library's Document Row, Look=Client copy (Figma 66812:231760). The storyboard draws the types as `.sum-row`, `.cat-band`, `.line-row` with `.lsub`, `.sub-row` and `.markup-row` with `.rates` (CUJ 7 frames D2 and its foot), in the client copy colours (`.send-doc`).

## Usage

The Detailed level:

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    CoreDocumentRow.category(label: l10n.costSectionMaterials, amount: materialsTotal),
    for (final line in materialLines)
      CoreDocumentRow.line(label: line.name, amount: line.amount, detail: line.quantity),
    CoreDocumentRow.subtotal(label: l10n.previewSubtotalLabel, amount: subtotal),
    CoreDocumentRow.markup(label: markupLabel, amount: markupAmount, rates: formattedRates),
  ],
)
```

The Summary level:

```dart
CoreDocumentRow.summary(label: l10n.costSectionLabor, amount: laborTotal)
```

A heading on the Quantities level, with no amount:

```dart
CoreDocumentRow.category(label: l10n.costSectionEquipment)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `label` | `String` | Yes | The label at the start, already localised. It wraps onto more lines. |
| `amount` | `String` / `String?` | Yes, except on `category` | The amount at the end, already formatted. Null (only on `category`), empty or only spaces draws the label, and its detail or rates, alone. |
| `detail` | `String?` | No, `line` only | The small line under the name, 2 dp below it. Null, empty or only spaces draws no line. |
| `rates` | `List<String>` | No, `markup` only | The per-category rates under the label, 4 dp below it, each already formatted, e.g. `['Materials 20%', 'Labor +\$199.98']`. They are joined with " · " and wrap only between rates: a rate never breaks inside itself (storyboard `.rates .rt`). Empty entries and entries of only spaces are left out; with none left, no line is drawn. |

Keys for widget tests: `CoreDocumentRow.labelKey`, `amountKey`, `detailKey`, `ratesKey` and `lineKey` (the 1 dp line of the summary and subtotal rows).

## Styling

No row has a fill.

| Type | Padding (top, sides, bottom) | Height on one line | Label | Amount | Extra |
|---|---|---|---|---|---|
| `summary` | 16, 20, 16 | 56 | `bodyLargeMedium`, `textDark` | `bodyLargeSemiBold`, `textHeadline` | 1 dp `lineLight` line over its foot, inside the 56 |
| `line` | 8, 20, 8 | 40, or 62 with `detail` | `bodyLargeRegular`, `textDark` | `bodyLargeSemiBold`, `textHeadline` | `detail` in `bodyMediumRegular`, `textBody` |
| `category` | 20, 20, 8 | 44 | `bodySmallSemiBold`, `textDark` | `bodySmallSemiBold`, `textBody` | none |
| `subtotal` | 12, 20, 8, under the line | 41 | `bodyMediumRegular`, `textDark` | `bodyMediumSemiBold`, `textBody` | 1 dp `lineLight` line above it |
| `markup` | 16, 20, 16 | 56 | `bodyMediumMedium`, `textDark` | `bodyLargeSemiBold`, `textDark` | `rates` in `bodySmallRegular`, `textBody`; the amount is centred on the label and rates |

The amount is always one line, never cut and never broken inside itself (CUJ 7: "Money is never cut… A number never breaks inside itself."). It sits 16 dp from the label. The label and the detail wrap between words, and the rates between rates. When the amount needs more than half of the row, or the longest word of the label or detail, or a whole rate, does not fit beside it (for example at a large text size), the amount moves under the label, at the end, and the label gets the full row. If the amount is still wider than the row, it shrinks to fit. A parent that measures the row first, such as `IntrinsicHeight`, gets the same size the row lays out at. The row has its own transparent `Material`, so its text keeps the theme's default style even with no `Material` above it.

Figma's Client copy draws the Subtotal label in Body Medium/Medium and puts the rates under the whole Markup row. The storyboard, which is the source of truth, draws the Subtotal label in the regular weight and the rates under the label; this part follows the storyboard.

## Accessibility

Each row is read as one node, in this order: the label, the detail or the rates (joined with " · "), then the amount, e.g. "Flooring — floor area", "410.67 ft²", "$1,026.68". The category heading is read as a heading. No row is tappable. All text holds 4.5:1 on the page in both themes.

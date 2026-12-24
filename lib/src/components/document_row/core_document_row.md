# CoreDocumentRow Component

`CoreDocumentRow` is one row of the price list in the client document that the Preview screen shows (storyboard CUJ 7): a label at the start and an amount at the end. Each type has its own constructor.

| Constructor | Figma type | Used for |
|---|---|---|
| `CoreDocumentRow.summary` | Summary | One category's total on the Summary level, e.g. "Materials $1,436.62". A 1 dp line at its foot. |
| `CoreDocumentRow.category` | Category | The small heading over a category's lines on the Detailed level, with the category's total. Without `amount` it heads a category on the Quantities level. |
| `CoreDocumentRow.line` | Line | One line on the Detailed level, with an optional `detail` under the name, e.g. "410.67 ft²" or "16 h at $52.00/h". |
| `CoreDocumentRow.subtotal` | Subtotal | The Subtotal, with a 1 dp line above it. |
| `CoreDocumentRow.markup` | Markup | The markup line, e.g. "Markup 15%", with optional per-category `rates` on their own line under the row. |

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
| `label` | `String` | Yes | The label at the start, already localised. It wraps onto more lines. An empty label, or one of only spaces, fails an assert. |
| `amount` | `String` / `String?` | Yes, except on `category` | The amount at the end, already formatted. Only `category` may leave it out, with null, an empty string or only spaces. On every other type a blank amount fails an assert. |
| `detail` | `String?` | No, `line` only | The small line under the name, 2 dp below it. Null, empty or only spaces draws no line. |
| `rates` | `List<String>` | No, `markup` only | The per-category rates, each already formatted, e.g. `['Materials 20%', 'Labor +\$199.98']`. They go on their own line under the row, 4 dp below the label and the amount, at the full width (frame `cuj8-f7pc`), joined with " · ". The line wraps between rates: a rate breaks inside itself only when it alone is wider than the row. Empty entries and entries of only spaces are left out; with none left, no line is drawn. |

Keys for widget tests: `CoreDocumentRow.labelKey`, `amountKey`, `detailKey`, `ratesKey` and `lineKey` (the 1 dp line of the summary and subtotal rows).

## Styling

No row has a fill.

| Type | Padding (top, sides, bottom) | Height on one line | Label | Amount | Extra |
|---|---|---|---|---|---|
| `summary` | 16, 20, 16 | 56 | `bodyLargeMedium`, `textDark` | `bodyLargeSemiBold`, `textHeadline` | 1 dp `lineLight` line over its foot, inside the 56 |
| `line` | 8, 20, 8 | 40, or 62 with `detail` | `bodyLargeRegular`, `textDark` | `bodyLargeSemiBold`, `textHeadline` | `detail` in `bodyMediumRegular`, `textBody` |
| `category` | 20, 20, 8 | 44 | `bodySmallSemiBold`, `textDark` | `bodySmallSemiBold`, `textBody` | none |
| `subtotal` | 12, 20, 8, under the line | 41 | `bodyMediumRegular`, `textDark` | `bodyMediumSemiBold`, `textBody` | 1 dp `lineLight` line above it |
| `markup` | 16, 20, 16 | 56 | `bodyMediumMedium`, `textDark` | `bodyLargeSemiBold`, `textDark` | the label is centred on the amount, also with `rates`; the rates go in `bodySmallRegular`, `textBody`, on their own line under both, 4 dp below (76 with one line of rates) |

The amount is always one line, never cut and never broken inside itself (CUJ 7: "Money is never cut… A number never breaks inside itself."). It sits 16 dp from the label. The label and the detail wrap where the text allows a break, such as a space or after a slash (`4 days at $145.00/` then `day`), and the rates wrap between rates. When the amount needs more than half of the row, or the longest part of the label or detail that cannot wrap does not fit beside it (for example at a large text size), the amount moves under the label, at the end, and the label gets the full row. If the amount is still wider than the row, it shrinks to fit. Every row fills the width it is given, so a heading with no amount stays at the start in a parent that does not stretch it. A parent that measures the row first, such as `IntrinsicHeight`, gets the same size the row lays out at. The row has its own transparent `Material`, so its text keeps the theme's default style even with no `Material` above it.

Figma's Client copy draws the Subtotal label in Body Medium/Medium. The storyboard, which is the source of truth, draws it in the regular weight, and this part follows the storyboard. The rates go under the whole Markup row, as both the storyboard (frame `cuj8-f7pc`) and Figma draw them.

## Accessibility

Each row is read as one node, in this order: the label, the detail, then the amount, e.g. "Flooring — floor area", "410.67 ft²", "$1,026.68". The markup row reads its rates last, joined with " · ". The category heading is read as a heading. No row is tappable. All text holds 4.5:1 on the page in both themes.

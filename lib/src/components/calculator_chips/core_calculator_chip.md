# CoreCalculatorChip

A specialized chip for the calculator tape that supports nine types (`editable`, `disabled`, `active`, `result`,
`dashed`, `error`, `bracketOpen`, `bracketClosed`, `stale`), an optional label, a value, an optional factor icon
(+, -, etc), tap / long-press callbacks and an `inert` state that layers over any type. Uses semantic structuring for
accessibility.

## Usage

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.editable,
  label: 'Length',
  value: '22ft',
  onTap: () => debugPrint('chip tapped'),
);
```

## Properties

| Property                 | Type                     | Required | Default | Description                                                                                             |
|--------------------------|--------------------------|---------:|---------|---------------------------------------------------------------------------------------------------------|
| `type`                   | `CoreCalculatorChipType` |      Yes | —       | The variant of the calculator chip (`editable`, `disabled`, `active`, `result`, `dashed`, `error`, `bracketOpen`, `bracketClosed`, `stale`). |
| `value`                  | `String`                 |       No | `null`  | The numeric value or content displayed on the chip with heavy text style. For the bracket variants, the text inside the brackets — the chip draws the brackets. |
| `factor`                 | `CoreIconData?`          |       No | `null`  | An optional factor icon (e.g. `+`, `-`, `x`) displayed before the element.                              |
| `onTap`                  | `VoidCallback`           |       No | `null`  | Called when the chip is tapped. Ignored if type is `disabled` or the chip is `inert`.                   |
| `tapSemanticLabel`       | `String?`                |       No | `null`  | Screen-reader hint for the tap action ("double tap to …"). Requires `onTap` (asserted); a closed bracket's "reopen the bracket". Pass a localised string. |
| `semanticsLabel`         | `String?`                |       No | `null`  | Replaces the screen-reader label built from `label` and the drawn value. **Required** when type is `stale` (asserted), and the app must pass it for the bracket variants — their state is punctuation a screen reader skips. Pass a localised string. |
| `onLongPress`            | `VoidCallback`           |       No | `null`  | Called when the chip is long-pressed (the calculator opens provenance this way). Ignored if `disabled` or `inert`. |
| `longPressSemanticLabel` | `String?`                |       No | `null`  | Screen-reader hint for the long-press action. Requires `onLongPress` (asserted) and is withheld while `disabled`; pass a localised string. |
| `label`                  | `String?`                |       No | `null`  | The optional label displayed before the value. **Required** when type is `disabled`.                    |
| `inert`                  | `bool`                   |       No | `false` | Dims the chip to `CoreCalculatorChipTheme.inertOpacity`, ignores tap and long-press and reports the chip disabled, while keeping the look of its `type`. The chips before an open bracket, and after a reopened one, wait like this. |

## Long names

Inside a bounded width — the tape's `Wrap`, where a chip can be no wider than its row — a `label` longer than the
space left ends in an ellipsis (`Pitch-rise per 12i… 6in/12in`), so the chip stays inside the row and its value stays
whole: the value is the app's number, shorter than any row, and is the part that must be read. A chip without a label
shortens its value instead. The screen-reader label still carries the whole text. In an unbounded width, such as a
horizontal scroll view, nothing is shortened and the chip takes its full width.

An `error` chip is never shortened: its message is what the user reads to fix the tape, so a long one wraps onto more
lines and the chip grows taller (`Area and length cannot be` / `added`). Its corners are half the height of a one-line
chip, so a one-line error is the same pill as before and a wrapped one keeps round corners that do not cut into its
text (CA-1467).

## Types

On the tape an **outlined** chip is something the user typed and a **filled** chip is something the app worked out.

- **Editable**: Light layout with page background surface and focus borders. What the user typed.
- **Active**: Vivid background (e.g. green) indicating the property is actively changing or applied.
- **Disabled**: Grey, dimmed layout indicating an inactive property. Ignores tap and long-press.
- **Result**: Filled grey chip for an answer the app computed. Shares the `disabled` fill by design (prototype `.t-result`) but stays interactive so a long-press can open provenance.
- **Dashed**: Dashed teal outline for a tentative value — a bind offer (`Height: 8ft ?`) or a chip being edited in place.
- **Error**: Red fill with a regular-weight value for the dimension-error chip that backspace repairs. Keeps button semantics on purpose: it stays interactive like every variant but `disabled`, so the app can attach a repair action to tap or long-press.
- **Bracket open**: A bracket the user is still typing inside (UX design doc term 2.22, Section 7). The `active` green under a dashed teal edge, drawn without its closing bracket: `value: '3×4'` reads `(3×4`. The dash marks a chip that is unfinished (prototype decision Q3).
- **Bracket closed**: The same chip once closed: `(3×4)` on a blue fill under a solid teal edge. A tap reopens it, so `onTap` is the reopen action. Requires a `value` (asserted): an empty closed bracket is removed by the calculator, never drawn.
- **Stale**: An answer that is out of date because a chip before it is being edited (a reopened bracket, or a value changed in place). The `result` fill under a dashed grey edge, showing `CoreCalculatorChip.stalePlaceholder` (`—`) in place of a number so no out-of-date figure can be read; the label stays, so it reads `Calc —`. Takes no `value` (asserted). Stays interactive unless `inert`. The dash is punctuation a screen reader skips, which would leave "Calc" and no sign that the answer is pending, so `semanticsLabel` ("Calc, pending") is required (asserted).

A screen reader skips brackets and coreui has no localised words of its own, so both bracket variants announce the same "3 times 4" when built without a `semanticsLabel`. The app must pass `semanticsLabel` ("open bracket, 3 times 4" / "bracket, 3 times 4") for every bracket chip and, on the closed chip, `tapSemanticLabel` ("reopen the bracket").

| Type       | Background            | Border                      | Label/Value Color | Factor Color   | Shadow  |
|------------|-----------------------|-----------------------------|-------------------|----------------|---------|
| `editable` | `pageBackground`      | `outlineFocus`              | `textLink`        | `iconOrient`   | `small` |
| `disabled` | `backgroundGrayMid`   | `lineMid`                   | `textDark`        | `iconGrayMid`  | `null`  |
| `active`   | `backgroundGreenMid`  | `lineMid`                   | `textDark`        | `iconGrayDark` | `null`  |
| `result`   | `backgroundGrayMid`   | `lineMid`                   | `textDark`        | `iconGrayDark` | `null`  |
| `dashed`   | `backgroundBlueLight` | dashed `outlineFocus`       | `textLink`        | `iconOrient`   | `small` |
| `error`    | `alertRed`            | `alertRedOutline`           | `textDark`        | `iconRed`      | `small` |
| `bracketOpen` | `backgroundGreenMid` | dashed `outlineFocus`     | `textLink`        | `iconOrient`   | `null`  |
| `bracketClosed` | `backgroundBlueMid` | `outlineFocus`           | `textLink`        | `iconOrient`   | `null`  |
| `stale`    | `backgroundGrayMid`   | dashed `lineDarkOutline`    | `textDark`        | `iconGrayDark` | `null`  |

**Pressed.** While a finger is down on a chip that takes input, a `textHeadline` layer at 8 %
(`CoreCalculatorChipTheme.pressedOverlay`) covers the whole chip, with the chip's own corners (a wrapped error chip
keeps its `borderRadiusFor` corners). It goes away when the press ends or is cancelled. All eight tappable types get it
(`editable`, `active`, `result`, `error`, `dashed`, `bracketOpen`, `bracketClosed`, `stale`); a `disabled` or `inert`
chip does not change when pressed. The 8 % is the Figma Pressed variant's "State layer" (Editable `66782:201545`,
Active `66782:201549`). The colour is the storyboard's pressed layer, Text Color/Headline: near black in the light
theme and white in the dark one, so a pressed chip also changes on the dark page, whose fill is the same gray900 as
`backgroundDarkGray`. The layer is drawn on the visible chip only, never on the larger tap area around it.

**Focused.** When Tab moves to a chip that takes input, an `outlineFocus` edge 2 px wide
(`CoreCalculatorChipTheme.focusOutline`, twice the 1 px border, as on the other chips) is drawn over the chip's own
edge: dashed on the dashed variants (`dashed`, `bracketOpen`, `stale`), solid on the rest. It is drawn over the chip,
so the chip keeps its size. A touch tap does not focus the chip, so it draws no outline. Tab skips a `disabled` or
`inert` chip. `CoreCalculatorChip.outlineKey` finds the outline in tests.

**Tap area.** The visible chip is 30 px high, but every chip takes up at least 48 x 48 px
(`CoreCalculatorChip.minTapTargetSize`), with the visible chip centred in it, so it meets the 48 dp tap-target guideline.
A tap anywhere in that box reaches the chip. On the current tape of `CoreDisplayArea` the 48 px boxes of two rows touch,
so the rows are 48 px apart instead of 38 px, and the visible chips of two rows are 18 px apart instead of 8 px.
Previous-session cards keep 8 px between their rows' boxes, so their rows are 56 px apart. A chip narrower than 48 px,
such as a one-digit chip (about 36 px), is centred in a 48 px wide box, so the space beside it grows too: about 14 px to
a long chip instead of 8 px, and about 20 px between two such chips. `CoreCalculatorChip.pillKey` finds the visible chip
in tests.

The `error` value drops to `bodyMediumRegular` (the chip carries a sentence, not a number). The `dashed` outline is a
`CoreDashedBorderDecoration` applied in foreground position over the chip — `CoreCalculatorChipTheme.dashedOutline`
resolves it, and the solid border is painted transparent at the same width so every variant measures the same.

The tokens follow the Figma **Calculator Chip** component set (Design System page, node `58781:24269`, variants
`Editable` / `Disabled` / `Active` / `Result` / `Dashed` / `Error`, each with a `Factor` axis): `Result` is defined with
the `Disabled` fill and border, `Dashed` is `#EEFAFF` under a `#015B7C` dashed stroke with the value `8ft ?`, `Error` is
`#FEE4E2` inside a `#FECDCA` (`red200`) stroke with a 14 px regular value, and the outlined `Editable` / `Dashed` /
`Error` variants carry the small drop shadow while the filled ones sit flat. `alertRedOutline` was added for the error
stroke. The populated calculator screens (`61948:65013` result, `61948:65858` editing) use the same instances. Two
spec values stay off-grid and are not reproduced: the dashed stroke is 1.5 px with a 4 / 3 dash in Figma, here 1 px
with a 4 / 4 dash (`CoreSpacing.space1`) so every variant keeps the same border width.

The bracket chips follow the prototype (`.t-group` / `.t-group-open` in `construculator-prototype.html`) and the UX
design doc walkthroughs 12.6 and 12.8; there is no Figma variant for them. The open bracket wears the live green
every chip being typed into wears (`#cffce4`, `backgroundGreenMid`) and the closed one the prototype's blue
(`#d6eeff`, nearest token `backgroundBlueMid`), both under the teal the typed chips use. They sit flat like the other
filled chips; the prototype draws no shadows at all.

## Examples

### Editable Chip without Factor

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.editable,
  label: 'Length',
  value: '22ft',
  onTap: () {},
);
```

### Disabled Chip

Must have `label` and `value`. No tap or long-press events will execute.

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.disabled,
  label: 'Area',
  value: '410.67ft²',
  onTap: () {},
);
```

### Active Chip

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.active,
  label: 'Area',
  value: '410.67ft²',
  onTap: () {},
);
```

### Editable Chip with Factor

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.editable,
  value: '4in',
  factor: CoreIcons.addOperator,
  onTap: () {},
);
```

### Result Chip with provenance on long-press

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.result,
  label: 'Area',
  value: '410.67ft²',
  onLongPress: () => showProvenance(),
  longPressSemanticLabel: AppLocalizations.of(context).showProvenance,
);
```

### Dashed Chip (bind offer)

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.dashed,
  label: 'Height',
  value: '8ft ?',
  onTap: () => acceptBinding(),
);
```

### Error Chip

```dart
CoreCalculatorChip(
  type: CoreCalculatorChipType.error,
  value: 'Dimension error',
);
```

### A tape around a reopened bracket

Walkthrough 12.8: `2 + (3×4) × 5 = 70`, then the bracket chip is tapped. The chips after it wait, dimmed, and the
answer keeps its chip but reads `Calc —`.

```dart
Wrap(children: [
  CoreCalculatorChip(type: CoreCalculatorChipType.editable, value: '2', inert: true),
  CoreCalculatorChip(type: CoreCalculatorChipType.bracketOpen, factor: CoreIcons.addOperator, value: '3×4', semanticsLabel: l10n.openBracketChip('3×4')),
  CoreCalculatorChip(type: CoreCalculatorChipType.editable, factor: CoreIcons.multiplyOperator, value: '5', inert: true),
  CoreCalculatorChip(type: CoreCalculatorChipType.stale, label: 'Calc', semanticsLabel: l10n.calcPending, inert: true),
]);
```

**Inert opacity.** The prototype dims a waiting chip to 55 % (`.t-frozen`), which drops the typed teal to 2.7:1 on the
page. `CoreCalculatorChipTheme.inertOpacity` is 70 %, which keeps every variant's text and factor at or above the 3:1
floor WCAG 1.4.11 sets for user-interface components in both themes — a test composites every type's value, label and
factor over its fill at that opacity and asserts the ratio. WCAG 1.4.3 exempts an inactive control from the 4.5:1 text
floor, and an inert chip reports itself disabled so the automated contrast guideline treats it as one.

An inert chip draws its factor in the colour of its text (`CoreCalculatorChipTheme.factorColor(inert: true)`). The
light theme's `iconOrient` and `iconRed` sit between 3.5:1 and 4:1 on their fills and would fall to 2.4–2.8:1 at 70 %,
and the operator before a waiting `×5` is read as much as the number is.

The same test holds the teal edge of the typed variants (`editable`, `dashed`, `bracketOpen`, `bracketClosed`) at 3:1
against the page and the fill: on an `editable` chip the edge is all that separates the chip from the page. The grey
and red hairlines of the filled variants are outside the floor — they sit at 1.2–2.3:1 on their fills before any dim.

The 70 % against the prototype's 55 % is open with design, recorded on CA-1189.

### Bracket Chips

The operator before the bracket is the `factor`; `value` is what sits inside the brackets.

```dart
// Reads "+ (3×4" while the user types inside the bracket…
CoreCalculatorChip(
  type: CoreCalculatorChipType.bracketOpen,
  factor: CoreIcons.addOperator,
  value: '3×4',
  semanticsLabel: l10n.openBracketChip('3×4'),
);

// …and "+ (3×4)" once it closes; a tap reopens it.
CoreCalculatorChip(
  type: CoreCalculatorChipType.bracketClosed,
  factor: CoreIcons.addOperator,
  value: '3×4',
  semanticsLabel: l10n.bracketChip('3×4'),
  onTap: () => reopenBracket(),
  tapSemanticLabel: l10n.reopenBracket,
);
```

## Styling

The component uses theme-aware tokens from `AppColorsExtension` and `AppTypographyExtension`, managed within
`CoreCalculatorChipTheme`:

- **Padding**: `CoreSpacing.space2` horizontal, `CoreSpacing.space1` vertical.
- **Corner radius**: `BorderRadius.circular(CoreSpacing.space6)`
- **Label style**: `typography.bodySmallRegular`
- **Value style**: `typography.bodyMediumSemiBold` (`bodyMediumRegular` for `error`)
- **Icon size**: `CoreSpacing.space5`.
- **Shadow**: `CoreShadows.small` for `editable`, `null` otherwise.
- **Dashed outline**: `CoreSpacing.space1` dash / `CoreSpacing.space1` gap at `borderWidth`. `CoreCalculatorChipTheme.isDashed` decides which variants dash; `edgeColor` is the edge's colour whether solid or dashed, `borderColor` the solid side (transparent when dashed) and `dashedOutline` the decoration.
- **Value spacing**: the `space1` gap before the value is drawn only when a factor or a label precedes it, so a value-only chip sits centred.

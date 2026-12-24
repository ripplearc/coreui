# CoreProgressBar

A thin bar across the full width that shows that work is running, without hiding what is under it. Use it while a
search runs and the results from the last search stay on screen. Do not use a `CoreLoadingIndicator` there, because it
covers or replaces those rows.

The bar is indeterminate: a segment sweeps from the reading start to the end, again and again, until the bar is
removed. It has no determinate (percent) mode.

## Usage

```dart
CoreProgressBar(semanticLabel: l10n.searching)
```

### Over the rows kept from the last search

Put the bar between the search box and the rows, and keep the rows on screen while the new search runs. A 4 dp box that
is always there stops the rows from jumping when the bar comes and goes:

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    CoreSearchBox(type: CoreSearchBoxType.sheet, onChanged: search),
    const SizedBox(height: CoreSpacing.space2),
    SizedBox(
      height: CoreSpacing.space1,
      child: searching ? CoreProgressBar(semanticLabel: l10n.searching) : null,
    ),
    ...rowsFromTheLastSearch,
  ],
)
```

## Properties

| Property        | Type     | Required | Default | Description |
|-----------------|----------|----------|---------|-------------|
| `semanticLabel` | `String` | Yes      | none    | What a screen reader says while the bar shows, e.g. "Searching". Pass translated words. A blank label (empty or only spaces) fails an assert. |

`CoreProgressBar.barKey` is the key on the painted 4 dp strip, for tests.

## Look

The design library has no progress bar part: its Loader page (Figma 57576:16116) is the Lottie spinner only. The look
below was chosen for CA-1482:

| Part        | Value | Light | Dark |
|-------------|-------|-------|------|
| Height      | 4 dp (`CoreSpacing.space1`), the height of Material 3's linear bar | | |
| Width       | the full width the parent gives | | |
| Ends        | rounded, 2 dp radius (half the height) | | |
| Track       | `lineLight` | #EAECF0 | #344054 |
| Segment     | `buttonSurface`, 40% of the bar wide | #015B7C | #00AEE0 |
| Sweep       | 1.5 s per sweep, ease in and out, from just before the start to just past the end | | |

The segment meets 3:1 (WCAG 1.4.11) on the track and on the page in both themes: 6.37:1 on the track and 7.53:1 on the
page in light, and 4.05:1 and 6.87:1 in dark. The track on the page (1.18:1 light, 1.70:1 dark) only shows where the bar
is; the moving segment carries the meaning.

## Behaviour

- **Direction**: the sweep starts at the reading start, so it runs from the right in a right-to-left layout.
- **Less motion**: when the platform asks for less motion (`MediaQuery.disableAnimationsOf`), the segment stands still in
  the middle of the bar, so it does not read as a percent. It runs again when motion comes back.
- **Hidden routes**: under `TickerMode(enabled: false)` the sweep pauses. Flutter turns tickers off when an opaque page
  is pushed over the bar's route. A dialog over it leaves them on, so the bar keeps running under a dialog.
- **Removing it**: removing the bar stops its animation and disposes it. Nothing keeps running.
- **Taps**: the bar takes no taps and no focus. A tap on it reaches the widget under it.
- **Width**: the bar needs a bounded width (a `Column` with `stretch`, a `SizedBox`, or an `Expanded` in a `Row`). In an
  unbounded `Row` it cannot fill the width and throws, like any full-width part.

## Accessibility

The bar is one semantics node with `semanticLabel`. It has no actions and no focus, so it adds no tap target.

## Tests

- `test/components/loading/core_progress_bar_test.dart`: size, colours, the sweep and its easing, RTL, less motion,
  `TickerMode`, an opaque page and a dialog over it, removal and dispose, theme switch, repaints of the still bar, taps, odd parents and the label assert.
- `test/components/loading/core_progress_bar_a11y_test.dart`: one labelled node and the shared guidelines in both themes.
- `test/components/loading/core_progress_bar_contrast_test.dart`: 3:1 for the segment, from the painted pixels.
- `test/components/loading/core_progress_bar_golden_test.dart`: running, still, RTL, and over kept rows, light and dark.

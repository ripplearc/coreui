# CoreDisplayArea

A robust, self-contained, and gesture-driven multi-stage display area component designed for complex calculating or data-entry contexts. `CoreDisplayArea` provides a dynamic history panel, intrinsic animated transitions, and flexible UI states (such as typing indicators, error states, and dependent key handling). It is an ideal top-half companion to a custom software keyboard like `CoreKeyboard`.

## Overview

`CoreDisplayArea` is engineered to handle extensive historical data (previous calculator/data sessions) alongside current active inputs. It achieves a highly fluid user experience through vertical swipe gesture expansions, utilizing an intelligent multi-stage routing path determined by the density of the current session's content.

### Key Features
- **Adaptive Multi-Stage Expansion**: Intelligently switches between a 2-stage and 3-stage expansion trajectory based on the amount of current session data (determined by a 5-item `chipsList` threshold).
- **Interactive History Panel**: Supports rendering a scrollable list of current session chips (`CoreCalculatorChip`) and previous session histories (`CoreHistorySessionData`).
- **Rich State Management**: Natively supports `isTyping` indicators, comprehensive error states (`hasError`, `errorMessage`, `errorTitle`), and a row of dependent-key pills under the value (e.g. `Rate: $12.3/ft²` and `Waste: 10%` beneath a cost, or `Shown as: in/12in` beneath a pitch).
- **Haptic Feedback Integration**: Provides subtle physical cues (`HapticFeedback.lightImpact`/`mediumImpact`) as the user crosses different expansion thresholds.
- **Stage Callback Hooks**: Exposes `onStageChanged` to seamlessly synchronize and drive external spatial animations.
- **Stage Input**: `stage` hands the stage to the consumer, so a control outside the area can open the history.
- **Top Row End**: `topRowTrailing` is a fixed place for the calculator's History button, on the close icon's line at every stage.
- **Screen-Reader Actions**: `stageActions` offers the stages to a screen-reader user in place of the swipes.

---

## Usage Example

The component is highly customizable and pairs perfectly with a state management solution (e.g., BLoC) and a paired keyboard component.

```dart
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

CoreDisplayArea(
  // Both strings are required: localization is the consumer's responsibility.
  closeSemanticLabel: AppLocalizations.of(context).closeButton,
  historyPlaceholder: AppLocalizations.of(context).historyPlaceholder,
  label: 'Cost',
  value: '\$84.25',
  isTyping: false,
  dependentKeys: [
    CoreDependentKeyData(
      label: 'Rate',
      value: '\$14.5/sheet',
      kind: CoreDependentKeyKind.editable,
      onPressed: () => openRateEditor(),
    ),
    CoreDependentKeyData(
      label: 'Waste',
      value: '10%',
      kind: CoreDependentKeyKind.editable,
      onPressed: () => openWasteEditor(),
    ),
  ],
  onStageChanged: (DisplayAreaStage stage) {
    // React to the display area's current stage,
    // e.g., to animate the paired keyboard's height factor.
  },
  onClose: () {
    // Trigger reset or cleanup logic in your BLoC.
  },
  chipsList: const [
    CoreCalculatorChip(
      label: 'Width',
      value: '10ft',
      type: CoreCalculatorChipType.editable,
    ),
    // ... active input chip, completed chips, etc.
  ],
  previousSessions: const [
    CoreHistorySessionData(
      id: 'session-42',
      dateLabel: 'Yesterday',
      value: '10.5',
      chipsList: [...], // past chips
      workedFirstBand: CoreWorkedFirstBand(
        start: 0,
        end: 1,
        semanticsLabel: 'Worked first, 2 plus 3, equals 5',
      ),
    ),
  ],
  onPreviousSessionTapped: (id) => controller.restoreSession(id),
  restoreSemanticsLabel: 'Restore this calculation',
)
```

---

## Expansion Behavior & Interaction Mechanics

The component monitors `onVerticalDragEnd` velocities to cycle through `DisplayAreaStage` enum values: `collapsed`, `expandedCurrent`, `expandedPrevious`, and `fullScreen`.

The expansion logic uses a smart threshold logic (`chipsList.length > 5`) to determine the path:

**When `chipsList` has 5 or fewer items (2-Stage Path):**
1. **1st Swipe (Down)**: Skips `expandedCurrent` and transitions directly to `DisplayAreaStage.expandedPrevious` to reveal previous sessions immediately, as the current chips already fit.
2. **2nd Swipe (Down)**: Transitions to `DisplayAreaStage.fullScreen` for a complete, page-filling historical view.

**When `chipsList` has more than 5 items (3-Stage Path):**
1. **1st Swipe (Down)**: Transitions to `DisplayAreaStage.expandedCurrent` to reveal the overflow of the current session chips.
2. **2nd Swipe (Down)**: Transitions to `DisplayAreaStage.expandedPrevious`, pushing the view down further to reveal past session data.
3. **3rd Swipe (Down)**: Transitions to `DisplayAreaStage.fullScreen`.

*Note: Swiping up with a negative velocity reverses the progression stage-by-stage back to `collapsed`.*

### Who owns the stage

Without `stage` the area keeps its own stage: a swipe moves it and `onStageChanged` reports the move.

With `stage` the consumer owns it. The area always shows the stage it is given, and a swipe only reports the stage it asks for; the area moves once that stage comes back in. One owner, for example the calculator's BLoC, then decides the stage for the display and for the keypad beside it:

```dart
CoreDisplayArea(
  stage: state.historyStage,
  onStageChanged: (stage) => bloc.add(HistoryStageChanged(stage)),
  // ...
)

// View on the "Saved to history" card
onView: () => bloc.add(const HistoryStageChanged(DisplayAreaStage.fullScreen)),
```

- A new `stage` animates over the same 300 ms as a swipe. It gives no haptic feedback and is not reported back.
- Any stage can follow any other: `collapsed` to `fullScreen` is one move.
- A stage the consumer sets is shown even when `previousSessions` is empty. A swipe still never opens `expandedPrevious` or `fullScreen` over an empty history, and a swipe up from such a `fullScreen` skips the empty peek.
- When the last session goes while `expandedPrevious` or `fullScreen` is shown, the area asks for the stage under it (`expandedCurrent` for more than 5 chips, `collapsed` otherwise) after that frame, unless the same build also sets a new `stage`.

### The top row's end

`topRowTrailing` holds one 48 dp control at the end of the top row, for example the calculator's History button. It never moves:

- Its 48 dp square starts 8 dp below the top of the area and ends 12 dp from the area's edge, at every stage and whatever is on the tape. The close icon is centred on the same line in `collapsed` and `expandedCurrent`.
- The row beside it gives up 44 dp: the chips wrap before it, and the placeholder and `emptyTapeTrailing` end before it. The units pill leaves when the tape gets a chip; this control stays. In `expandedPrevious` the first date wraps before it.
- In `fullScreen` it shares its row with `historyTitle`, and the list scrolls under that row.
- The widget keeps its element, and so its focus, from stage to stage.
- Without it every row is laid out as before.

```dart
CoreDisplayArea(
  stage: state.historyStage,
  onStageChanged: (stage) => bloc.add(HistoryStageChanged(stage)),
  topRowTrailing: CoreStandardIconButton(
    icon: CoreIcons.history,
    semanticLabel: l10n.historyButton,
    focusNode: historyButtonFocus,
    onTap: () => bloc.add(const HistoryOpened()),
  ),
  historyTitle: l10n.historyButton,
  historyTitleFocusNode: historyTitleFocus,
  historyEmptyState: Text(l10n.historyEmpty),
  // ...
)
```

The area moves no focus itself. An app that opens the list from the button moves the focus to `historyTitleFocusNode`, and back to the button's node when the list closes.

### Large text

The collapsed area is 228 dp tall at the default text size and at any smaller one. At a larger text size it grows with what it shows, up to 228 dp times the scale of the text, so the value stays visible: at 200% a chip, a two-line label and the value need about 240 dp, and the area is that tall. Past that limit the area still cuts what does not fit. The scale is read from the chips' value text (`bodyMediumSemiBold`, 14 dp), because small text grows the most. A widget in `labelTrailing` moves the limit up by what it adds to a one-line title row, 22 dp at the default text size: two rows of chips, the value and a row of pills under it then need 240 dp. Each of the two chip rows the collapsed tape shows is as tall as a chip's 48 dp box, or as the chip's visible pill once the text makes that taller, from about 190% text up. The close icon of the collapsed area is centred on the first row at every text size and stays beside that row when the chips wrap onto more rows. In `expandedCurrent` the icon is not centred on the chips, which have 12 dp of padding above them there: it stays at the top of the row, where it is at the default text size, at every text size. With `topRowTrailing` the icon is centred on that widget's square in both stages, so the two stay on one line.

---

## Integration Guide: Keyboard Sync (Showcase Pattern)

When `CoreDisplayArea` is paired with a keyboard on a screen, the recommended UX pattern is to push the keyboard off-screen progressively as the display area expands.

Use a `TweenAnimationBuilder` wrapping your keyboard widget. Drive the `end` value of the tween using the current `DisplayAreaStage` provided by `onStageChanged`:

```dart
TweenAnimationBuilder<double>(
  tween: Tween<double>(
    begin: 1.0,
    end: switch (_currentStage) {
      DisplayAreaStage.collapsed => 1.0,
      DisplayAreaStage.expandedCurrent => 0.95, // Slight dip
      DisplayAreaStage.expandedPrevious => 0.75, // Moderate dip
      DisplayAreaStage.fullScreen => 0.0,       // Fully hidden
    },
  ),
  duration: const Duration(milliseconds: 300), // Matches _kDisplayAreaAnimationDuration
  curve: Curves.easeInOut,
  builder: (context, factor, child) {
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: factor,
        child: child, // Your CoreKeyboard
      ),
    );
  },
)
```

---

## API Reference

### Layout & Text Properties
| Property | Type | Default | Description                                                                                                                                                                   |
| :--- | :--- | :--- |:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `label` | `String` | `''` | Main label text shown in the label section (e.g., 'Rise', 'Run'). A label longer than the row wraps onto a second line and ends in an ellipsis after that, so `Pitch-rise per 12in run` stays inside a phone's width. While `isTyping` is true the typing dots sit beside the last line, right after the label's longest line. |
| `value` | `String` | `''` | Main value text shown prominently in the value section.                                                                                                                       |
| `historyPlaceholder` | `String` | **required** | Text displayed in the history panel when `chipsList` is empty. Has no default — pass a localized string from your app's localization layer. |
| `emptyTapeTrailing` | `Widget?` | `null` | A widget at the end of the row that shows `historyPlaceholder` while `chipsList` is empty — the calculator's System of units pill. The placeholder takes the width that is left and wraps, so the two never overlap. Left out once the tape has a chip, and in `expandedPrevious` and `fullScreen`, where the close row is hidden. With a widget in the slot the row is at least 48 dp tall, 8 dp more than the 40 dp close icon alone. A small `CoreButton` already meets the 48 dp tap target (its 36 dp body sits in its own 48 dp hit area), so it needs no second one. The close icon and the widget stay at the top of the row, and a widget taller than 48 dp starts at the row top: a placeholder that wraps past them at a large text size grows the row downward and moves neither. When the placeholder's longest word no longer fits beside the widget, as on a 320 dp phone at 200% with `topRowTrailing` set, the widget moves under the placeholder, at the end: no word breaks, and the value stays in view. |
| `topRowTrailing` | `Widget?` | `null` | A control at the end of the top row that stays in every stage and never moves — the calculator's History button. Laid out in a 48 dp square. See [The top row's end](#the-top-rows-end). |
| `labelTrailing` | `Widget?` | `null` | A widget at the end of the title row, right of `label`: a `CoreUnitSwitch` with the answer in its other units. The label keeps its width first and leaves at least 48 dp; the widget gets the rest, less a 16 dp gap, and sits at the end of it, so it must take less than its own width when there is not enough, as `CoreUnitSwitch` does by scrolling. With a widget in the slot the row is at least 48 dp tall, where the label alone is 26 dp. It shows in every stage, also with no `label`. Pass `null` for a display that never shows other units. When some answers have other units and some have none, such as a cost, pass an empty box (`const SizedBox.shrink()`) for those that have none. The row then stays 48 dp high, and the value does not move. |
| `workedFirstBand` | `CoreWorkedFirstBand?` | `null` | The chips of `chipsList` a grey band is drawn behind: the part of the chain that is worked first, `2` and `+3` in `2 + 3 × 4` (UX Design Doc rule 4.6). `start` and `end` are chip indexes, inclusive. The band is drawn behind the chips, so no chip moves and the gaps do not change. It reaches 6 dp past the chips at each side and 4 dp above and below, with 12 dp corners and a 1 px edge; chips on one run share a box and a span that wraps gets a box per run. A span that runs past the last chip stops at the last chip, and one that starts past it draws nothing, so the band is never behind the error chip. It fades in over 150 ms when the span arrives and out the same way when it goes, while the chips it was behind are still on the tape; when the tape is replaced or cut short, in the same build or later, while it fades, it goes at once. A screen reader hears `semanticsLabel` once, then each chip as its own stop. A session shows its own band through `CoreHistorySessionData.workedFirstBand`. |

### State Properties
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `isTyping` | `bool` | `false` | When `true`, displays a typing-animation indicator next to the `label`. |
| `hasError` | `bool` | `false` | Toggles the error state layout. |
| `errorTitle` | `String` | `''` | Replaces the standard value display when `hasError` is `true`. |
| `errorMessage` | `String` | `''` | Displayed dynamically as an error chip when `hasError` is `true`. |

### History Data
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `chipsList` | `List<CoreCalculatorChip>` | `[]` | Ordered list of current-session chips displayed in the history panel. Controls the adaptive expansion threshold. |
| `previousSessions` | `List<CoreHistorySessionData>` | `[]` | Past session data revealed natively in `expandedPrevious` and `fullScreen` stages. |
| `historyTitle` | `String?` | `null` | The title over the list in `fullScreen`, a heading for screen readers. Empty shows none. |
| `historyTitleFocusNode` | `FocusNode?` | `null` | Focus node for `historyTitle`, for an app that moves the focus to the list when it opens it. The title is never a stop for the Tab key. |
| `historyEmptyState` | `Widget?` | `null` | Shown in `fullScreen` in place of the list while `previousSessions` is empty. With it the area also stays in `fullScreen` when the last session goes there. |

#### `CoreHistorySessionData`
| Field | Type | Description |
| :--- | :--- | :--- |
| `dateLabel` | `String` | When the session happened — "Today", "May 27, 2025". |
| `chipsList` | `List<CoreCalculatorChip>` | The tokens that produced the calculation. |
| `value` | `String` | The evaluated result. |
| `id` | `String?` | Identifies the session to the consumer. Optional: a session with no `id` — or with an empty one, which the consumer could not look up either — renders as a plain card that reports nothing when tapped, so callers written before the field keep compiling. Ids must be unique across `previousSessions` — a repeated one cannot say which session was tapped, and is asserted against. |
| `workedFirstBand` | `CoreWorkedFirstBand?` | The band behind the chips the chain worked first, worked out again from the keys when the session is shown. `null`, the default, draws none. It is drawn as on the tape, with no fade. In a card that can be restored the card is one stop for a screen reader, and `semanticsLabel` is read as part of it, before the chips. |

### Callbacks & Actions
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `stage` | `DisplayAreaStage?` | `null` | The stage to show, owned by the consumer. `null` leaves it to the area and its swipes. See [Who owns the stage](#who-owns-the-stage). |
| `onStageChanged` | `void Function(DisplayAreaStage)?` | `null` | Triggered when the expansion stage transitions. With `stage` set, triggered when the area asks for another stage. |
| `onPreviousSessionTapped` | `ValueChanged<String>?` | `null` | Called with a session's `id` when its card is tapped, so the consumer can restore that tape. Only sessions carrying an `id` are tappable. Requires `restoreSemanticsLabel`. |
| `onClose` | `VoidCallback?` | `null` | Triggered when the user taps the top-right close icon (which is hidden in `expandedPrevious` and `fullScreen` modes). |
| `onPressedDependentKey` | `VoidCallback?` | `null` | **Deprecated** — action fired when the legacy single dependent-key pill is tapped. Use `CoreDependentKeyData.onPressed`. |

### Dependent Keys
An answer keeps its assumption on screen. `dependentKeys` renders an end-aligned row of pills under the value; when the pills outgrow the width the row scrolls horizontally with the trailing pill anchored in view.

| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `dependentKeys` | `List<CoreDependentKeyData>` | `[]` | The pills rendered under the value, in order. |

#### `CoreDependentKeyData`
| Property | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `label` | `String` | Yes | The descriptive prefix (`Rate`, `Shown as`, `Re-input 38.30° as`). A colon is appended for `editable` / `toggle` unless the label already ends with one; an `offer` label is used as written. |
| `value` | `String` | Yes | The bold value after the label (`$12.3/ft²`, `in/12in`, `38°30′`). |
| `kind` | `CoreDependentKeyKind` | Yes | `editable`, `toggle` or `offer` — see below. |
| `onPressed` | `VoidCallback?` | No | Tap handler. `null` renders the pill disabled. |
| `semanticsLabel` | `String?` | No | Overrides the announced label; defaults to the visible label and value. |
| `semanticsHint` | `String?` | No | Screen-reader hint announced after the label — what a tap does (`Edits the rate`, `Changes how the pitch is shown`), the spoken counterpart of the trailing icon. Pass a localised string; no default. |
| `look` | `CoreDependentKeyLook` | No | `pill` (the default) or `textLabel` — see Looks below. |
| `testKey` | `Key?` | No | The key the pill carries for Patrol and widget tests (`ValueKey('calc_dep_pill_sheet_size')`). `null` takes `CoreDisplayArea.dependentKeyTestKey(index)` — `calc_dep_pill_<index>` by position in the rendered row. |

#### Kinds
| Kind | Meaning | Trailing icon | Example |
| :--- | :--- | :--- | :--- |
| `editable` | Opens an editor for the assumption the result was computed with. | ✎ `CoreIcons.edit` | `Sheet size: 48in × 94.49in`, `Rate: $12.3/ft²`, `Waste: 10%`, `Density (concrete): 4,050lbs/yd³` |
| `toggle` | Cycles or swaps a reading of the value already on screen without changing it. | ⇄ `CoreIcons.swapHorizontal` | `Shown as: in/12in` → degrees → grade |
| `offer` | A one-time offer that rewrites the number; the app removes it once accepted. | none | `Re-input 38.30° as 38°30′` |

#### Looks
| Look | Drawn as |
| :--- | :--- |
| `pill` | The white pill below. The default. |
| `textLabel` | Text and the trailing icon, with no box, no border and no shadow: the price and the waste of a cost (`$12.30/ft²`, `Add waste`, `Waste: 7%`). |

A `textLabel` is 44 dp tall in a 48 dp tap box, with 4 dp inside each end. Two labels stand 8 dp apart, as two pills do. The name is `bodyMediumRegular` and the value `bodyMediumSemiBold` in `textHeadline`, 4 dp before the 20 dp icon in `iconDark`. A name with an empty `value` gets no colon (`Add waste`). Pressed, it shows an 8% layer; focused by the keyboard, a 3 dp `outlineFocus` ring inside its edge; without `onPressed` the text is `textDisable` and the icon `iconGrayLight`. Kinds, semantics and test keys are the same for both looks, and one row can hold both.

Every `pill` is a `CoreButton` (medium, secondary, small shadow, a 1 px `lineMid` hairline instead of the secondary button's 2 px outline) exposing `button: true` with its label, so the three kinds are distinct both visually and to screen readers. All strings come from the consumer — the row holds no defaults.

The pill follows the Figma **Dependent Key Chip** component set (Design System page, node `66225:151236`, variants `Editable` / `Toggle` / `Offer`): a 40 px pill with a 1 px `#D0D5DD` (`lineMid`) border, a 12 px regular label and 12 px semibold value, the edit icon on `Editable`, the swap-horizontal icon on `Toggle` and no icon on `Offer`; the populated screens (`61948:65013`) render it white with the small shadow, right-aligned under the value.

#### Deprecated single-pill adapter
`dependentKeyLabel`, `dependentKeyValue` and `onPressedDependentKey` still render, as one `editable` pill appended after `dependentKeys`, but are deprecated and will be removed in the next minor release. `resolvedDependentKeys` (`@visibleForTesting`) exposes the merged list `build` renders.

#### Test keys
Every pill carries a stable `Key`, so a Patrol journey or a widget test taps it with `find.byKey`: `CoreDependentKeyData.testKey`, or `CoreDisplayArea.dependentKeyTestKey(index)` (`calc_dep_pill_0`) by position in the rendered row (the deprecated single pill is the last one). The keyboard's keys (`calc_key_<enum name>` / `calc_key_<id>`) and the suggestion strip's chips (`calc_strip_chip_<index>`) follow the same scheme.

### Accessibility
| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `closeSemanticLabel` | `String` | **required** | The semantic label announced by screen readers for the close icon. Has no default — pass a localized string so screen readers announce it in the user's language. |
| `stageActions` | `CoreDisplayStageActions?` | `null` | The words of the three screen-reader actions of the display, and `displayLabel`, its name while the tape has chips but no label or value. `null` adds no action. |
| `restoreSemanticsLabel` | `String?` | `null` | The label announced for a tappable session card. Asserted non-null whenever `onPreviousSessionTapped` is given: a control a screen reader cannot announce is invisible to it. |

A tappable session card is marked `button: true` and carries `restoreSemanticsLabel`. It is an `InkWell` whose splash is `NoSplash.splashFactory` and whose highlight and hover colours are cleared, as `CoreCalculatorChip`, `CoreSearchRowItem` and `CoreCheckRowItem` do: the design gives a card no pressed or hover state, so the ink is hidden rather than the `InkWell` dropped — a bare `GestureDetector` would announce a button that keyboard, D-pad and switch-access users cannot reach. The keyboard focus highlight is deliberately left in place, because it is what those users navigate by. The history goldens are untouched by the change.

`restoreSemanticsLabel` is asserted at the constructor, and an assert is gone in release. A card whose label is missing or empty therefore stays a plain card rather than becoming a button announced only by the date and value it already reads out — the same call `Toast.receipt` makes for its second action.

The `InkWell` sits on a `Material(type: MaterialType.transparency)` of its own, as the library's other `InkWell`s do. Without one, a host that embeds the display area outside a `Scaffold` throws "No Material widget found" — which it did not before the card became tappable.

A tappable card is one control, and it takes three widgets to hold that true for the three ways a user reaches it. A chip carrying its own `onTap` is otherwise live in all three.

- `IgnorePointer` — touch. Without it the chip wins the gesture arena and most of the card is a dead zone for restore.
- `ExcludeFocus` — keyboard. `IgnorePointer` stops the pointer, not the focus, so the chip stays a tab stop inside the card and Enter runs a past session's chip action.
- `MergeSemantics` — screen readers. Neither of the other two changes the semantics tree: the chip stays a node flagged `isButton` and `isEnabled` that carries no `tap` action, so a swipe lands on a button that answers nothing. Merging folds it into the card, which keeps its text in the announcement instead of dropping it the way `ExcludeSemantics` would.

Merging unions the merged nodes' flags, so the card states `enabled: true` for itself. Without it a `CoreCalculatorChipType.disabled` chip — which is how a past session's chips are normally drawn — hands the card its own disabled state, and a screen reader announces a working Restore button as unavailable.

Chips in a past session are not interactive by touch, by keyboard or to a screen reader.

The value text is a **live region**: a screen reader announces the new value (or `errorTitle`) whenever it changes, so a result computed from the keyboard is heard without moving focus. Each dependent-key pill announces its label (or `CoreDependentKeyData.semanticsLabel`) followed by `CoreDependentKeyData.semanticsHint`.

With `stageActions` the value, or the display itself while it is empty, also carries three **custom actions**, so a screen-reader user reaches every stage without the swipe:

| Action (`CoreDisplayStageActions`) | Goes to | Offered |
| :--- | :--- | :--- |
| `showWholeTapeLabel` | `expandedCurrent` for more than 5 chips, `collapsed` otherwise, where the whole tape is already in view | always |
| `showEarlierSessionLabel` | `expandedPrevious` | when there is a session |
| `openHistoryLabel` | `fullScreen` | when there is a session or a `historyEmptyState` |

Each action asks for its stage through `onStageChanged`, as a swipe does, then reads the new stage politely with its own announcement. An action with an empty name is left out, and an empty announcement is not read. The value keeps its place in the semantics tree at every stage, so the focus stays on it. While there is no value to read, and no `errorTitle` in its place, the display itself is that one stop, at every stage: it reads `label` in place of the drawn text. Without a label it reads `historyPlaceholder` over an empty tape, and `CoreDisplayStageActions.displayLabel` once the tape has a chip, as after `2 + (`, so the hint is read only while it is true. What is inside, such as the buttons and the sessions, keeps its own stops.

---
*Architectural Note: `CoreDisplayArea` heavily utilizes `AnimatedSize` aligned to `Alignment.topCenter` for its fluid layout transitions and relies on a deliberately calibrated swipe velocity threshold (`80px/sec`) to ensure intention-driven gestures without accidental triggers.*

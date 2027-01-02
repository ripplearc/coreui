# Toast Component

The Toast component is a notification widget that displays temporary messages to users. It supports different types of
notifications (error, warning, info, success), the receipt that offers `Undo`, and the dark acknowledgement that
reports a finished task.

## Usage

```dart
// Error toast
Toast.error(
  description: 'An error occurred',
  closeLabel: 'Close',
  title: 'Error', // Optional
  onClose: () {}, // Optional
  actionLabel: 'View', // Optional, travels with onAction
  onAction: () {},
);

// Warning toast
Toast.warning(
  description: 'Warning message',
  closeLabel: 'Close',
);

// Info toast
Toast.info(
  description: 'Information message',
  closeLabel: 'Close',
);

// Success toast
Toast.success(
  description: 'Operation successful',
  closeLabel: 'Close',
);

// Receipt toast — confirms a session was banked and offers Undo
Toast.receipt(
  description: 'Saved to history',
  highlight: 'Calc 60ft²',
  actionLabel: 'Undo',
  onAction: controller.undoBanking,
  secondaryLabel: 'View', // Optional, travels with onSecondary
  onSecondary: controller.openHistory,
  onClose: removeTheToast,
);

// Acknowledgement toast — reports a finished task, no action, no close button
Toast.acknowledgement(description: 'Added to Bedroom 2');
```

## Properties

### Common Properties (Available in all factory constructors)

| Property      | Type            | Required | Description                                                           |
|---------------|-----------------|----------|-----------------------------------------------------------------------|
| `description` | `String`        | Yes      | The main message to be displayed in the toast                         |
| `closeLabel`  | `String`        | Yes      | The screen-reader label of the close x. It is not drawn               |
| `title`       | `String?`       | No       | Optional title text displayed above the description                   |
| `onClose`     | `VoidCallback?` | No       | Called when the toast closes, from the close x or after the text button. Without it, the close x pops the current route; the text button never pops one, because its action may have just opened a page |
| `actionLabel` | `String?`       | No       | A text button beside the close x — "View". At most 120 dp wide; a longer label ends in an ellipsis on one line, so the message and the x keep their room. Travels with `onAction` |
| `onAction`    | `VoidCallback?` | No       | Fires when the text button is tapped, then `onClose` fires; with `onClose` it fires once. The text button never pops a route, so pass `onClose` to remove the alert; without it, `onAction` fires on every tap |

### Toast.receipt Properties

`Toast.receipt` takes no `closeLabel`: it dismisses itself, so it carries no close button.

| Property         | Type            | Required | Description                                                                         |
|------------------|-----------------|----------|-------------------------------------------------------------------------------------|
| `description`    | `String`        | Yes      | The lead, set in the heavier weight — "Saved to history"                            |
| `actionLabel`    | `String`        | Yes      | The primary action's label — "Undo". A label too long for its room wraps between words and makes the receipt taller |
| `onAction`       | `VoidCallback`  | Yes      | Fires at most once. Answering the toast cancels the auto-dismiss and dismisses it through `onClose` |
| `highlight`      | `String?`       | No       | The tail after a middot, naming what was saved — "Calc 60ft²"                        |
| `secondaryLabel` | `String?`       | No       | The quieter second action — "View". Travels with `onSecondary` |
| `onSecondary`    | `VoidCallback?` | No       | Fires when the second action is tapped. Answers the toast the same way `onAction` does — whichever is tapped first wins, and the other is locked out |
| `onClose`        | `VoidCallback`  | Yes      | The single dismissal path: fires once, either when `duration` elapses or when an action answers the toast. Required, because it is the only way a receipt leaves the screen |
| `duration`       | `Duration?`     | No       | Auto-dismiss delay, 5 s by default. `null` keeps the toast until something else removes it, and so does an active screen reader. A timed receipt holds its message to two lines and ends it in an ellipsis; a receipt that stays until it is answered, which is one with `null` here or a timed one a screen reader holds open, wraps its whole message onto as many lines as it needs |
| `wrapsWholeMessage` | `bool?`      | No       | `true` wraps the whole message, `false` holds it to two lines and an ellipsis. `null`, the default, follows the rule in the `duration` row. `CoreToast.showReceipt` sets it under `disableTimers()`, so a test shows the receipt as it ships |

### Toast.acknowledgement Properties

| Property      | Type     | Required | Description                                             |
|---------------|----------|----------|---------------------------------------------------------|
| `description` | `String` | Yes      | The whole message — "Added to Bedroom 2". Localised by the caller |

It takes no `closeLabel` and no `onClose`: whoever shows it removes it. Through
`CoreToast.showAcknowledgement` that is a 4 s timer.

## Factory Constructors

### Toast.error

Creates a toast with error styling (red background and icon).

### Toast.warning

Creates a toast with warning styling (orange background and icon).

### Toast.info

Creates a toast with information styling (blue background and icon).

### Toast.success

Creates a toast with success styling (green background and icon).

### Toast.receipt

Creates the self-dismissing confirmation the calculator shows when a session is
banked: "**Saved to history** · Calc 60ft²" with `Undo`, and optionally `View`.
It differs from the other four variants in shape as well as content — one line
of text rather than a stacked title and description, an outlined surface rather
than a flat tinted one, an action instead of a close button.

### Toast.acknowledgement

Creates the dark toast that reports a finished task: a green tick and one line of
white text, with no action and no close button. Use it when there is nothing to
undo; use `Toast.receipt` when there is.

## Visual Properties

Each toast type has specific styling:

- **Error Toast**
    - Background Color: `CoreAlertColors.red`
    - Icon Color: `CoreIconColors.red`
    - Icon: `CoreIcons.error`

- **Warning Toast**
    - Background Color: `CoreAlertColors.orange`
    - Icon Color: `CoreIconColors.orange`
    - Icon: `CoreIcons.warning`

- **Info Toast**
    - Background Color: `CoreAlertColors.blue`
    - Icon Color: `CoreIconColors.blue`
    - Icon: `CoreIcons.info`

- **Success Toast**
    - Background Color: `CoreAlertColors.green`
    - Icon Color: `CoreIconColors.green`
    - Icon: `CoreIcons.success`

- **Receipt Toast**
    - Background Color: `CoreBackgroundColors.backgroundBlueLight`
    - Border: 1 px `CoreBorderColors.lineHighlight`
    - Icon Color: `CoreIconColors.dark`
    - Icon: `CoreIcons.success`
    - No shadow, and a `CoreSpacing.space3` corner radius rather than 8
    - `CoreSpacing.space1` of vertical padding rather than `space3`: the row
      inside is already pinned to the 48 dp tap-target height, which also keeps
      a receipt with a highlight and one without at the same height

- **Acknowledgement Toast**
    - Background Color: `backgroundDarkGray` in the light theme, `backgroundGrayMid`
      in the dark theme
    - Tick: `CoreIcons.checkMark` at 21.3 dp (a 15.6 dp wide glyph, 65 % of the
      circle) in `textInverse`, centred on a 24 dp `statusSuccess` circle
    - Height: at least 48 dp, like the library Toast
    - Text: `CoreTypography.bodyMediumSemiBold` in `textInverse` (light) or
      `textHeadline` (dark)
    - Shadow: `CoreShadows.floating`; a `CoreSpacing.space3` corner radius

## Accessibility

The Toast component includes semantic labels for accessibility:

- The entire toast is marked as a container
- The close button is marked as a button
- The title (if present) is used as the primary label
- The description is used as a hint when a title is present
- The close x has its own semantics node, labelled with `closeLabel`; the
  alert's text button has its own node, labelled by its text
- The close x takes keyboard focus: Tab reaches it and Enter or Space closes the
  alert. It is an `InkWell` with its own `Material`, so it works on any parent
- A receipt's lead and highlight are read as one label ("Saved to history · Calc 60ft²")
- Both actions stand 48 dp tall, the Android tap-target minimum. The design draws
  the `Undo` pill at ~29 dp; it is rendered at 48 dp instead, because a tap target
  under 48 dp is an accessibility defect. The 48 dp stays until design updates the
  frame — see **Open with design** below.
  `androidTapTargetGuideline` does not fire on `CoreButton`'s semantics node at
  all, so the height is asserted directly rather than assumed covered by it
- Both actions answer a tap anywhere in that 48 dp box. `View` is an `InkWell`
  with its ink turned off rather than a `GestureDetector`, which would defer
  hit testing to its child and leave the top and bottom 12 dp dead — and which
  takes no keyboard or D-pad focus at all
- `View` has its own `Material`, so it works on a coloured parent or with none.
  Like the alert's text button, its label turns `buttonPress` (at the same 85 %
  opacity) while pressed, and Tab focus draws a 3 px `outlineFocus` ring 12 dp
  beside and 5 dp above and below the label. Neither is a tint over the 48 dp box
- `secondaryLabel` and `onSecondary` are asserted to travel together: an
  interactive control with no label is invisible to a screen reader. The pair is
  resolved once, so the width the row holds back for the second action and the
  decision to draw it cannot disagree — an assert is gone in release
- `View` carries no `Semantics` label of its own. Its `InkWell` node merges with
  the label below it, so setting both announces the label twice
- Guideline checks live in `test/components/toast/toast_a11y_test.dart`, beside
  the component's other tests and matching `display_area_a11y_test.dart`.
  Semantics-tree assertions stay in `toast_widget_test.dart`
- A receipt carries no close button, so its timer is the only way it leaves. When
  `MediaQuery.accessibleNavigationOf` is true the timer does not start at all, the
  way `SnackBar` persists an action for assistive tech: a window a screen-reader
  user cannot reach in time is worse than no window

- An acknowledgement is a live region, so a screen reader reads its message when
  it appears. It has nothing to tap, so its 4 s timer runs whether or not a screen
  reader is on
- An acknowledgement's tick keeps 3:1 against its circle in both themes. White on
  the dark theme's `statusSuccess` (green400) is 2.3:1, so the tick takes
  `textInverse`, which is dark there (7.6:1)

## Styling

- Padding: Horizontal `CoreSpacing.space4`, Vertical `CoreSpacing.space3`
  (`CoreSpacing.space1` for a receipt, whose actions already stand 48 dp tall)
- An alert without a title is the library's Small alert (Figma `7:2638`): its
  surface is drawn 40 dp high with `CoreSpacing.space3` at the sides, and its
  text is `CoreTypography.bodyMediumMedium`. Its text button and close x keep
  48 dp targets, so they stand 4 dp past the surface's top and bottom edges.
  An alert with a title keeps the Large alert text (Figma `7:2594`), with its
  icon, text button and close x on the first title line
- Close: a plain `CoreIcons.cross` in `iconDark`, 48 dp target. The padding at
  the end puts the glyph where Figma does, 4 dp in from the side padding.
  Pressed, the x turns `buttonPress`, as a pressed Text button label does.
  Focused, a 2 dp `outlineFocus` circle, 32 dp across, sits around the icon.
  The library draws no states for the x; these were chosen to match the Text
  button. No tint is drawn over the 48 dp target
- Border Radius: 8 pixels
- Shadow: `CoreShadows.medium`
- Icon Size: 24 pixels
- Text colour: the title and body of the four alerts use `textDark`, so they
  can be read in the sun. The icon keeps its kind colour. The receipt is not
  one of the four alerts. It uses `textLink`, as listed below
- Typography:
    - Title/Description: `CoreTypography.bodyLargeMedium`
    - Description (when title present): `CoreTypography.bodySmallRegular`
    - Alert text button: `CoreTypography.bodyMediumSemiBold` in `textLink`.
      It is the library Text button: pressed, the label turns `buttonPress`;
      focused (Tab), a 3 dp `outlineFocus` pill ring sits 12 dp outside the
      label at the sides and 5 dp above and below it. It has its own
      `Material`, so it works on any parent, and no tint covers its target
    - Receipt lead: `CoreTypography.bodyLargeSemiBold` in `textLink`
    - Receipt highlight: `CoreTypography.bodyLargeRegular` in `textLink`
    - Receipt secondary label: `CoreTypography.bodyLargeSemiBold` in `textLink` at 85 % opacity
- Receipt action: `CoreButton`, `primary`, `CoreButtonSize.large` (48 dp), not full width

## Showing an alert through CoreToast

`CoreToast.showError`, `showSuccess` and `showWarning` take the same optional
`actionLabel` with `onAction` as the alerts:

```dart
CoreToast.showError(
  context,
  'Upload failed',
  'Close',
  actionLabel: 'View',
  onAction: controller.openUploadDetails,
);
```

The helper passes its own `onClose`, so taking `View` fires `onAction` once and
removes the alert. The alert leaves after 3 s, except while a screen reader is
on: then an alert with `View` stays until the user closes it or takes `View`, as
the receipt does, so a screen-reader user can reach it. An alert with no `View`
still leaves after 3 s. An `actionLabel` without `onAction`, or
the other way round, fails an assert at the call, before the toast already on
screen is removed.

## Showing a receipt through CoreToast

`CoreToast.showReceipt` puts a receipt in the overlay and wires its dismissal:

```dart
CoreToast.showReceipt(
  context,
  'Saved to history',
  'Undo',
  controller.undoBanking,
  highlight: 'Calc 60ft²',
  secondaryLabel: 'View',
  onSecondary: controller.openHistory,
);
```

For a receipt the widget owns the timer, so `CoreToast` starts none of its own —
a second timer could only disagree with it. `showError`, `showSuccess` and
`showWarning` are unchanged: each still gets a 3 s timer from `CoreToast`.
`CoreToast.disableTimers()` still holds a receipt on screen, and `cleanup()` is
safe to call at any point: the entry is removed exactly once whichever path gets
there first.

A new toast of any kind replaces the one on screen — `CoreToast` holds a single
overlay entry — so a receipt can leave before its own window is up.

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `context` | `BuildContext` | Yes | Must be mounted and sit under an `Overlay`. Otherwise this throws a `FlutterError` before anything changes, so a toast already on screen is undisturbed |
| `message` | `String` | Yes | The lead — "Saved to history" |
| `actionLabel` | `String` | Yes | The action's label — "Undo" |
| `onAction` | `VoidCallback` | Yes | Fires at most once, before the toast is removed |
| `highlight` | `String?` | No | The tail after a middot — "Calc 60ft²" |
| `duration` | `Duration?` | No | 5 s by default, handed to the widget rather than the overlay. `null` leaves the receipt with no timer at all; so does an active screen reader, and so does `disableTimers()`. A receipt with no timer wraps its whole message; under `disableTimers()` a receipt asked for with a duration keeps its two lines, as it has in the app |

With no timer, three things remove a receipt: the user takes the action,
another toast replaces it, or `cleanup()` runs. The caller holds no handle of
its own.

## Showing an acknowledgement through CoreToast

```dart
CoreToast.showAcknowledgement(context, 'Added to Bedroom 2');
```

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `context` | `BuildContext` | Yes | Must sit under an `Overlay` |
| `message` | `String` | Yes | The whole message — "Added to Bedroom 2" |
| `duration` | `Duration` | No | 4 s by default, the "~4 s" the Figma component describes |

## Design source

The receipt variant follows the **Construculator Calculator UX Design Doc v1.0**,
§1.7 Toasts — with §1.18 and walkthrough 13.2 for the behaviour — not the CA-1042
ticket text, which describes a single link-styled action beside a close button.
The frames live in the Figma file `vugaGpii5HfgEQHPbrS3mU`
("Construculator Visual Design"), the same file the theme tokens are drawn from
(`lib/src/theme/spacing.dart`, `color_tokens.dart`, `shadows.dart`).
PNG extracts of those frames sit at the `ripplearc/` workspace root, deliberately
outside every git repo, so they are not a reference a reader of this repo can
follow and are not cited here.

### Open with design

Neither question blocks the component; both are the designer's call, and the code
holds its current answer until they make it.

- **Border colour.** The design draws `#9ADCF5`. No token is that colour.
  `lineHighlight` (`blue200`, `#6DE3FF`) is used here and is the only border token
  in the blue family, but `blue100` (`#B2EEFF`) is the nearer step — so this is the
  nearest *border token*, not the nearest colour. Choosing `blue100` would mean
  adding a border token for it.
- **Action height.** The frame draws the `Undo` pill at ~29 dp against the 48 dp
  built here. The frame needs updating either way.
- **`View`'s weight and opacity.** The prototype sets the second action at
  `font-weight: 600` and `opacity: .75`. The weight is honoured
  (`bodyLargeSemiBold`); the opacity is not. At 75 % the label composites to
  `#3C839D` on the receipt surface — 4.02:1, under the 4.5:1 WCAG AA floor for
  normal-size text, and the component's own contrast guideline fails on it. It
  renders at 85 % (`#257390`, 5.03:1) instead. Design owns whether to keep the
  muted look at a darker step or restyle the action.

### Narrow rows

A receipt with both actions cannot give all three of message, `View` and `Undo`
their natural width on a phone. The order it gives ground in:

1. `Undo` keeps its label — it is the action the toast exists for. Inside the
   cluster it takes twice the share `View` does, so a long translated
   `secondaryLabel` ellipsises itself rather than squeezing `Undo`. A
   primary label that is still too long wraps between words and the receipt
   grows taller, so keep it short. A single word wider than its room breaks
   inside: on a 320 dp screen at 300 % text that is `Undo` itself. Both
   actions flex: a non-flex `View` is handed unbounded width by the `Row` and
   takes whatever its label asks for, which left `Undo` 0 dp wide.
2. `View` keeps its 48 dp target; the cluster's cap reserves it, and its own
   share does not fall below it above roughly 260 dp of row.
3. The message keeps 40 % of the width it shares with the action, less that
   reserved target when there is a second action. A timed receipt ellipsises
   at two lines beyond that; a receipt that stays until it is answered keeps
   wrapping, with no line limit. Known limit: at 200 % text on a 360 dp
   screen the 91-character "Editing this group…" message takes 12 lines
   beside `Close`, and the receipt is 586 dp tall. Keep the message of such
   a receipt short.

An alert's `View` is capped at a fixed 120 dp, whatever the screen width or text
size. Known limit: on a 320 dp screen at 200 % text, a label as long as
"Details anzeigen" leaves the message 52 dp, so "Upload failed" breaks inside
its words. Nothing overflows and the x still works; moving the label under the
message at large text is a design call.

### Acknowledgement toast

The acknowledgement follows the Figma "Toast" component, node `65687:157849`
(used on the Estimate V2 canvas at `66337:158841`). It differs from the frame in
three places:

- **Dark theme.** Figma binds the frame to `Background/Dark Grey` and
  `Text/Inverse`. In the dark theme both resolve to gray900, which is also the
  dark page, so the toast and its text would vanish. The dark theme steps up to
  `backgroundGrayMid` (gray700) with `textHeadline` text instead.
- **Tick colour in the dark theme.** White on the dark theme's lighter success
  green is 2.3:1, under the 3:1 a graphic needs, so the tick uses `textInverse`,
  which is dark there. See Accessibility.
- **Spacing.** Figma draws 13/15 dp padding and an 11 dp gap. The nearest
  `CoreSpacing` steps (12/16 and 12) are used, and a 48 dp minimum height
  matches the library Toast (CA-1321).

The circle is `statusSuccess`, which is green500 (`#009E69`) like Figma's
`State Color/Success`.

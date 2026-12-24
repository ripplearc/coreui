# CoreInlineErrorRow Component

`CoreInlineErrorRow` is a one-line error that sits under a field, inside a sheet or in place of a list: a 16 dp error icon, the message in the error colour and, optionally, a link-style action such as "Try again". It knows nothing about what failed. The caller passes the localised message and decides what the action does.

## Usage

```dart
CoreInlineErrorRow(
  message: 'Could not load your rates',
  actionLabel: 'Try again',
  onAction: reload,
)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `message` | `String` | Yes | The error text, already localised. Wraps onto more lines when long. |
| `title` | `String?` | No | A bold first line above the message that names what failed, e.g. "Size not added" (`bodyMediumSemiBold`, `textError`). The icon is then centred on the title's first line. Null, empty or only whitespace shows the message alone. |
| `actionLabel` | `String?` | No | Link-style text after the message, e.g. "Try again". Given with `onAction` or not at all (asserted). Must not be empty or only whitespace. |
| `onAction` | `VoidCallback?` | No | Called when the action is tapped. |
| `actionKey` | `Key?` | No | Key of the action's tap zone, for tests. |
| `isActionDisabled` | `bool` | No | Default `false`. Gives the action its disabled look and ignores taps, for example while the retry it starts runs. Needs `actionLabel` (asserted). |

## Styling

| Part | Style | Colour |
|---|---|---|
| Icon | `CoreIcons.error`, `CoreIconSize.size16`, centred on the first line of the title, or of the message when there is no title, which follows the phone's text size | `iconRed` |
| Title | `bodyMediumSemiBold`, above the message, 8 dp (`space2`) after the icon | `textError` |
| Message | `bodySmallRegular`, 8 dp (`space2`) after the icon | `textError` |
| Action | a [`CoreTextLink`](../buttons/core_text_link.md): `bodyLargeSemiBold` (the storyboard draws 16 sp) | `textLink` |
| Action disabled | the label stays, with no spinner | `textDisable` |
| Action pressed | the label turns `buttonPress`, with no fill, as the library Text button does | `buttonPress` |
| Action focused | 3 dp ring with a 17 dp radius around the label, 12 dp wider at each side and 5 dp above and below | `outlineFocus` |

The action's tap zone is at least 48 dp square, as wide as the label, and 12 dp (`space3`) after the message, so a row with an action is 48 dp high and one without is one text line high (16 dp). The action is at most half the row wide and its label wraps beyond that, so at large text sizes the message keeps the rest of the row less the 12 dp gap. The label ends at the row's end edge, as the storyboard draws it. The focus ring is painted 12 dp wider than the label at each side, outside the zone, and never moves the layout. The row sets no padding; the caller places it, so leave 12 dp of room at the row's ends where a parent clips.

The row measures its width with a `LayoutBuilder`, so it cannot be placed inside an intrinsic-size parent such as `IntrinsicHeight` or `IntrinsicWidth`: it throws there.

The title and the message sit on the row's own transparent `Material`, and the action has its own, so with no `Material` above the row the text draws as it does on a `Scaffold`, not in Flutter's fallback style (a yellow double underline).

## Keyboard

Tab reaches the action; Enter or Space calls `onAction`. Focus draws a 3 dp `outlineFocus` ring around the label, 12 dp wider at each side, so nothing moves. A touch tap draws no ring. A disabled action is skipped by Tab and ignores Enter and Space.

## Accessibility

The icon, title and message are one live region, so a screen reader announces the title and the message when the row appears. The icon has no label, so it adds nothing to the announcement. The action is a separate button node outside the live region, so a retry does not re-announce the message. A disabled action is still a button node, marked disabled with no tap action, so a screen reader reads its label as disabled. The disabled label is not held to the 4.5:1 text contrast: Flutter's contrast guideline skips disabled nodes. `textDisable` measures 2.46:1 on the page background in light and 3.57:1 in dark. Both enabled text colours hold 4.5:1 on the page background in both themes.

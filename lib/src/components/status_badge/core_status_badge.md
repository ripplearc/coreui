# CoreStatusBadge

A small pill that tags a value with its status, such as the orange "Sample rate" tag on a looked-up rate, the grey "After first send" tag or the blue "Sent Apr 22" status. Replaces the one-off `Container` + `Text` badges each feature used to build for itself.

## Usage

```dart
CoreStatusBadge(
  label: context.l10n.sampleRate,
  showInfoIcon: true,
  onInfoTap: showSampleRateExplanation,
  infoSemanticLabel: context.l10n.aboutSampleRate,
)

CoreStatusBadge(
  label: context.l10n.sampleRate,
  size: CoreStatusBadgeSize.compact,
)

CoreStatusBadge(
  label: context.l10n.afterFirstSend,
  variant: CoreStatusBadgeVariant.neutral,
)

CoreStatusBadge(
  label: context.l10n.sentOn(date),
  variant: CoreStatusBadgeVariant.info,
)
```

## Properties

| Property | Type | Required | Default | Description |
|---|---|---:|---|---|
| `label` | `String` | Yes | — | The text shown in the badge. Localised by the app. |
| `variant` | `CoreStatusBadgeVariant` | No | `warning` | `warning` (orange), `neutral` (grey) or `info` (blue). |
| `size` | `CoreStatusBadgeSize` | No | `regular` | `regular` or `compact`. |
| `showInfoIcon` | `bool` | No | `false` | Adds a 14 dp info icon after the label. Regular warning badge only. |
| `onInfoTap` | `VoidCallback?` | No | `null` | Makes the icon a button. Needs `showInfoIcon` and `infoSemanticLabel`. |
| `infoSemanticLabel` | `String?` | No | `null` | What a screen reader announces for the icon button. Required with `onInfoTap`. |

## Looks

These are the only combinations the design has. Any other pairing fails an assert.

| Variant | Size | Min height | Radius | Side padding | Fill | Outline | Text | Icon |
|---|---|---:|---:|---:|---|---|---|---|
| `warning` | `regular` | 24 | 8 | 11 | `chipOrange` | 1 dp `lineOrange` | `textWarningStrong` | optional |
| `warning` | `compact` | 20 | 6 | 8 | `backgroundOrangeLight` | 1 dp `lineOrange` | `textWarningStrong` | no |
| `neutral` | `regular` | 22 | 6 | 11 | `backgroundGrayMid` | none | `textGrayMid` | no |
| `info` | `regular` | 22 | 6 | 11 | `chipBlue` | none | `textLink` | no |

On a warning badge, side padding is measured inside the 1 dp outline, so the outline and the padding make the 12 dp Figma draws from the outer edge to the text; the neutral and info badges have no outline and keep the same 11 dp. Each colour is a theme token, so the same token name gives the right colour in the light and the dark theme. Heights are minimums: a badge grows taller when the user sets a larger text size. The neutral badge's 22 dp is the height Figma draws for it; it is a size, not a gap, so the 4 px spacing grid does not move it. The info badge takes the neutral one's size and shape: 22 dp tall with a 6 dp radius. The storyboard draws the sent pill 26 dp tall with round ends. The badge keeps the neutral size, so a "Draft" pill that becomes "Sent" does not change its height.

The info badge's text is `textLink`. The design draws it in Icon Color/Blue (`textInfo`; #007BB4 in the light theme), which is 4.13:1 on `chipBlue` in the light theme, under the 4.5:1 every look meets. `textLink` is 6.65:1 in the light theme and 5.04:1 in the dark theme.

Sources: Figma Rate Status (component set `65685:147068`), the Text Field label row Badge and the Tag component, all in Estimate V2; the info fill is Chips Surface/Blue, as the storyboard's sent status draws it (CUJ 7, Sub-flow C). The label is the 12/16 semibold body-small style. The width follows the label.

## Behaviour

- A label wider than the space it is given is cut with an ellipsis on one line.
- The label draws as it does on a `Scaffold` page, also inside an app bar title or a list tile, which have their own letter spacing, and with no `Material` above the badge, where Flutter's fallback style is a yellow double underline.
- The badge announces `label` as one text node. Without `onInfoTap` the info icon is decorative and hidden from screen readers. With it, the icon is a button announced as `infoSemanticLabel`.
- The tap area is 29 × 22 dp: a 4 dp gap, the 14 dp icon and the 11 dp right padding, inside the 24 dp badge less its 1 dp outline on each side. A 24 dp badge cannot reach a 44 to 48 dp tap target, so place it where a missed tap is harmless.
- The asserts that refuse other pairings are skipped by a release build. The pairing then falls back to the regular look. An info icon is still drawn if you ask for it.
- Figma also draws "Estimated" and "Your rate", but no screen uses them. Do not add them until the product manager names a screen.

## Accessibility

Every look meets 4.5:1 text contrast in the light and dark themes, and the info icon meets 3:1. Tests cover this for each variant and size.

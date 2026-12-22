# CoreAlertNote Component

`CoreAlertNote` is a note that sits in the page: a rounded, tinted box with one message and no button or close control. Use it to tell the user something about the content near it:

- `warning`: the sample notice under FROM SAMPLE COST FILE in the material look-up (storyboard CUJ 4 "4 · Look up a rate": "Not your own rates. Anything you pick is tagged Sample rate until you save it as your default."). It has no icon.
- `info`: the note above Continue to send on the Quantities level of the Preview, in place of the Markup sheet (storyboard CUJ 7, Sub-flow E, screen 2: "Judy gets no prices or markup here. Your 15% markup is still saved."). It puts the info icon before the message.

Design: the library's Alert · Size=Note. The storyboard draws the warning note as `.cat-note` and the info note as `.alert-note` (frame `cuj8-f6b`).

## Usage

```dart
CoreAlertNote(message: l10n.materialLookupSampleNotice)

CoreAlertNote(
  message: l10n.previewQuantitiesNote,
  variant: CoreAlertNoteVariant.info,
)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `message` | `String` | Yes | The text, already localised. Wraps onto more lines when long. |
| `variant` | `CoreAlertNoteVariant` | No | The look: `warning` or `info`. Defaults to `warning`. |

`CoreAlertNote.boxKey` is the key of the tinted box, and `CoreAlertNote.iconKey` the key of the info icon, for widget tests.

## Styling

| Part | `warning` | `info` |
|---|---|---|
| Fill | `backgroundOrangeLight` | `backgroundBlueLight` (the storyboard's #EEFAFF in light) |
| Border | 1 dp `lineOrange` (the storyboard's `--boarder-color-warning`, #F7B999 in light) | None |
| Corners | `CoreRadius.radius12` | `CoreRadius.radius8` |
| Icon | None | `CoreIcons.info`, `CoreIconSize.size20`, `iconDark` (#015B7C in light), 12 dp before the message. It is centred on the message's first line, which follows the phone's text size; on a line shorter than the icon it sits at the line's top |
| Message | `bodySmallRegular` in `textDark` (the storyboard's `--text-color-dark`, #1D2939 in light) | `bodyMediumRegular` in `textDark` |
| Padding | 16 dp at the sides, 12 dp top and bottom: the storyboard's 15/11 dp plus its 1 dp border | 16 dp at the sides, 12 dp top and bottom |

The box fills the width its parent allows, even for a short message, and grows in height with the message. Its width must be bounded, so inside a `Row` wrap it in `Expanded`. It sets no margin; the caller places it. The storyboard puts the warning note 4 dp under its heading and 10 dp above the next line, and the info note 12 dp above Continue to send. A one-line info note is 44 dp high at text size 1.0, and a two-line one 64 dp.

The note has its own transparent `Material`, so its text keeps the theme's text style with no `Material` above it.

## Accessibility

The note is one text node read in order with the page; the info icon is not read. It is not a live region: it is part of the content, not a status change, so a screen reader does not announce it when it appears. The message colour holds 4.5:1 on the fill in both themes, and the info icon holds 3:1.

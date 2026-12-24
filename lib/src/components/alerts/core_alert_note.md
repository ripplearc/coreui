# CoreAlertNote Component

`CoreAlertNote` is a note that sits in the page under a heading: a rounded, tinted box with one message and no icon, button or close control. Use it to tell the user something about the content right below it, such as the sample notice under FROM SAMPLE COST FILE in the material look-up (storyboard CUJ 4 "4 · Look up a rate": "Not your own rates. Anything you pick is tagged Sample rate until you save it as your default.").

Design: the library's Alert · Size=Note. The storyboard draws it as `.cat-note`.

## Usage

```dart
CoreAlertNote(message: l10n.materialLookupSampleNotice)
```

## Properties

| Property | Type | Required | Description |
|---|---|---|---|
| `message` | `String` | Yes | The text, already localised. Wraps onto more lines when long. |
| `variant` | `CoreAlertNoteVariant` | No | The look. Defaults to `warning`, the only variant today. |

`CoreAlertNote.boxKey` is the key of the tinted box, for widget tests.

## Styling

| Part | `warning` |
|---|---|
| Fill | `backgroundOrangeLight` |
| Border | 1 dp `lineOrange` (the storyboard's `--boarder-color-warning`, #F7B999 in light) |
| Corners | `CoreRadius.radius12` |
| Message | `bodySmallRegular` in `textDark` (the storyboard's `--text-color-dark`, #1D2939 in light) |
| Padding | 16 dp at the sides, 12 dp top and bottom: the storyboard's 15/11 dp plus its 1 dp border |

The box fills the width its parent allows, even for a short message, and grows in height with the message. Its width must be bounded, so inside a `Row` wrap it in `Expanded`. It sets no margin; the caller places it (the storyboard puts it 4 dp under the heading and 10 dp above the next line).

## Accessibility

The note is one text node read in order with the page. It is not a live region: it is part of the content, not a status change, so a screen reader does not announce it when it appears. The message colour holds 4.5:1 on the fill in both themes.

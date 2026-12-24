# CoreSelectButton

A customizable tab selection component that displays multiple options in a horizontal layout with smooth animations. The
selected tab is highlighted with a distinct background color and shadow effect.

This is a **controlled** widget — the parent is responsible for tracking the selected index and passing it via
`selectedIndex`. When the user taps a tab, `onChanged` is called with the new index, and the parent should update
`selectedIndex` accordingly.

## Usage

```dart
int selectedIndex = 0;

CoreSelectButton(
  tabs: ['Tab 1', 'Tab 2', 'Tab 3'],
  selectedIndex: selectedIndex,
  onChanged: (index) {
    setState(() => selectedIndex = index);
  },
)
```

## Properties

| Property                        | Type                                        | Required | Description                                                                                                  |
|---------------------------------|---------------------------------------------|----------|--------------------------------------------------------------------------------------------------------------|
| `tabs`                          | `List<String>`                              | Yes      | List of tab labels to display                                                                                |
| `selectedIndex`                 | `int`                                       | Yes      | The index of the currently selected tab (0-based). Must be updated by the parent in response to `onChanged`. |
| `onChanged`                     | `ValueChanged<int>?`                        | No       | Callback function triggered when a tab is tapped                                                             |
| `fullWidth`                     | `bool`                                      | No       | Takes the width it is given, with equally wide tabs. Default `false`. See Full width.                        |
| `groupSemanticsLabel`           | `String?`                                   | No       | Name screen readers give the tabs as one radio group. Must not be blank. See Radio group.                    |
| `positionSemanticsLabelBuilder` | `String Function(int position, int count)?` | No       | Words for a tab's place in the radio group. Default "1 of 3". Needs `groupSemanticsLabel`.                   |
| `key`                           | `Key?`                                      | No       | Optional widget key for testing and identification                                                           |

## Features

### Tab Selection

- Displays multiple tabs in a horizontal scrollable layout
- Smooth animation when switching between tabs (200ms duration with easeOut curve)
- Visual feedback with highlight color and shadow on selected tab
- Automatic spacing between tabs

### Styling

The component follows the library Segmented button:

- **Track**: `pageBackground` with `CoreShadows.small`, fully rounded (`CoreSpacing.space12` radius), drawn 40px high
  inside the component's 48px height
- **Selected Tab**:
    - Background color: `AppColorsExtension.tabsHighlight`
    - Shadow: `CoreShadows.medium`
    - Text style: `CoreTypography.bodyMediumSemiBold` with headline color (`textInverse` in dark mode, for contrast on the
      bright highlight)
- **Unselected Tab**:
    - Transparent background
    - Text style: `CoreTypography.bodyMediumRegular` with body color
- **Padding**:
    - Track: 4px at the sides (`CoreSpacing.space1`)
    - Tab: 16px horizontal (8px with `fullWidth`), at least 32px high (`CoreSpacing.space8`) with the label centred, so the height does not
      follow the text style
    - Tab spacing: 4px between tabs

### States

- **Pressed**: an unselected tab fills `backgroundGrayMid`, the library Press state, while it is held
- **Focused** (Tab): a 2px `outlineFocus` border inside the tab, at least 3:1 on the track in both modes; the tab keeps its size
- Neither look is a tint over the touch area

### Tap target

Every tab is a tap target at least 48 x 48px, including the 4px above and below the track, in the scroll view too.
`CoreSelectButton.tapTargetKey(index)` finds a tab's target in tests.

### Scrolling

When there are many tabs that don't fit on the screen, the component automatically provides horizontal scrolling
capability through `SingleChildScrollView`.

### Full width

With `fullWidth: true` the control takes the width it is given and every tab is as wide as the others, as in the
storyboard CUJ 7 level switch. The label is centred in its tab, with 8px at the sides instead of 16px
(`CoreSpacing.space2`).

- When a label does not fit its share, for example at a large text size, every tab takes the width of the longest one
  and the row scrolls sideways, so no label is cut or wrapped.
- Where the width is unbounded (a `Row` without `Expanded`), every tab takes the width of the longest one.
- When the row scrolls, it shows the chosen tab as the control first appears, and again when the choice, the width, the text size, the tab labels or the text direction change.
- At very large text the pill and its track grow together.
- It measures the width with a `LayoutBuilder`, so it cannot be placed inside an intrinsic-size parent such as
  `IntrinsicHeight`, `AlertDialog`, `SimpleDialog` or a `SliverFillRemaining` whose `hasScrollBody` is false.

### Radio group (screen readers)

Pass `groupSemanticsLabel` when the tabs are a choice of one, such as a level switch or Overall / Per category. It does
not change the look.

```dart
CoreSelectButton(
  tabs: ['Detailed', 'Summary', 'Quantities'],
  selectedIndex: level,
  onChanged: (index) => setState(() => level = index),
  fullWidth: true,
  groupSemanticsLabel: 'How much detail to send',
)
```

Screen readers then get:

- a radio group with that name;
- each tab as a radio button in a mutually exclusive group, checked or not, read as its label and its place
  ("Summary, 2 of 3");
- on iOS and macOS, the selected flag on the checked tab and "Not selected" on the others, from
  `WidgetsLocalizations`, so it follows the app's language. On Android, TalkBack says "checked" or "not checked"
  itself.

The place is "1 of 3" in English. Pass `positionSemanticsLabelBuilder` to localise it.

Without `groupSemanticsLabel` each tab is a button that is selected or not.

## Examples

### Basic Usage

```dart
CoreSelectButton(
  tabs: ['All', 'Active', 'Archived'],
  selectedIndex: 0,
  onChanged: (index) {
    setState(() {
      selectedIndex = index;
    });
  },
)
```

### With Many Tabs

```dart
CoreSelectButton(
  tabs: [
    'Overview',
    'Details',
    'Settings',
    'History',
    'Analytics',
    'Reports',
  ],
  selectedIndex: 0,
  onChanged: (index) {
    // Handle tab change
  },
)
```

### Without Callback

```dart
CoreSelectButton(
  tabs: ['Option 1', 'Option 2'],
  selectedIndex: 1,
  // onChanged is optional
)
```

## Behavior

- **Selected State**: The tab at `selectedIndex` is displayed with highlight styling
- **Tab Tap**: When a tab is tapped, the `onChanged` callback is triggered with the tab's index
- **Animation**: Tab selection changes are animated smoothly over 200ms
- **Horizontal Scroll**: If tabs exceed the available width, the component scrolls horizontally
- **Null Safety**: The `onChanged` callback is optional and safely handled with null-coalescing operator

## Accessibility

The component provides:

- Proper touch targets for each tab
- Clear visual distinction between selected and unselected states
- Semantic structure with `Semantics` widget wrapping each tab
- Screen reader support: each tab is a button with its `selected` state, or, with `groupSemanticsLabel`, a radio button
  in a named radio group
- Text labels for each tab option

## Testing

The component includes comprehensive tests:

- Unit tests for rendering, selection, and callbacks
- Screen reader tests for the radio group, tap size and text contrast
- Golden tests for visual regression testing
- Tests for edge cases (single tab, many tabs, null callbacks)

Run tests with:

```bash
flutter test test/components/select_button/core_select_button_test.dart
flutter test test/components/select_button/core_select_button_a11y_test.dart
flutter test test/components/select_button/core_select_button_golden_test.dart
```


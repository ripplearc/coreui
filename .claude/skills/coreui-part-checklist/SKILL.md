---
name: coreui-part-checklist
description: |
  Check a coreui part before you open its PR: the pressed and focused looks,
  a coloured parent, large text, tap size, the end of each action, and one
  golden per state. These are the states a resting golden never shows, and
  where most review blockers on coreui came from.

  Trigger: "check this part", "coreui checklist", "before I open the PR",
  "does it pass the part checklist", any new or changed widget under
  lib/src/components/.
disable-model-invocation: false
---

# coreui part checklist

A golden shows a part at rest. It does not show the part pressed, focused,
in large text, or inside a coloured box. In the 24 October 2026 review of
#233 to #248, almost every blocker was in one of those states. The parts
matched the library at rest.

Run all 6 checks on every part the PR adds or changes, before you open the
PR. Each check has a test recipe in `references/test-recipes.md`. Add those
tests to the PR. They stay, so a later change cannot break the state without
a test failing.

Source: the reviewers' checklist,
https://ripplearc-design.pages.dev/shared/coreui-part-checklist-2026-10-24.html

## The 6 checks

### 1. Pressed and focused looks

Press the part, and move to it with Tab. The look must change, and it must
match the library's Pressed and Focused states.

- The tint stays inside the visible shape. It must not fill the whole 48 dp
  touch area around a 32 dp pill (#236, #237).
- An `InkWell` paints on the nearest `Material` *behind* its child. An
  opaque fill on the child (a filled text field, an `AnimatedContainer`
  colour) hides the ink completely (#242, #244). Put a transparent
  `Material` and the `InkWell` *inside* the fill, or draw the state look
  yourself.
- A `GestureDetector` has no focus and no press look. Use `InkWell`,
  `FocusableActionDetector` or a button.
- Two focus stops in one part look different. Tab, then Tab again: the
  screen must change, and the two focus goldens must not be the same file
  (#237: dates and x drew the same border; #262: the x looked like the chip).
- An `InkWell` shows its grey `focusColor` while a child `Focus` has focus,
  even with `canRequestFocus: false`. If you draw your own ring, set
  `focusColor` to transparent (#252).
- Read press and focus pixels on the real page colour, not a transparent
  box. Before 0.109.0 the light `backgroundGrayLight` and `pageBackground`
  were the same colour (gray50), so a Grey Light press was invisible on the
  page, and a test on a transparent background still passed (#252). Since
  CA-1373 the light page is white (gray25) and Grey Light is gray50, so check
  that a press still differs from the page by measuring it there.

### 2. A coloured parent

Put the part inside `Container(color: …)`, and inside a white `Container`.

- `Ink` does not paint itself. It paints on the nearest `Material` above it.
  Inside a coloured `Container` the fill disappears behind the colour; with
  no `Material` above it at all, the app throws "No Material widget found"
  (#236, #237).
- Fix: give the part its own `Material(type: MaterialType.transparency)`
  around the `Ink`.

### 3. Large text

Try text scale 1.5 and 2.0.

- A label must not slide under an icon (#233), and must not be cut.
- Heights are minimums (`BoxConstraints(minHeight: …)`), never fixed, so a
  part grows with its text. A fixed 32 dp pill cut the filter chip label at
  2.0 (#236).

### 4. Tap size

Every tap target is at least 48 × 48 dp, for **every value of the size enum**
(#262: the small chip's x was 42 dp; the test only built the default size).
Measure it in a test of your own:

- The shared tap-size guideline skips a node that touches the screen edge,
  so a part at (0, 0) passes when it is broken (#253). A target away from
  the edge is checked, also inside a scroll view. Pad the part, or read the
  node's rect.

- Keep the library look and add the touch area around it: a 32 dp segment
  inside a 48 dp hit box, `HitTestBehavior.opaque`.

### 5. The end of each action

Follow each callback to its end. Check what closes, where focus goes, and
that every flag resets.

- A toast's "View" opened a page, and the default close then popped that
  new page (#235). The default close must close only the toast.
- A "move focus after a clear" flag was never reset, so focus jumped again
  on a later clear from another control (#238).
- Test each callback **twice**. The second run catches a flag that never
  resets.
- A test whose name describes strange behaviour ("View fires once and the
  alert stays") is keeping a bug. Stop: fix the code, add an assert, or ask
  in the PR text (#254).
- Block a wrong use in code, not only in the docs: an assert, a behaviour
  that cannot go wrong, or a constructor that does not take the bad
  combination (#254, #252's `checkRow`-only `showDivider`).

### 6. A golden for each state

One golden per state the library draws: rest, pressed, focused, disabled,
in light and dark. Look at every golden you regenerate before you commit it.

## Run the probe first

`scripts/checklist_probe.dart.tmpl` measures checks 1 to 4 for a list of
parts in one run, in the light theme. It prints, per part: the tap target
sizes; how many pixels change when each tap target is pressed, and inside
which box; the same for each Tab stop (up to 6), and whether each stop
differs from the one before; whether a coloured parent changes the part; whether it
throws or draws text in the fallback style without a `Material`; and at 1.5
and 2.0 text whether a label is cut (in height or sideways) or overlaps an
icon. Press and focus are read on the page colour.

```sh
.claude/skills/coreui-part-checklist/scripts/run_probe.sh \
  "CoreFilterChip(label: 'Tags', onTap: () {})" \
  "CoreSwitch(value: true, onChanged: (_) {})"
```

If an expression does not compile, the probe measures nothing; it then
prints flutter test's errors and exits 1. If one part's test fails (a
looping animation makes `pumpAndSettle` time out), the other parts still
print, and the script names the failed part with its error and exits 1.
An error is printed at the end of the line of the step that raised it.

Read the output like this:

| Line | Pass | Fail |
|---|---|---|
| `tap targets` | every entry ≥ 48x48 | any side < 48, or `NONE FOUND` on a part you can tap: the probe sees only `InkWell`, `InkResponse` and `GestureDetector`, so measure it yourself |
| `PRESS n` | pixels change, box inside the visible shape | `NO CHANGE` (also when the press is the page colour), or a box larger than the visible shape |
| `TAB1` | pixels change, box inside the visible shape | `NO CHANGE` |
| `TAB2`, `TAB3` … `vs TAB n-1` | pixels change | `NO CHANGE`: two focus stops look the same |
| `focus stops` | the number of stops the part should have | fewer, or `NONE FOUND` on a part you can tap |
| `COLOURED PARENT` | `NO CHANGE` | any change: a fill vanished |
| `NO MATERIAL` | `ok` | an exception, or `fallback text style on:` (yellow double underline) |
| `TEXT x1.5` / `x2.0` | no overlaps, nothing cut | `overlaps` > 0, a `CUT` line, or a `CUT SIDEWAYS` line you did not mean (an ellipsis can be on purpose) |
| any line | no `EXCEPTION` | `EXCEPTION …`: read it, it belongs to that step |

The probe uses the test block font, so text is black boxes; sizes are still
right. It writes a picture of each run (`rest`, `pressed1` …, `tab1` …,
`coloured`, `nomaterial`, `text1.5`, `text2.0`) to `$PROBE_OUT`, or to a new
empty folder it prints at the end; look at them. The script deletes the
probe file afterwards, and refuses to run if `test/zz_checklist_probe_test.dart`
already exists. Never commit it.

The probe finds problems. It does not replace the tests: write the recipe
tests for each check and keep them in the PR.

## Prove each new test can fail

Put the old behaviour back for a moment (or break the fix) and run the
test. If it still passes, it does not test the fix. Then restore the code.

## Also check before the PR

These came up in the same review rounds:

- **Measure against the library node.** Read sizes and colours from the
  Figma library part (not a screen frame that uses it) and cite its node id
  in the doc comment or the component `.md`. File key:
  `vugaGpii5HfgEQHPbrS3mU`.
- **4 px grid.** Spacing uses `CoreSpacing` steps (multiples of 4). Icon and
  dot sizes use `CoreIconSize`. There are no off-grid px tokens.
- **Borders add height.** A 1 dp border adds 2 dp to a box. A 48 dp row with
  a bottom line inside it needs 12 / 11 padding, not 12 / 12.
- **Version.** Pick a `pubspec.yaml` version no other open PR uses:
  `gh pr list --state open` and read each branch's `pubspec.yaml`.
- **Lock file.** `flutter test` and `flutter analyze` rewrite
  `example/pubspec.lock`. Do not commit that change.
- **CHANGELOG and the component `.md`** describe every state you changed.
- **Known problems in a file you edit** are fixed in the PR, or have a
  ticket you filed, named in the PR text. Run the probe on the part even if
  your change is elsewhere in the file (#253 found a "No Material widget
  found" that main already had).
- **Every "later" item** has a ticket you filed yourself, named in the PR
  text.
- **Size line** in the PR text counts production lines: the insertions in
  `lib/**/*.dart` (not generated files, tests or docs) on the pushed branch,
  `git diff --numstat origin/main...HEAD -- 'lib/**/*.dart' 'lib/*.dart'`. Over 200 is
  too large for one PR. This is the team's Digestible PR rule
  (`construculator-app/.claude/rules/01-digestible-pr.md`).

## After each review round

- Reply on every thread with one line: "Fixed in <commit>." or "Not
  changed, because …". Use the SHA on the pushed branch, after any rebase.
- Read the PR text again and fix every number and claim that changed.

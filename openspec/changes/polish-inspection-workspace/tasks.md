# Implementation Tasks

**R9 of `restructure-inspection-workspace` (task 3.8) — the finishing pass, as one change in three
groups.** The polish is one product decision about one workspace; separate changes would let each half be
judged against a scope the other half defines.

**This turn implements Group 1 only.** Groups 2 and 3 are scoped here and left open, and no task outside
Group 1 may be marked before it is built.

Boundaries inherited and not spent: no semantic change of any kind — no formatter, outcome, difference,
absence, failure, drawing scale or axis; the export, `ReportExportToolbar` and `schemaVersion` 1 are
untouched; no second PCM read and no recomputation; R1's navigation lifetime is untouched; and no
archived change is edited.

## 0. Evidence inherited from R8

R8 archived with three visual validations open. **All three were observed during R9's preparation**, at
720 × 334, 1000 × 474 and 1440 × 754, hosting the real section views in a real window. **R8's archived
snapshot is not edited** — the observations happened after it was archived, and this repository has no
precedent for retro-editing an archived change. They are recorded here instead.

- [x] 0.1 **R8 10.2 — settled measurement comparison. Validated later, during R9 preparation.**
      Fixture: a pair carrying all four situations at once — comparable (*Peak sample*, *DC offset* →
      **Same**), differing (*RMS level*, *Clipped samples* → **Different**), not comparable by method
      (*True peak*, measured at oversampling 8 against 4), and absent on one side (*Programme bandwidth*,
      second file `nil`). **Observed:** the outcomes are the domain's; **+4.5 LU appears on the loudness
      row and on no other**; the absent side reads *No value* with its reason and never a zero; the long
      not-comparable reason is presented whole. **Four presentation defects found** — §1 below.
- [x] 0.2 **R8 10.4 — paired waveform. Validated later, during R9 preparation.**
      Fixture: a 214 s first file against a 96 s second, both 48 kHz, and the two reversed. **Observed:**
      one shared time axis; the shorter lane ends at ≈45 % of the width (96 ÷ 214 = 0.449); the remainder
      states *"This file carries no audio beyond here"* rather than being drawn as silence; *"Time axis: 0
      to 214 seconds, shared by both files"* appears once; both lanes on the same absolute amplitude
      scale, with equal visual weight. **Semantics correct; no defect found.**
- [x] 0.3 **R8 10.5 — paired spectrum. Validated later, during R9 preparation.**
      Fixture: 44.1 kHz against 96 kHz, and the two reversed. **Observed:** one shared frequency extent
      of 0–48 kHz; the first file's region above its own 22.05 kHz Nyquist rendered **achromatic** and
      unmistakable against the ramp's floor, with *"This file cannot represent this range"* beside it;
      each lane stating its own extent; **one shared legend**, −120…0 dBFS, no normalisation.
      **Semantics correct; no defect found.**
- [x] 0.4 **One harness finding, recorded so it is not repeated.** The first renders came out at the
      views' *intrinsic* height (1440 × 2033 for a 1440 × 754 window) and were **discarded**: a capture
      that is not the size of a window is not a picture of one. The hosting view is given an explicit
      frame now. Those discarded images are not evidence and are not cited.

## 1. Group 1 — presentation and responsive

The four defects 0.1 found, and the measure behind them.

- [x] 1.1 **The duplicate heading.** The comparison sub-section renders *"Measurements"* inside the
      Measurements section. Remove the heading; **keep the refusal sentence beneath it**, moved to where
      the section's framing belongs.
      Removed. The refusal sentence moved above the card, where a section's framing belongs.
- [x] 1.2 **The structural divergence.** The comparison renders a bare grid where every other section
      renders the shared card. Give it the same card — `ReportSection` gains a form without a heading,
      for content whose heading is already the section it is in — **without splitting the single grid**
      that keeps every measurement's columns aligned.
      `ReportSection` gained a form without a heading; the comparison sits in one of those. **One card, not one per group** — splitting it would have cost the column alignment the single grid exists for.
- [x] 1.3 **The reading measure.** `ReportMeasurementsView` caps at 640 pt in both modes. A comparison
      takes the window's width, as Details already does. **This is the root of the fourth defect** — the
      outcome column was not disconnected by its composition, it was squeezed by the cap.
      `maxWidth: isComparing ? .infinity : 640`, the same distinction Details already made. **A fifth defect fell out of it**: the difference column was empty on every row but loudness, so on a wide window the one difference the domain publishes landed hundreds of points from its values. The column is gone and the difference sits in the outcome's own cell.
- [x] 1.4 **The vertical rhythm.** Rows align on their first text baseline, so a per-channel breakdown
      lengthens a row without displacing the values beside it.
      `Grid(alignment: .leadingFirstTextBaseline)`. A per-channel breakdown now hangs beneath its row instead of pushing its neighbours' values off the line.
- [x] 1.5 **No breakpoint.** Record why: at 720 the table already fits; the section that was cramped was
      cramped at 1440. The distinction is content, not width.

      Recorded in `design.md` §1 and asserted: no `820`, no size class, no geometry breakpoint in any of the four files.
## 2. Group 1 — tests

- [x] 2.1 The section's name appears once; the sub-section renders no heading of its own.
      `theSubSectionHasNoHeadingOfItsOwn` — neither the sub-section nor its host renders the duplicate heading.
- [x] 2.2 The refusal sentence survives.
      `theRefusalSurvives` — the sentence is rendered, and it still refuses provenance and preference.
- [x] 2.3 Both modes use the same card container.
      `theComparisonUsesTheSharedCard` and `theCardHasAnUntitledForm` — one card, and the untitled form exists for exactly this.
- [x] 2.4 The reading measure applies to one file and not to two.
      `theMeasureDistinguishesTheModes` and `noBreakpointIsIntroduced`.
- [x] 2.5 No outcome is truncated: nothing on the compared surfaces limits a line count or truncates.
      `noOutcomeIsTruncated` — no `lineLimit` or `truncationMode` on any compared surface, and the outcome may wrap.
- [x] 2.6 First/Second preserved; the LU difference still on loudness alone; no true-peak delta;
      absence and failure unchanged.
      `noSemanticOwnerWasTouched` plus a **gap a negative control found**: nothing asserted the compared columns were *labelled*. `theComparedColumnsAreLabelled` closes it.
- [x] 2.7 Overview invariant, Waveform and Spectrum semantics untouched, export ownership unchanged,
      no new read or DSP.

      `theOtherSectionsAreUnchanged` — the Comparison Overview reads no outcome, the drawings gained no interaction or normalisation, and no section attaches a toolbar.
## 3. Group 1 — negative controls

- [x] 3.1 **A** the nested heading reintroduced · **B** a one-line truncation on the long reason ·
      **C** an absence replaced by zero · **D** a true-peak delta invented · **E** a *Files match* badge ·
      **F** First/Second hidden at narrow width · **G** the spectrogram normalised per lane ·
      **H** the waveform tail drawn as silence · **I** notes counted · **J** the export moved into a
      section. Each seen to fail, reverted, verified by checksum.

      **Ten controls, all caught, all reverted, checksums verified.** A nested heading (1) · a one-line truncation (1) · an absence replaced by zero (5) · a true-peak delta (20) · a *Files match* badge (2) · **F, First/Second blanked — not caught at first**, which is how the labelling gap was found; caught (2) once closed · a per-lane spectrogram range (262) · **H, the tail's sentence emptied — the first attempt found no anchor and mutated nothing**, so it was redone against `PairedVisualsCopy.outsideAudio` and caught (2) · notes counted (1) · the export moved into a section (4).
## 4. Group 1 — visual validation

- [x] 4.1 The real section views at 720, 1000 and 1440, in both modes, with fixtures covering same,
      different, not comparable, absence, failure, a long outcome and a per-channel breakdown.
      Rendered at 720 × 334, 1000 × 474 and 1440 × 754: comparison Measurements with all four situations at once, inspection Measurements, comparison Details and the Comparison Overview, plus the measurement comparison's waiting state. **All five defects confirmed fixed by eye**, and inspection mode confirmed unchanged — still the 640 measure, still the *Level* and *Frequency* cards.
- [x] 4.2 Record what was observed and what was not. **The whole-window state matrix is Group 3's** and
      is not claimed here.

      **Observed**: the four surfaces above, at three sizes. **Not observed, and not claimed**: the whole-window state matrix — idle, working, failed and the composed chrome — which needs the harness finding in §7.1 resolved. That is Group 3's.
## 5. Group 1 — gates

- [x] 5.1 Boundaries, a zero-warnings build, the full suite twice, the Xcode build, strict validation and
      `git diff --check`.

      Below.
## 6. Group 2 — macOS interaction and accessibility — NOT IMPLEMENTED HERE

- [x] 6.1 `Commands`, and the plumbing that lets them reach the flow without moving the lifecycle. **The
      application has none today** — verified.
      `WorkspaceCommands` in the composition root, applied by the `@main` shell. The seam is a **focused *scene* value** carrying four optional closures: the Scene never learns what an `ImportFlowModel` is, never holds one, and cannot outlive one, and a scene value is per-window by construction so a command can only reach the window the reader is looking at. Two of the three alternatives were refused by the compiler rather than by preference — see §3 below.
- [x] 6.2 ⌘O, ⇧⌘O and ⌘E, derived from macOS convention. **Close comparison must not take ⌘W.**
      ⌘O Choose · ⇧⌘O Compare — a second *open*, so the shifted form of the same key · ⌘E Export, in the group macOS reserves for it. **⌘W untouched, and Close comparison takes no shortcut at all**: closing a comparison is not closing a window, and none of the alternatives is conventional enough to be found. **Absence is the enablement rule** — a closure is `nil` exactly where the button would not be offered, so no command is enabled for something the window cannot do.
- [x] 6.3 The toolbar migration and the final placement of Choose, Compare and Close.
      **Option B of three, chosen on architecture.** Choose, Compare and Close are actions on the *window's* subject, not on the section a reader is in, so they moved to the toolbar and the bottom bar is gone. (A) keeping the bar left window lifecycle inside one section's content; (C) a hybrid would have split four actions of one kind across two places. Compare and Close are **conditional rather than permanently disabled**, on the same rule the menu reads. The export did not move.
- [x] 6.4 Section navigation under the keyboard.
      **Audited and deliberately unchanged.** The segmented `Picker` is already keyboard-operable and announces its own selection; no gap was found, so no shortcut matrix was invented and nothing is persisted. Asserted: still `.pickerStyle(.segmented)`, still one accessibility label, `navigation.section` still read in exactly two places, and no command touches the section.
- [x] 6.5 The accessibility audit over both modes, and focus behaviour across the lifecycle.

      **Audited across all ten surfaces by reading the modifiers, not by assuming.** Most were already right — one element per drawing carrying *"First file. …"*, per-row sentences in both compared tables, `.accessibilityHidden` on repeated column headings. **One real gap found and closed**: the Comparison Overview's identity rows did not say which file they belonged to, so a reader heard *"Name. clip.wav"* on a surface showing two files. **Focus was left alone** — no evidence of a problem was found, and aggressive auto-focus is the defect this phase exists to avoid.
### Group 2's own record

- [x] 6.6 **Twelve negative controls, and what caught each.** ⌘W taken by Close comparison (2 issues) ·
      the menu given lifecycle knowledge — **refused by the compiler**, `ImportFlowModel` is not in scope
      there; made buildable by adding the import, caught (1) · a global singleton bridge — **refused by
      the compiler**, Swift 6 strict concurrency will not allow nonisolated global mutable state, which
      is stronger than a test could be · a command enabled with no action (1) · *First* removed from a
      spoken identity row (1) · waveform buckets exposed (1) · spectrum bins exposed (1) · *Files match*
      announced (3) · a Notes count announced (1) · Compare offered twice (1) · a command reaching the
      section (1) · the export moved into a section (10). All reverted, checksums verified.
      **Two mutations were invalid before they were valid**, and are recorded as such rather than as
      passing controls: one anchored on text that did not exist, and one ran against a tree an earlier
      revert had failed to restore because the new files were still untracked. Both were redone on a
      committed tree with real anchors.
- [x] 6.7 **Manual interaction validation, and its exact limit.** The app builds, launches and quits
      cleanly with the commands wired in. **The live menu and the shortcuts were not observed**:
      `osascript` has no Accessibility permission on this machine and `screencapture` cannot create an
      image from the display, so neither the menu's contents nor a keypress could be exercised. That is
      a permission this session does not have and did not try to route around. **Nothing about the menu
      is claimed from observation** — everything asserted about it is asserted from the code.

## 7. Group 3 — whole-workspace validation and architectural closure

- [x] 7.1 The whole-window state matrix — idle, working, failed, report and every comparison state — at
      all three sizes. **A harness finding blocks it today**: `RootView.init` is `internal` and
      `AppContainer.makeRootView()` wires the real file panel, so the composed window cannot be hosted
      honestly. **Making that initialiser public for screenshots is refused**; Group 3 resolves it another
      way.
      **Resolved without touching production.** A *test* can construct `RootView` with `@testable import` — the repository’s own convention — and a test process **can** host it in a real `NSWindow` and capture it: 257 distinct colours on the first probe, not blank. R7’s finding was specific to `ImageRenderer`, not to test processes. Two harness corrections were needed and are recorded: the window must carry an `NSToolbar` for SwiftUI’s `.toolbar` items to have anywhere to go, and the capture must take the **frame** view rather than the content view, because the toolbar lives in the titlebar area. **`RootView.init` stays internal.**
- [x] 7.2 ADR-0026's promotion decision, from its eight literal conditions.
      **ADR-0026 promoted to `Accepted` (2026-08-30).** All eight of its literal conditions are satisfied by suites that fail when the property breaks — ownership (11 tests), the four lifetime rules and the absence of persistence (16), the Comparison Overview publishing no aggregate including the all-agree case (13), and the semantics below unchanged (0 files changed in the measurement comparison, the paired presentation and the export). **The seventh could not be evaluated until R8 built that surface**; it now can be, and it holds structurally rather than lexically. No manual condition was invented to delay it: the record names none, and says so deliberately.
- [x] 7.3 The `docs/vision.md` §7 divergence review.
      **Narrow correction to `docs/vision.md` §7.** It named `NavigationSplitView` first among the marks of a real macOS utility, and a maintainer reading it alone would reasonably conclude a sidebar was expected. That was tolerable while ADR-0026 was `Proposed` — a product record should not be rewritten to agree with a decision that might not survive review — and is not once it is `Accepted`, because two authoritative documents would disagree and the prescriptive-sounding one is the half found first. §7 now states the principle and points to ADR-0026 for which navigation a single-subject window calls for. **Nothing else in the vision changed**, and §12 of the ADR records why the edit waited.
- [ ] 7.4 The umbrella's §3.8 and the administrative close, post-merge.

      **Post-merge.** §3.8 of the umbrella closes on merge, not on implementation, so the umbrella stays at **18/29** and this task stays open.
- [ ] 7.5 **Human validation, and why it is not a gate.** Neither this change's spec delta nor ADR-0026
      names a manual condition — the record says *"Manual — none in this record, and that is a
      decision"* — so the observations below are **outstanding evidence rather than a PRE-MERGE
      requirement**, and R9's GO does not wait on them. They stay open because they did not happen, not
      because anything is blocked.
      **What this session could not do, and did not route around:** `osascript`/System Events has no
      Accessibility permission on this machine and `screencapture` cannot create an image from the
      display, so the live menu, the keystrokes and VoiceOver could not be exercised. Sixteen items are
      listed in the final report for a person to run in about five minutes: ⌘O, ⇧⌘O, ⌘E, that ⌘W still
      closes the window, that Close comparison has no accidental shortcut, menu enablement, the four
      toolbar actions and their conditionality, and five VoiceOver checks.

**No push, no PR, no merge, no archive.**

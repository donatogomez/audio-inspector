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

- [ ] 6.1 `Commands`, and the plumbing that lets them reach the flow without moving the lifecycle. **The
      application has none today** — verified.
- [ ] 6.2 ⌘O, ⇧⌘O and ⌘E, derived from macOS convention. **Close comparison must not take ⌘W.**
- [ ] 6.3 The toolbar migration and the final placement of Choose, Compare and Close.
- [ ] 6.4 Section navigation under the keyboard.
- [ ] 6.5 The full VoiceOver pass over both modes, and focus behaviour across the lifecycle.

## 7. Group 3 — whole-workspace validation and architectural closure — NOT IMPLEMENTED HERE

- [ ] 7.1 The whole-window state matrix — idle, working, failed, report and every comparison state — at
      all three sizes. **A harness finding blocks it today**: `RootView.init` is `internal` and
      `AppContainer.makeRootView()` wires the real file panel, so the composed window cannot be hosted
      honestly. **Making that initialiser public for screenshots is refused**; Group 3 resolves it another
      way.
- [ ] 7.2 ADR-0026's promotion decision, from its eight literal conditions.
- [ ] 7.3 The `docs/vision.md` §7 divergence review.
- [ ] 7.4 The umbrella's §3.8 and the administrative close, post-merge.

**No push, no PR, no merge, no archive. Groups 2 and 3 are not implemented here.**

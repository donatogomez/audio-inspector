## Why

**The redesign is structurally finished and visibly unfinished.** R1–R8 gave the workspace its five
sections and made a comparison a mode of them; what none of those slices owned was the finishing pass —
how the surfaces read at the window's minimum size, how the two modes relate visually, how the
application behaves under the keyboard and under VoiceOver.

This is R9 of `restructure-inspection-workspace` (task 3.8), and it is **one change executed in three
groups** rather than three changes: the polish is one product decision about one workspace, and splitting
it into separate OpenSpec changes would let each half be judged against a scope the other half defines.

**Group 1 — presentation and responsive — is what this turn implements.** Groups 2 and 3 are specified
here and left open.

## What Changes

**Group 1, from evidence rather than from a brief.** Rendering the surfaces at 720, 1000 and 1440 during
R9's preparation found four presentation defects, all of them in the Measurements section in comparison
mode:

- the comparison sub-section renders **its own "Measurements" heading inside the Measurements section**;
- it renders a bare grid where every other section renders the shared card, so the two modes look
  structurally different;
- rows with a per-channel breakdown sit unevenly beside rows without one;
- the outcome column is pushed far from the values it belongs to.

The fourth is not a composition problem: it is the **reading measure**. `ReportMeasurementsView` caps its
content at 640 pt in *both* modes, so a four-column comparison plus a difference column is squeezed into
the width a column of short values wants. R8 already made that distinction in Details and did not carry
it here.

- Measurements in comparison mode takes the window's width, as Details does.
- The duplicate heading goes; the framing sentence that explains what the comparison is *not* stays.
- The comparison table gets the same card the rest of the workspace uses, without breaking the single
  grid that keeps every measurement's columns aligned.
- Rows align on their first baseline, so a per-channel breakdown lengthens a row without displacing the
  values beside it.

**Groups 2 and 3 are not implemented here** — see the task list.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `audio-file-inspection`: presentation requirements only — that a comparison is presented with the same
  structure as the inspection it sits beside, and that an outcome's reason is presented whole.

No semantic capability is touched. `audio-two-file-comparison` keeps every rule about what may be
compared and what may be published; `audio-two-file-visual-presentation` and `waveform-visualization` are
not modified at all.

## Impact

**Production (Group 1)**

- `Sources/FeatureAnalysis/ReportMeasurementsView.swift` — the measure, the framing and the card.
- `Sources/FeatureAnalysis/MeasurementComparisonView.swift` — the duplicate heading and row alignment.
- `Sources/FeatureAnalysis/ReportSection.swift` — a card without a heading, for content that is already
  under one.

**Untouched, and asserted rather than intended**

Every formatter and copy owner; every outcome, difference, absence and failure; the paired drawings,
their scales and their axes; the export, `ReportExportToolbar` and `schemaVersion` 1; the one PCM read;
R1's navigation lifetime; and the bottom controls, which Group 2 owns.

## Evidence inherited from R8

R8 archived with three visual validations open — the settled measurement comparison, the paired waveform
and the paired spectrum. **All three were observed during R9's preparation**, and what they found is
recorded in this change's task list. R8's archived snapshot is **not edited**: the observations happened
after it was archived, and this repository has no precedent for retro-editing an archived change.

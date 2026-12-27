# Design — the finishing pass, and the breakpoint that is not needed

## Context

R9 of `restructure-inspection-workspace` (task 3.8), executed in three groups as one change. This
document covers **Group 1**; Groups 2 and 3 are scoped in the task list and designed when they are built.

**The defects are observed, not assumed.** R9's preparation rendered the real section views in a real
window at 720 × 334, 1000 × 474 and 1440 × 754 — the content heights the three window sizes leave — and
looked at them. Everything below follows from what those renders showed.

## Goals / Non-Goals

**Goals (Group 1)**

- The Measurements section reads the same way in both modes, and its comparison is legible at the
  window's minimum size and at its largest.
- An outcome's reason — *"Not comparable — the two were measured by different methods, so the numbers are
  not on the same scale"* — is readable in full, wherever it appears.
- No semantic change of any kind.

**Non-Goals**

- **Group 2** — `Commands`, keyboard shortcuts, `FocusedValue`, focus architecture, the toolbar
  migration and the full VoiceOver pass.
- **Group 3** — the whole-window state matrix, ADR-0026's promotion decision, and the `docs/vision.md`
  divergence review.
- Any change to a formatter, an outcome, a difference, an absence, a failure or a drawing's scale.

## Decisions

### 1. No breakpoint, because nothing needs one

The brief proposed one at about 820 pt. **The renders refused it.**

At 720 the comparison table already fits: four columns of short values with the outcome wrapping beneath
its own row, no clipping and no truncation. The section that *was* cramped was cramped at **1440**, not at
720 — because a 640 pt reading measure was capping a table on a 1440 pt window.

So the responsive answer is not a breakpoint but a distinction the codebase already makes:

| content | measure | why |
| --- | --- | --- |
| prose and one column of values | **640 pt** | a wider window should give a reading column more space around it, not longer lines |
| a table of two files' values | **the window** | its width is set by how much it has to say, and capping it clips the saying |

R8 drew that line in Details and did not carry it to Measurements. Group 1 carries it. **A breakpoint
would have been a magic number standing in for a distinction that is really about content**, and it would
have had to be re-tuned every time a reason got longer.

*Alternatives considered.* **(B) paired stacked rows** — measurement, then First and Second beneath each
other, then the outcome. It solves a 720 problem that the renders show does not exist, roughly doubles the
section's height, and loses the column alignment that lets a reader compare two measurements' outcomes by
running down one column. **(C) adaptive** — columns wide, stacked narrow. Same objection plus a
breakpoint, and two layouts to keep honest instead of one. Both were rejected on the evidence.

### 2. The comparison keeps one grid, and gains the card

`MeasurementComparisonSection` renders **one** grid for all four measurements on purpose — that is what
makes every metric's columns line up, and two suites already hold it to properties worth keeping. Group 1
does not split it.

What it lacked was the card every other section's content sits in, which is why the two modes looked
structurally different. So `ReportSection` gains a form **without a heading**: the same card, for content
whose heading is already the section it is in. The comparison table sits in one of those.

*Alternative considered:* one card per measurement group, matching inspection mode's *Level* and
*Frequency*. Declined — it would split the grid, and the alignment it would cost is the property the
grid exists for.

### 3. The duplicate heading goes; the refusal it sat under stays

The sub-section rendered `MeasurementComparisonCopy.title` — *"Measurements"* — inside the Measurements
section. The heading goes.

**Its subtitle does not.** *"These are measurements of the samples; they do not establish where either
file came from, how it was produced, or which one to keep."* is a refusal, not decoration, and it is the
sentence that stops a table of outcomes reading as a verdict. It moves to where the section's framing
belongs: above the card, as prose, exactly as the Comparison Overview frames itself.

### 4. Rows align on their first baseline

A row with a per-channel breakdown is three lines tall; one without is one. In a grid aligned to
`.leading`, the taller row's neighbours float to its top and the values stop forming a line the eye can
run down. Aligning each row on its **first text baseline** puts every value on one line regardless of what
hangs beneath it. Nothing about the content changes.

## Risks / Trade-offs

- **A wider table invites a fifth thing to put in it** → nothing is added; the columns are the four the
  formatter produces plus the one difference the domain publishes, asserted unchanged.
- **Losing the framing sentence while removing the heading** → the sentence is moved deliberately and
  asserted present, with a negative control for its removal.
- **The card reads as a second container** → it is the same `ReportSection` card, at the same corner
  radius and padding, which is what makes the two modes look alike rather than different.

## Open Questions

Two, both belonging to later groups and both recorded rather than guessed:

- **Lane frequency marks on the paired spectrum.** R9's preparation noticed the paired lanes carry no
  frequency ticks of their own, only the shared axis sentence and the shared legend. Whether that is a
  defect is not established: the axis is already stated in words and shared by both lanes, and per-lane
  ticks would duplicate it and cost width at 720. **Not implemented**, pending a demonstration that it
  adds information a reader cannot already get.
- **Whether Details' horizontal scroll at 720 is the right final answer.** Permitted is not preferred.
  Group 1 leaves it as R8 left it and does not re-decide it on a section it is not otherwise touching.

import AudioInspectorDomain
import SwiftUI

/// The measurements of both files, side by side, **beneath** the technical rows.
///
/// It is a sub-section of the comparison rather than a section of its own: the reader is looking at one
/// pair of files, and splitting the answer into two top-level headings would suggest two comparisons.
/// It is also deliberately not folded *into* the technical table — those eight rows describe what the
/// two headers declare, these four describe what the samples measure, they arrive later, and exactly
/// one of them carries a difference (task 6.1, ADR-0024 §6).
///
/// **Nothing here decides anything.** Every outcome is a case the domain already chose, translated into
/// words by `MeasurementComparisonFormatter`. No threshold, no tolerance, no re-reading of a method.
struct MeasurementComparisonSection: View {
    /// `nil` until **both** files have settled their measurements. The technical rows above are already
    /// complete, so this says what is still happening rather than rendering an empty table.
    let comparison: MeasurementComparison?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // **No heading of its own.** It renders inside the Measurements section, and a section that
            // repeats its own name inside itself reads as two surfaces rather than one. The sentence
            // that used to sit under that heading is not lost — it frames the section from above, where
            // a section's framing belongs, because it is a refusal rather than decoration.
            if let comparison {
                table(comparison)
            } else {
                Text(MeasurementComparisonCopy.waiting).font(.callout).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// **One grid, so every metric's columns line up**, with the metric titles and the channel notes
    /// spanning it rather than sitting in a column of their own.
    ///
    /// The fifth column exists for the loudness row alone and is empty on every other. That is why this
    /// is not the technical table: giving those eight rows a column they can never use would invite
    /// someone to fill it, which is exactly what task 6.3 forbids.
    private func table(_ comparison: MeasurementComparison) -> some View {
        // **Rows align on their first baseline.** A measurement with a per-channel breakdown is three
        // lines tall and one without is one; aligned to the leading edge, the shorter row's cells floated
        // to the taller one's top and the values stopped forming a line the eye could run down.
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 16, verticalSpacing: 8) {
            GridRow {
                Text(MeasurementComparisonCopy.measurementColumn).gridColumnAlignment(.leading)
                Text(MeasurementComparisonCopy.firstFile)
                Text(MeasurementComparisonCopy.secondFile)
                Text(MeasurementComparisonCopy.outcomeColumn)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            .accessibilityHidden(true) // repeated inside each row's own sentence

            ForEach(MeasurementComparisonFormatter.blocks(for: comparison)) { block in
                GridRow {
                    Text(block.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .gridCellColumns(4)
                }
                .accessibilityHidden(true) // each row below names its own measurement

                ForEach(block.rows) { row in
                    GridRow {
                        Text(row.name).font(.callout)
                        side(row.first)
                        side(row.second)
                        // **The outcome and the difference are one cell**, because they are one
                        // statement about one row. They used to be two columns, and the fifth stayed
                        // empty on every row but loudness — so on a wide window the one difference the
                        // domain publishes landed hundreds of points from the values it belongs to. The
                        // column is gone rather than padded.
                        VStack(alignment: .leading, spacing: 2) {
                            Text(row.outcome.text)
                                .font(.callout)
                                .foregroundStyle(row.outcome.isSecondary ? .secondary : .primary)
                                .fixedSize(horizontal: false, vertical: true)
                            // **The sign changes nothing but the character.** No colour, no badge, no
                            // icon, no weight — a difference of +3.4 LU and one of −3.4 LU are rendered
                            // by the same expression in the same style (task 6.6).
                            if let difference = row.difference {
                                Text(difference).font(.callout)
                            }
                        }
                    }
                    // One element per row, so a reader hears a coherent sentence rather than five
                    // fragments and never has to correlate columns by position.
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(row.accessibilityLabel)

                    // Why two identical-looking columns can carry an outcome that says otherwise. It
                    // belongs to the row above and is announced with it, so it gets no element of its
                    // own.
                    if let note = row.precisionNote {
                        GridRow {
                            Text(note)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .gridCellColumns(4)
                        }
                        .accessibilityHidden(true)
                    }
                }

                if let note = block.channelNote {
                    GridRow {
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .gridCellColumns(4)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(block.title). \(note)")
                }
            }
        }
    }

    /// One file's value, with its per-channel or per-grid detail beneath it.
    ///
    /// **A side with no value shows the words for it**, never a zero and never a bare dash: absence and
    /// a measured zero are different answers, and digital silence genuinely measures 0.0 dBTP.
    private func side(_ display: MeasurementSideDisplay) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(display.value ?? MeasurementComparisonCopy.noValue)
                .font(.callout)
                .foregroundStyle(display.value == nil ? .secondary : .primary)
            if let detail = display.detail {
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

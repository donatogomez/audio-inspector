import Foundation
import Testing

import AudioInspectorDomain
@testable import FeatureAnalysis

// R9 Group 1's subject: **how the workspace reads, and nothing about what it says.**
//
// Every defect these tests pin was found by rendering the real section views at 720, 1000 and 1440 and
// looking at them. None of them changes a formatter, an outcome, a difference, an absence or a failure —
// the suites that own those run unchanged, and this one asserts that they still do.

@Suite("Feature — the workspace's presentation polish")
struct WorkspacePresentationPolishTests {

    private func code(of file: String) throws -> [String] {
        try String(
            contentsOf: URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("Sources/FeatureAnalysis/\(file)"),
            encoding: .utf8
        )
        .components(separatedBy: .newlines)
        .filter { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            return !(trimmed.hasPrefix("//") || trimmed.hasPrefix("*") || trimmed.hasPrefix("/*"))
        }
    }

    private func measurements() throws -> [String] { try code(of: "ReportMeasurementsView.swift") }
    private func subSection() throws -> [String] { try code(of: "MeasurementComparisonView.swift") }

    // MARK: - 1.1 — the section does not repeat its own name

    /// The comparison used to render its own *"Measurements"* heading inside the Measurements section,
    /// which read as two surfaces rather than one.
    @Test("the comparison renders no heading of its own")
    func theSubSectionHasNoHeadingOfItsOwn() throws {
        let source = try subSection()
        #expect(!source.contains { $0.contains("Text(MeasurementComparisonCopy.title)") },
                "the comparison still renders its own heading")
        // The section it lives in names itself once, through the group headings the report owns.
        let host = try measurements()
        #expect(!host.contains { $0.contains("Text(MeasurementComparisonCopy.title)") })
    }

    /// **The refusal is not decoration.** It is the sentence that stops a table of outcomes reading as a
    /// verdict about the two files, so removing the heading above it may not remove it.
    @Test("the refusal survives the heading it sat under")
    func theRefusalSurvives() throws {
        #expect(try measurements().contains { $0.contains("Text(MeasurementComparisonCopy.subtitle)") },
                "the sentence saying what the comparison does not establish is gone")
        for refused in ["where either file came from", "which one to keep"] {
            #expect(MeasurementComparisonCopy.subtitle.contains(refused))
        }
    }

    // MARK: - 1.2 — both modes use the same container

    /// The comparison rendered a bare grid where every other section renders the shared card. It gets
    /// the same card — and **one**, not one per group, because the single grid is what keeps every
    /// measurement's columns aligned.
    @Test("the comparison sits in the workspace's own card")
    func theComparisonUsesTheSharedCard() throws {
        let source = try measurements()
        let start = try #require(source.firstIndex { $0.contains("func comparedMeasurements") })
        let end = source[start...].firstIndex { $0.contains("private var secondFileState") } ?? source.endIndex
        let block = Array(source[start ..< end])
        #expect(block.contains { $0.contains("ReportSection {") }, "the comparison has no card")
        #expect(block.filter { $0.contains("ReportSection") }.count == 1, "the grid was split across cards")
        #expect(block.contains { $0.contains("MeasurementComparisonSection(comparison: measurements)") })
    }

    /// The card without a heading exists for exactly this: content whose heading is already the section
    /// it sits in.
    @Test("the shared card has a form without a heading")
    func theCardHasAnUntitledForm() throws {
        let section = try code(of: "ReportSection.swift")
        #expect(section.contains { $0.contains("private let title: String?") })
        #expect(section.contains { $0.contains("init(@ViewBuilder content: () -> Content)") })
        #expect(section.contains { $0.contains("if let title {") })
    }

    // MARK: - 1.3 — a reading measure for one file, the window for two

    /// **The root of the fourth defect.** The section capped its content at a reading measure in *both*
    /// modes, so a four-column comparison was squeezed into the width a single column of values wants.
    @Test("the reading measure applies to one file and not to two")
    func theMeasureDistinguishesTheModes() throws {
        let source = try measurements()
        #expect(source.contains { $0.contains(".frame(maxWidth: isComparing ? .infinity : 640, alignment: .leading)") },
                "the measure does not distinguish the two modes")
        #expect(source.contains { $0.contains("private var isComparing: Bool") })
        // It is the same distinction Details already makes, so the two sections agree.
        #expect(try code(of: "ReportDetailsView.swift")
            .contains { $0.contains(".frame(maxWidth: isComparing ? .infinity : 640, alignment: .leading)") })
    }

    /// **No breakpoint.** The renders showed the table fits at 720 and was cramped at 1440, so the
    /// answer is a distinction about content rather than a width. A magic number here would have to be
    /// re-tuned every time a reason got longer.
    @Test("no width breakpoint is introduced")
    func noBreakpointIsIntroduced() throws {
        for file in ["ReportMeasurementsView.swift", "MeasurementComparisonView.swift",
                     "ReportDetailsView.swift", "ReportSection.swift"] {
            let source = try code(of: file)
            // `compactMap` is not a size class, so the sweep names the real things rather than a
            // substring that catches a standard-library call.
            for breakpoint in ["820", "horizontalSizeClass", "sizeClass", "@Environment(\\.horizontal",
                               "GeometryReader { proxy in\n            if proxy.size.width"] {
                #expect(!source.contains { $0.contains(breakpoint) },
                        "\(file) introduces a breakpoint: \(breakpoint)")
            }
        }
    }

    // MARK: - 1.4 — rows align, and outcomes stay attached

    @Test("rows align on their first baseline")
    func rowsAlignOnTheirFirstBaseline() throws {
        #expect(try subSection().contains { $0.contains("Grid(alignment: .leadingFirstTextBaseline") },
                "a row with a per-channel breakdown still displaces its neighbours")
    }

    /// The difference used to have a column of its own, empty on every row but loudness — so on a wide
    /// window the one difference the domain publishes landed far from the values it belongs to. It is in
    /// the outcome's cell now, and the empty column is gone rather than padded.
    @Test("the difference sits with the outcome it belongs to")
    func theDifferenceIsAttachedToItsOutcome() throws {
        let source = try subSection()
        #expect(!source.contains { $0.contains("Color.clear.frame(width: 0, height: 0)") },
                "the empty difference column is back")
        #expect(!source.contains { $0.contains(".gridCellColumns(5)") })
        #expect(source.contains { $0.contains(".gridCellColumns(4)") })
        #expect(source.contains { $0.contains("if let difference = row.difference {") })
    }

    /// **A gap a negative control found.** Blanking the grid's `First file` / `Second file` headings
    /// passed every suite: the vocabulary sweeps refuse a *hierarchy* — original, master, source — and
    /// nothing asserted the positional labels were *present*. A layout change could have dropped them
    /// silently, leaving two unlabelled columns of numbers a reader has to guess at.
    @Test("the compared columns are labelled by position")
    func theComparedColumnsAreLabelled() throws {
        let source = try subSection()
        #expect(source.contains { $0.contains("Text(MeasurementComparisonCopy.firstFile)") },
                "the first file's column has no heading")
        #expect(source.contains { $0.contains("Text(MeasurementComparisonCopy.secondFile)") },
                "the second file's column has no heading")
        #expect(source.contains { $0.contains("Text(MeasurementComparisonCopy.measurementColumn)") })
        #expect(source.contains { $0.contains("Text(MeasurementComparisonCopy.outcomeColumn)") })
        // Details labels its compared columns the same way, and by the same constants.
        let details = try code(of: "ReportDetailsView.swift")
        #expect(details.contains { $0.contains("ComparisonCopy.firstFile") })
        #expect(details.contains { $0.contains("ComparisonCopy.secondFile") })
        // And every one of them is a position rather than a role.
        for label in [MeasurementComparisonCopy.firstFile, MeasurementComparisonCopy.secondFile,
                      ComparisonCopy.firstFile, ComparisonCopy.secondFile] {
            #expect(!label.isEmpty, "a positional label is empty")
            #expect(label.contains("First") || label.contains("Second"))
        }
    }

    // MARK: - 2.5 — nothing truncates a reason

    /// A reason a reader cannot finish is not a stated reason, and stating it is the whole of what the
    /// outcome column is for.
    @Test("no compared surface truncates an outcome")
    func noOutcomeIsTruncated() throws {
        for file in ["MeasurementComparisonView.swift", "ReportDetailsView.swift",
                     "ReportMeasurementsView.swift"] {
            let source = try code(of: file)
            for truncating in ["lineLimit(1)", "lineLimit(2)", ".truncationMode", "truncationMode(.tail)"] {
                #expect(!source.contains { $0.contains(truncating) }, "\(file) truncates with \(truncating)")
            }
        }
        // And the outcome is allowed to wrap rather than being held to one line.
        #expect(try subSection().contains { $0.contains(".fixedSize(horizontal: false, vertical: true)") })
    }

    // MARK: - 2.6 / 2.7 — nothing about what the surfaces say has changed

    @Test("no semantic owner was touched by the polish")
    func noSemanticOwnerWasTouched() throws {
        // The formatter that decides every outcome, difference, absence and failure.
        let formatter = try code(of: "MeasurementComparisonPresentation.swift")
        #expect(formatter.contains { $0.contains("enum MeasurementComparisonFormatter") })
        // Still exactly one row publishes a difference, and it is the loudness one.
        let first = ReportMeasurements(
            signalLevelMetrics: nil, truePeak: nil,
            loudness: try #require(LoudnessMeasurement(integratedLoudness: -14.0,
                method: LoudnessMethod(algorithm: .integratedBS1770v1, weighting: .publishedAt48kHz))),
            programmeBandwidth: nil)
        let second = ReportMeasurements(
            signalLevelMetrics: nil, truePeak: nil,
            loudness: try #require(LoudnessMeasurement(integratedLoudness: -9.5,
                method: LoudnessMethod(algorithm: .integratedBS1770v1, weighting: .publishedAt48kHz))),
            programmeBandwidth: nil)
        let rows = MeasurementComparisonFormatter
            .blocks(for: MeasurementComparison(first: first, second: second)).flatMap(\.rows)
        let withDifference = rows.filter { $0.difference != nil }
        #expect(withDifference.count == 1)
        #expect(withDifference.first?.name == LoudnessCopy.title)
        // First/Second stay positional.
        #expect(MeasurementComparisonCopy.firstFile == "First file")
        #expect(MeasurementComparisonCopy.secondFile == "Second file")
        // An absence is words, never a substituted number.
        #expect(MeasurementComparisonCopy.noValue == "No value")
    }

    /// The sections this group did not touch, asserted untouched rather than assumed.
    @Test("the sections outside this group's scope are unchanged")
    func theOtherSectionsAreUnchanged() throws {
        // The Comparison Overview still reads no outcome of any kind.
        let overview = try code(of: "ComparisonOverviewView.swift")
        for outcomeBearing in ["ComparisonFormatter", "MeasurementComparison", "outcome",
                               ".warnings", ".status", ".properties"] {
            #expect(!overview.contains { $0.contains(outcomeBearing) },
                    "the comparison overview now reads \(outcomeBearing)")
        }
        // The drawings gained no interaction and no scale of their own.
        for file in ["ReportWaveformView.swift", "ReportSpectrumView.swift", "PairedVisualsView.swift"] {
            let source = try code(of: file)
            for power in ["onTapGesture", "gesture(", "MagnificationGesture", "normalis", "normaliz"] {
                #expect(!source.contains { $0.contains(power) }, "\(file) gained \(power)")
            }
        }
        // The export is still nobody's section business.
        for file in ["ReportMeasurementsView.swift", "ReportDetailsView.swift",
                     "ComparisonOverviewView.swift", "InspectionOverviewView.swift"] {
            #expect(!(try code(of: file)).contains { $0.contains(".toolbar") }, "\(file) attaches a toolbar")
        }
    }
}

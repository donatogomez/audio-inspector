import AudioInspectorDomain
import SwiftUI

/// **The export action, attached to the window rather than to one surface.**
///
/// The export used to live inside `ReportView`, which was correct while `ReportView` *was* the report:
/// one page, always on screen whenever there was something to export. The workspace redesign made that
/// false a section at a time, and R7 made it visible — with every section carrying its own content,
/// `ReportView` renders only while a comparison is on screen, so a reader inspecting a single file had
/// no way to export it at all.
///
/// The fix is not to give a section the export back. It is to attach it where the thing being exported
/// actually lives: **a window has one report, and that report can be exported from wherever the reader
/// happens to be standing.** So this is a modifier the composition root applies once, to the surface
/// that exists exactly when a report does.
///
/// ## What it does not move
///
/// `ReportExportModel` still owns the transient phase and still sequences one injected
/// `ReportExportAction`; `ExportableMeasurements` still turns four presentation states into the four
/// optionals the domain's `ReportMeasurements` carries. **The payload is untouched** — same rule, same
/// values, same `schemaVersion` 1. Only the placement of the control changed, which is the whole point:
/// R0 extracted that rule out of the view precisely so the view could be taken apart without the export
/// following it.
public struct ReportExportToolbar: ViewModifier {
    private let report: InspectionReport
    private let signalLevelMetrics: SignalLevelMetricsPresentation
    private let truePeak: TruePeakPresentation
    private let loudness: LoudnessPresentation
    private let programmeBandwidth: SignificantBandwidthPresentation
    @State private var model: ReportExportModel

    public init(
        report: InspectionReport,
        signalLevelMetrics: SignalLevelMetricsPresentation,
        truePeak: TruePeakPresentation,
        loudness: LoudnessPresentation,
        programmeBandwidth: SignificantBandwidthPresentation,
        export: @escaping ReportExportAction
    ) {
        self.report = report
        self.signalLevelMetrics = signalLevelMetrics
        self.truePeak = truePeak
        self.loudness = loudness
        self.programmeBandwidth = programmeBandwidth
        _model = State(initialValue: ReportExportModel(action: export))
    }

    public func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .primaryAction) { action }
            }
            // **The menu's export is this one.** It publishes what it can do rather than handing the
            // export's ownership to the Scene: the model, the phase and the injected action all stay
            // here, and the menu item calls the same closure the button calls. While an export is in
            // flight it publishes `nil`, so the menu is disabled for exactly the reason the button is.
            .focusedSceneValue(\.exportReport, model.phase == .exporting ? nil : run)
    }

    /// One export, started the same way from the toolbar and from the menu.
    private var run: @MainActor @Sendable () -> Void {
        let model = model
        let report = report
        let measurements = ExportableMeasurements.measurements(
            signalLevelMetrics: signalLevelMetrics,
            truePeak: truePeak,
            loudness: loudness,
            programmeBandwidth: programmeBandwidth
        )
        return { Task { await model.export(report, measurements: measurements) } }
    }

    /// The transient phase sits beside the action rather than occupying a permanent row of any section —
    /// the arrangement the report page already used, kept exactly as it was.
    private var action: some View {
        HStack(spacing: 8) {
            switch model.phase {
            case .idle:
                EmptyView()
            case .exporting:
                Text("Exporting…").font(.callout).foregroundStyle(.secondary)
            case .succeeded:
                Text("Exported").font(.callout).foregroundStyle(.secondary)
            case let .failed(message):
                Text(message).font(.callout).foregroundStyle(.red)
            }

            Button("Export JSON…") { run() }
                .disabled(model.phase == .exporting)
        }
    }
}

public extension View {
    /// Attaches the report's export action to the window, for as long as this surface is on screen.
    ///
    /// **Applied once, to the surface that exists exactly when a report does** — never per section, so
    /// the control neither multiplies with the sections nor disappears with any of them.
    func reportExportToolbar(
        report: InspectionReport,
        signalLevelMetrics: SignalLevelMetricsPresentation,
        truePeak: TruePeakPresentation,
        loudness: LoudnessPresentation,
        programmeBandwidth: SignificantBandwidthPresentation,
        export: @escaping ReportExportAction
    ) -> some View {
        modifier(ReportExportToolbar(
            report: report,
            signalLevelMetrics: signalLevelMetrics,
            truePeak: truePeak,
            loudness: loudness,
            programmeBandwidth: programmeBandwidth,
            export: export
        ))
    }
}

/// **The export's own focused value, declared where the export lives.**
///
/// It is published by the modifier that owns the export model and read by the menu bar in the
/// composition root — which is the direction the module graph runs. Declaring it beside the menu instead
/// would have put a key for something `FeatureAnalysis` owns in a module `FeatureAnalysis` cannot see.
///
/// `nil` while an export is in flight, so the menu item is disabled for exactly the reason the button is.
public struct ReportExportActionKey: FocusedValueKey {
    public typealias Value = @MainActor @Sendable () -> Void
}

public extension FocusedValues {
    var exportReport: (@MainActor @Sendable () -> Void)? {
        get { self[ReportExportActionKey.self] }
        set { self[ReportExportActionKey.self] = newValue }
    }
}

import Foundation
import SwiftUI
import Testing

import AudioInspectorDomain
@testable import FeatureAnalysis
import FeatureImport
@testable import AudioInspectorApp

// R9 Group 2's subject: **the macOS layer the application did not have.**
//
// It had no `Commands`, no shortcut but Return on the idle screen, and its window-level actions in a bar
// along the bottom of the report. These tests hold what replaced that: where the actions live, what the
// menu can and cannot do, and that a command is enabled exactly when the window can perform it.

@Suite("App — the workspace's interaction layer")
struct WorkspaceInteractionTests {

    private func code(of path: String) throws -> [String] {
        try String(
            contentsOf: URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent(path),
            encoding: .utf8
        )
        .components(separatedBy: .newlines)
        .filter { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            return !(trimmed.hasPrefix("//") || trimmed.hasPrefix("*") || trimmed.hasPrefix("/*"))
        }
    }

    private func root() throws -> [String] { try code(of: "Sources/AudioInspectorApp/RootView.swift") }
    private func commands() throws -> [String] {
        try code(of: "Sources/AudioInspectorApp/Workspace/WorkspaceCommands.swift")
    }

    // MARK: - Where the window's actions live

    /// **Choose, Compare and Close are actions on the window's subject, not on a section**, so they sit
    /// in the toolbar rather than in a bar along the bottom of one section's content.
    @Test("the window's actions are in the toolbar")
    func theWindowsActionsAreInTheToolbar() throws {
        let source = try root()
        let start = try #require(source.firstIndex { $0.contains(".toolbar {") })
        let end = try #require(source[start...].firstIndex { $0.contains(".reportExportToolbar(") })
        let toolbar = Array(source[start ..< end])
        #expect(toolbar.contains { $0.contains("Button(WorkspaceCopy.startComparison)") })
        #expect(toolbar.contains { $0.contains("Button(WorkspaceCopy.closeComparison)") })
        #expect(toolbar.contains { $0.contains("Button(WorkspaceCopy.chooseAnotherFile)") })
    }

    /// **The bottom bar is gone, and nothing was left behind in it.** A control offered twice is a
    /// control a reader has to decide between.
    @Test("no action is offered twice")
    func noActionIsOfferedTwice() throws {
        let source = try root()
        for action in ["Button(WorkspaceCopy.startComparison)", "Button(WorkspaceCopy.closeComparison)",
                       "Button(WorkspaceCopy.chooseAnotherFile)"] {
            #expect(source.filter { $0.contains(action) }.count == 1, "\(action) is offered twice")
        }
        #expect(!source.contains { $0.contains("comparisonControls") }, "the bottom bar's group survives")
    }

    /// The toolbar belongs to the window, so it is attached outside the section routing — the same place
    /// the export's own toolbar is attached, and for the same reason.
    @Test("the toolbar is attached above the section routing")
    func theToolbarIsAboveTheRouting() throws {
        let source = try root()
        let toolbar = try #require(source.firstIndex { $0.contains(".toolbar {") })
        let routing = try #require(source.firstIndex { $0.contains("switch navigation.section") })
        #expect(toolbar < routing)
    }

    // MARK: - The menu, and what it may not take

    @Test("the shortcuts are the platform's, and ⌘W is not one of them")
    func theShortcutsAreThePlatforms() throws {
        let source = try commands()
        #expect(source.contains { $0.contains("Button(WorkspaceCopy.chooseAnotherFile)") })
        #expect(source.contains { $0.contains(#".keyboardShortcut("o", modifiers: .command)"#) })
        #expect(source.contains { $0.contains("Button(WorkspaceCopy.startComparison)") })
        #expect(source.contains { $0.contains(#".keyboardShortcut("o", modifiers: [.command, .shift])"#) })
        #expect(source.contains { $0.contains("Button(WorkspaceCopy.exportReport)") })
        #expect(source.contains { $0.contains(#".keyboardShortcut("e", modifiers: .command)"#) })

        // **⌘W stays window-close.** Closing a comparison is not closing a window, and binding the most
        // destructive-looking key in the menu to something that depends on what is on screen is how a
        // reader loses work. Close comparison takes no shortcut at all.
        for hijack in [#""w""#, ".cancelAction", ".defaultAction", "CommandGroup(replacing: .windowList)",
                       "CommandGroup(replacing: .saveItem)"] {
            #expect(!source.contains { $0.contains(hijack) }, "the menu takes \(hijack)")
        }
        let close = try #require(source.firstIndex { $0.contains("Button(WorkspaceCopy.closeComparison)") })
        let afterClose = Array(source[close ... min(close + 2, source.count - 1)])
        #expect(!afterClose.contains { $0.contains("keyboardShortcut") },
                "close comparison was given a shortcut")
    }

    /// **The menu calls what the buttons call.** Nothing in it knows what an inspection is; it reads the
    /// closures the focused window published, so a command and a button cannot drift.
    @Test("the menu duplicates no lifecycle logic")
    func theMenuDuplicatesNothing() throws {
        let source = try commands()
        for lifecycle in ["ImportFlowModel", "selectAndInspect", "selectAndCompare", "dismissComparison",
                          "ReportExportModel", "InspectionReport", "SourceInspection"] {
            #expect(!source.contains { $0.contains(lifecycle) }, "the menu knows about \(lifecycle)")
        }
        #expect(source.contains { $0.contains("actions?.chooseAnotherFile?()") })
        #expect(source.contains { $0.contains("actions?.compareAnotherFile?()") })
        #expect(source.contains { $0.contains("actions?.closeComparison?()") })
        #expect(source.contains { $0.contains("exportReport?()") })
    }

    /// **Absence is the enablement rule**, so a menu item is never enabled for something the window
    /// cannot do — there is no state in which a command looks available and then silently does nothing.
    @Test("every command is disabled exactly when its action does not exist")
    func everyCommandIsDisabledWhenItCannotAct() throws {
        let source = try commands()
        for guarded in ["disabled(actions?.chooseAnotherFile == nil)",
                        "disabled(actions?.compareAnotherFile == nil)",
                        "disabled(actions?.closeComparison == nil)",
                        "disabled(exportReport == nil)"] {
            #expect(source.contains { $0.contains(guarded) }, "a command is missing \(guarded)")
        }
    }

    // MARK: - Which window a command acts on

    /// **A scene value, so a command can only reach the window the reader is looking at.** No singleton,
    /// no global, and nothing in the menu holds a flow.
    @Test("the actions are published per window, and nothing is global")
    func theActionsArePublishedPerWindow() throws {
        #expect(try root().contains { $0.contains(#".focusedSceneValue(\.workspaceActions, workspaceActions)"#) })
        #expect(try code(of: "Sources/FeatureAnalysis/ReportExportToolbar.swift")
            .contains { $0.contains(#".focusedSceneValue(\.exportReport,"#) })
        for file in ["Sources/AudioInspectorApp/Workspace/WorkspaceActions.swift",
                     "Sources/AudioInspectorApp/Workspace/WorkspaceCommands.swift"] {
            let source = try code(of: file)
            for global in ["static var shared", "static let shared", "class ", "NotificationCenter",
                           "UserDefaults", "@Observable"] {
                #expect(!source.contains { $0.contains(global) }, "\(file) introduces \(global)")
            }
        }
        // The Scene applies the commands and owns nothing else.
        let shell = try code(of: "App/AudioInspector/AudioInspectorMainApp.swift")
        #expect(shell.contains { $0.contains(".commands { WorkspaceCommands() }") })
        #expect(!shell.contains { $0.contains("ImportFlowModel") }, "the flow moved up to the Scene")
    }

    /// Enablement is the flow's own rule, read once and used by both the toolbar and the menu.
    @Test("the enablement rules are the flow's own")
    func theEnablementRulesAreTheFlows() throws {
        let source = try root()
        #expect(source.contains { $0.contains("private var canCompare: Bool") })
        #expect(source.contains { $0.contains("private var canCloseComparison: Bool") })
        // A comparison needs a report, and one is already running while a second loads.
        #expect(source.contains { $0.contains("guard case .report = flow.state else { return false }") })
        // Nothing to close until there is one on screen.
        #expect(source.contains { $0.contains("case .none, .loading: false") })
        #expect(source.contains { $0.contains("case .ready, .failed: true") })
    }

    // MARK: - Navigation, unchanged

    /// Group 2 adds no navigation shortcut and no section persistence: the native picker is already
    /// keyboard-operable and announces its own selection, and R1's rule still moves the reader.
    @Test("section navigation gains no shortcut and no persistence")
    func navigationIsUnchanged() throws {
        let source = try root()
        #expect(source.contains { $0.contains(".pickerStyle(.segmented)") })
        #expect(source.contains { $0.contains(".accessibilityLabel(WorkspaceCopy.sectionNavigation)") })
        #expect(source.filter { $0.contains("navigation.section") }.count == 2)
        #expect(!source.contains { $0.contains("UserDefaults") })
        // No command touches the section.
        for touching in ["navigation", "WorkspaceSection", "select("] {
            #expect(!(try commands()).contains { $0.contains(touching) }, "the menu touches \(touching)")
        }
    }

    // MARK: - Accessibility

    /// **A heading a reader can see is not a heading an assistive reader hears with each row under it.**
    /// On a surface showing two files, *"Name. clip.wav"* leaves the one thing that matters unsaid.
    @Test("each identity row names the file it belongs to")
    func identityRowsNameTheirFile() throws {
        let source = try code(of: "Sources/FeatureAnalysis/ComparisonOverviewView.swift")
        #expect(source.contains { $0.contains(#".accessibilityLabel("\(position). \(name). \(value)")"# ) })
        #expect(source.filter { $0.contains("OverviewIdentityRow(position: position") }.count == 5)
    }

    /// One element per drawing, and it says which file it is. A drawing cannot be read, and announcing
    /// thousands of buckets or cells in sequence would be far worse than silence.
    @Test("a drawing is one element that names its file")
    func aDrawingIsOneElement() throws {
        let paired = try code(of: "Sources/FeatureAnalysis/PairedVisualsView.swift")
        #expect(paired.filter { $0.contains(".accessibilityElement(children: .ignore)") }.count == 2)
        #expect(paired.filter { $0.contains(".accessibilityLabel(text.accessibilityLabel)") }.count == 2)
        // The lane's spoken sentence begins with the file's position.
        let copy = try code(of: "Sources/FeatureAnalysis/PairedVisualsCopy.swift")
        #expect(copy.contains { $0.contains(#"accessibilityLabel: (["\(attribution)."]"# ) })
        // And nothing anywhere announces a bucket, a bin or a cell.
        for file in ["Sources/FeatureAnalysis/WaveformView.swift",
                     "Sources/FeatureAnalysis/SpectrogramView.swift",
                     "Sources/FeatureAnalysis/PairedVisualsView.swift"] {
            let source = try code(of: file)
            for exposed in ["ForEach(envelope.buckets", "ForEach(spectrogram.values",
                            "accessibilityLabel(bucket", "accessibilityLabel(cell"] {
                #expect(!source.contains { $0.contains(exposed) }, "\(file) exposes \(exposed)")
            }
        }
    }

    /// Nothing spoken anywhere may be an aggregate over the two files.
    @Test("no accessibility string states an aggregate")
    func noSpokenAggregate() throws {
        var strings: [String] = []
        for file in ["ComparisonOverviewView", "MeasurementComparisonView", "ReportDetailsView",
                     "PairedVisualsCopy", "ReportMeasurementsView"] {
            let source = try code(of: "Sources/FeatureAnalysis/\(file).swift")
            for line in source where line.contains("accessibility") {
                strings += line.matches(of: /"[^"]*"/).map { String($0.output).trimmingCharacters(in: ["\""]) }
            }
        }
        strings += [ComparisonCopy.firstFile, ComparisonCopy.secondFile, WorkspaceCopy.startComparison,
                    WorkspaceCopy.closeComparison, WorkspaceCopy.chooseAnotherFile,
                    WorkspaceCopy.exportReport, WorkspaceCopy.sectionNavigation]
        for aggregate in ["match", "matches", "identical", "similar", "similarity", "confidence",
                          "differences", "better", "worse", "warnings", "notes", "score", "grade"] {
            for string in strings {
                #expect(
                    string.range(of: "\\b\(aggregate)\\b", options: [.regularExpression, .caseInsensitive]) == nil,
                    "a spoken string states \(aggregate): \"\(string)\""
                )
            }
        }
    }
}

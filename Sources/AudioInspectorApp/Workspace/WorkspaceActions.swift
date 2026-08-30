import SwiftUI

/// **What a window can be asked to do, published for the menu bar to find.**
///
/// The menu lives on the `Scene` and the flow lives in a window's own state, so something has to cross
/// that gap. This is the smallest thing that can: **four optional closures and nothing else.** The Scene
/// never learns what an `ImportFlowModel` is, never holds one, and cannot outlive one.
///
/// ## Absence is the enablement rule
///
/// A closure is `nil` exactly when the action cannot be performed — no report to export, no report to
/// compare against, no comparison to close. A menu item is enabled exactly when its closure exists, so
/// **there is no state in which a command appears available and then silently does nothing**. The rule
/// is the same one the buttons already use; it is not restated here, it is passed in.
///
/// ## Why the scene, and not the view
///
/// `focusedSceneValue` publishes for the whole window rather than for whatever subview happens to hold
/// focus, which is what a *window-level* action needs: ⌘E must work while the reader is inside a table.
/// It is per-window by construction, so a command can only ever act on the window the reader is looking
/// at — the property `WorkspaceCommandsTests` asserts, and the reason no global object appears here.
public struct WorkspaceActions: Equatable {
    /// Choose the file this window inspects. Available in every state, including before the first one.
    public let chooseAnotherFile: (@MainActor @Sendable () -> Void)?
    /// Compare the report on screen against a second file. `nil` unless there is a report, and while a
    /// second file is already being inspected.
    public let compareAnotherFile: (@MainActor @Sendable () -> Void)?
    /// Close the comparison. `nil` unless one is on screen.
    public let closeComparison: (@MainActor @Sendable () -> Void)?

    public init(
        chooseAnotherFile: (@MainActor @Sendable () -> Void)? = nil,
        compareAnotherFile: (@MainActor @Sendable () -> Void)? = nil,
        closeComparison: (@MainActor @Sendable () -> Void)? = nil
    ) {
        self.chooseAnotherFile = chooseAnotherFile
        self.compareAnotherFile = compareAnotherFile
        self.closeComparison = closeComparison
    }

    /// Closures are not `Equatable`, and what matters to the framework is **which actions exist** rather
    /// than which closure instance carries them: a re-render that produces the same availability should
    /// not invalidate the menu.
    public static func == (lhs: WorkspaceActions, rhs: WorkspaceActions) -> Bool {
        (lhs.chooseAnotherFile == nil) == (rhs.chooseAnotherFile == nil)
            && (lhs.compareAnotherFile == nil) == (rhs.compareAnotherFile == nil)
            && (lhs.closeComparison == nil) == (rhs.closeComparison == nil)
    }
}

public struct WorkspaceActionsKey: FocusedValueKey {
    public typealias Value = WorkspaceActions
}

public extension FocusedValues {
    var workspaceActions: WorkspaceActions? {
        get { self[WorkspaceActionsKey.self] }
        set { self[WorkspaceActionsKey.self] = newValue }
    }
}

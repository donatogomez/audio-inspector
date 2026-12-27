import SwiftUI

/// **The menu bar, and the three shortcuts a macOS document window is expected to have.**
///
/// The application had no `Commands` at all: every action was a button and nothing had a shortcut, which
/// is not what a macOS app is. This adds the smallest set that makes it one.
///
/// | | | |
/// | --- | --- | --- |
/// | ⌘O | Choose an audio file… | the platform's *Open*, and this app opens exactly one kind of thing |
/// | ⇧⌘O | Compare with another file… | a second *open*, so the shifted form of the same key |
/// | ⌘E | Export JSON… | the platform's *Export*, in the File menu where exports live |
///
/// **⌘W is not touched, and Close comparison takes no shortcut.** Closing a comparison is not closing a
/// window, and giving it ⌘W would make the most destructive-looking key in the menu do something else
/// depending on what is on screen. It stays a menu item and a toolbar button, which is where a reader
/// can see what it does before doing it. No other shortcut is invented for it: none is conventional, and
/// an unconventional one is a shortcut nobody finds and everybody has to remember.
///
/// ## Each item calls the same closure the button calls
///
/// Nothing here knows what an inspection is. It reads the actions the focused window published and calls
/// them, so a command and a button are the same code path and cannot drift — and an item is enabled
/// exactly when its closure exists, which is the window's own rule rather than a second copy of it.
public struct WorkspaceCommands: Commands {
    @FocusedValue(\.workspaceActions) private var actions: WorkspaceActions?
    @FocusedValue(\.exportReport) private var exportReport: (@MainActor () -> Void)?

    public init() {}

    public var body: some Commands {
        // **Replacing the New Item group rather than adding a menu.** The app has no documents to
        // create, so the group macOS reserves for that is where its one way to begin belongs.
        CommandGroup(replacing: .newItem) {
            Button(WorkspaceCopy.chooseAnotherFile) { actions?.chooseAnotherFile?() }
                .keyboardShortcut("o", modifiers: .command)
                .disabled(actions?.chooseAnotherFile == nil)

            Button(WorkspaceCopy.startComparison) { actions?.compareAnotherFile?() }
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(actions?.compareAnotherFile == nil)

            Divider()

            Button(WorkspaceCopy.closeComparison) { actions?.closeComparison?() }
                .disabled(actions?.closeComparison == nil)
        }

        // An export is not a save: it produces a second artefact and leaves the subject alone. macOS puts
        // it after the import/export divider in File, which is what this group is.
        CommandGroup(replacing: .importExport) {
            Button(WorkspaceCopy.exportReport) { exportReport?() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(exportReport == nil)
        }
    }
}

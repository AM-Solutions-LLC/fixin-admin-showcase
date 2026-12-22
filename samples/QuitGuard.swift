// Excerpt from fixin Admin's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

/// Asks before quitting with unsaved instruction-template edits: drafts live
/// only in memory until Save writes them, so quitting used to drop them.
@MainActor
final class AdminAppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        let store = InstructionTemplateEditorStore.shared
        let count = store.dirtyPaths.count
        guard count > 0 else { return .terminateNow }

        let alert = NSAlert()
        alert.messageText = count == 1
            ? "Save your template edit before quitting?"
            : "Save your \(count) template edits before quitting?"
        alert.informativeText = "Instruction Templates has unsaved changes. If you discard them, they can't be recovered."
        alert.addButton(withTitle: "Save All")
        alert.addButton(withTitle: "Cancel")
        let discard = alert.addButton(withTitle: "Discard")
        discard.hasDestructiveAction = true

        switch alert.runModal() {
        case .alertFirstButtonReturn:
            store.saveAllDirty()
            if store.dirtyPaths.isEmpty { return .terminateNow }
            // A file changed on disk or couldn't be written. Stay open and
            // show the editor, where the error or overwrite prompt is waiting.
            NotificationCenter.default.post(
                name: .adminDashboardNavigate,
                object: AdminShellView.Section.instructionTemplates
            )
            return .terminateCancel
        case .alertThirdButtonReturn:
            return .terminateNow
        default:
            return .terminateCancel
        }
    }
}

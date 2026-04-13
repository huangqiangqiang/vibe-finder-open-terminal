import AppKit
import FinderTerminalShared
import Foundation

final class AgentAppDelegate: NSObject, NSApplicationDelegate {
    private let terminalLauncher = TerminalLauncher()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.prohibited)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            guard let folderURL = FinderTerminalCommand.decodeOpenRequest(from: url) else {
                continue
            }

            terminalLauncher.openTerminal(at: folderURL)
        }
    }
}

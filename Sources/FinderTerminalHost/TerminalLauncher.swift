import AppKit
import Foundation

final class TerminalLauncher {
    private let terminalBundleIdentifier = "com.apple.Terminal"

    func openTerminal(at folderURL: URL) {
        let normalizedFolderURL = normalizedDirectoryURL(from: folderURL)

        guard let terminalApplicationURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: terminalBundleIdentifier) else {
            return
        }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        configuration.addsToRecentItems = false
        configuration.createsNewApplicationInstance = true

        NSWorkspace.shared.open([normalizedFolderURL], withApplicationAt: terminalApplicationURL, configuration: configuration) { _, _ in
        }
    }

    private func normalizedDirectoryURL(from url: URL) -> URL {
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue {
            return url.standardizedFileURL
        }

        return url.deletingLastPathComponent().standardizedFileURL
    }
}

import AppKit
import FinderSync
import FinderTerminalShared
import Foundation

final class FinderSyncExtension: FIFinderSync {
    override init() {
        super.init()

        // Monitor the root so the contextual menu appears throughout Finder.
        FIFinderSyncController.default().directoryURLs = [
            URL(fileURLWithPath: "/"),
        ]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        switch menuKind {
        case .contextualMenuForItems, .contextualMenuForContainer, .contextualMenuForSidebar:
            let menu = NSMenu(title: "")
            let item = NSMenuItem(title: "打开 Terminal", action: #selector(openTerminal(_:)), keyEquivalent: "")
            item.target = self
            menu.addItem(item)
            return menu
        default:
            return nil
        }
    }

    @objc private func openTerminal(_ sender: Any?) {
        guard let folderURL = resolvedFolderURL(),
              let requestURL = FinderTerminalCommand.makeOpenRequestURL(for: folderURL),
              let hostApplicationURL = hostApplicationURL() else {
            return
        }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        configuration.addsToRecentItems = false

        NSWorkspace.shared.open([requestURL], withApplicationAt: hostApplicationURL, configuration: configuration) { _, _ in
        }
    }

    private func resolvedFolderURL() -> URL? {
        let controller = FIFinderSyncController.default()

        if let targetedURL = controller.targetedURL() {
            return directoryURL(for: targetedURL)
        }

        if let selectedURL = controller.selectedItemURLs()?.first {
            return directoryURL(for: selectedURL)
        }

        return nil
    }

    private func directoryURL(for itemURL: URL) -> URL {
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: itemURL.path, isDirectory: &isDirectory), isDirectory.boolValue {
            return itemURL.standardizedFileURL
        }

        return itemURL.deletingLastPathComponent().standardizedFileURL
    }

    private func hostApplicationURL() -> URL? {
        let extensionBundleURL = Bundle.main.bundleURL.standardizedFileURL
        let appBundleURL = extensionBundleURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()

        guard appBundleURL.pathExtension == "app" else {
            return nil
        }

        return appBundleURL
    }
}

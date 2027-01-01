#if os(macOS)
import AppKit
import AIQuadCore
import Foundation

enum LaunchError: LocalizedError {
    case notInstalled(DesktopAppID)

    var errorDescription: String? {
        switch self {
        case .notInstalled(let app):
            return "未找到 \(app.applicationName).app（\(app.bundleIdentifier)）。请先安装该桌面版。"
        }
    }
}

struct AppLauncher {
    func launch(_ app: DesktopAppID) async throws -> Bool {
        if let running = NSRunningApplication.runningApplications(withBundleIdentifier: app.bundleIdentifier).first {
            running.activate(options: [.activateIgnoringOtherApps])
            return true
        }

        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.bundleIdentifier) else {
            throw LaunchError.notInstalled(app)
        }

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        _ = try await NSWorkspace.shared.openApplication(at: url, configuration: configuration)

        for _ in 0..<20 {
            if NSRunningApplication.runningApplications(withBundleIdentifier: app.bundleIdentifier).first != nil {
                return true
            }
            try await Task.sleep(nanoseconds: 200_000_000)
        }
        return NSRunningApplication.runningApplications(withBundleIdentifier: app.bundleIdentifier).first != nil
    }

    func processIdentifier(for app: DesktopAppID) -> pid_t? {
        NSRunningApplication.runningApplications(withBundleIdentifier: app.bundleIdentifier).first?.processIdentifier
    }

    func activate(_ app: DesktopAppID) {
        NSRunningApplication.runningApplications(withBundleIdentifier: app.bundleIdentifier)
            .first?
            .activate(options: [.activateIgnoringOtherApps])
    }
}
#endif

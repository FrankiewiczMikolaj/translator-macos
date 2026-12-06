import AppKit

/// Keeps one copy of the app running: two would show two icons and compete for the shortcut.
/// The newest launch wins, so running a new build replaces the running copy.
@MainActor
enum SingleInstance {
    /// How long other copies get to quit before they're force-terminated.
    private static let gracePeriod: Duration = .seconds(1)

    static func terminateOtherInstances() {
        guard let bundleID = Bundle.main.bundleIdentifier else { return }
        let others = ([bundleID] + LegacyMigration.legacyBundleIdentifiers)
            .flatMap(NSRunningApplication.runningApplications(withBundleIdentifier:))
            .filter { $0 != .current }
        guard !others.isEmpty else { return }

        others.forEach { $0.terminate() }
        // A copy paused in the debugger can't respond to a polite quit request.
        Task {
            try? await Task.sleep(for: gracePeriod)
            others.filter { !$0.isTerminated }.forEach { $0.forceTerminate() }
        }
    }
}

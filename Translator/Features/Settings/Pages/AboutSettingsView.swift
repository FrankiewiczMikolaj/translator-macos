import SwiftUI

/// App version and privacy summary.
struct AboutSettingsView: View {
    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "–"
        let build = info?["CFBundleVersion"] as? String ?? "–"
        return "Version \(short) (\(build))"
    }

    var body: some View {
        SettingsPage {
            VStack(spacing: 8) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 88, height: 88)
                    .accessibilityHidden(true)
                Text("Translator").font(.system(size: 20, weight: .semibold))
                Text(version).font(.system(size: 12)).foregroundStyle(.secondary)
                Text("Translate selected text in any app with a single shortcut.")
                    .font(.system(size: 12))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: 360)
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 4).padding(.bottom, 8)

            SettingsSection("Privacy") {
                SettingsGroup {
                    privacyRow("No analytics or tracking", symbol: "hand.raised.fill")
                    privacyRow("API keys are stored in your Keychain", symbol: "key.fill")
                    privacyRow("On-device translation never leaves your Mac", symbol: "lock.laptopcomputer")
                }
            }
        }
    }

    private func privacyRow(_ text: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .frame(width: 20)
            Text(text).font(.system(size: 13))
            Spacer(minLength: 0)
        }
        .padding(SettingsMetrics.rowPadding)
        .frame(minHeight: SettingsMetrics.rowMinHeight)
    }
}

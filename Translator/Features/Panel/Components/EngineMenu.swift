import SwiftUI

/// Engine switch in the bottom bar: an AI provider or Apple on-device translation.
struct EngineMenu: View {
    @Binding var selection: String
    /// Called after the engine changes, so the current text is translated again.
    let onChange: () -> Void

    @AppStorage(Preferences.Key.model) private var model = Preferences.Default.model
    @AppStorage(Preferences.Key.llmProvider) private var provider = Preferences.Default.llmProvider.rawValue

    private var selectedKind: TranslationEngineKind { TranslationEngineKind(rawValue: selection) ?? Preferences.Default.engine }
    private var providerName: String { (LLMProvider(rawValue: provider) ?? .custom).shortTitle }

    /// "anthropic/claude-opus-5.5" → "claude-opus-5.5"
    private var shortModelName: String {
        model.split(separator: "/").last.map(String.init) ?? model
    }

    var body: some View {
        Menu {
            // Toggles render as checkmarked menu items.
            Toggle(isOn: isSelected(.llm)) {
                Label("\(providerName) · \(model)", systemImage: TranslationEngineKind.llm.symbolName)
            }
            Toggle(isOn: isSelected(.apple)) {
                Label(TranslationEngineKind.apple.title, systemImage: TranslationEngineKind.apple.symbolName)
            }
        } label: {
            HoverHighlight {
                HStack(spacing: 5) {
                    Image(systemName: selectedKind.symbolName)
                    Text(selectedKind == .apple ? selectedKind.title : "\(providerName) · \(shortModelName)").lineLimit(1)
                    Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(PanelTheme.secondary)
            }
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Translation engine")
    }

    private func isSelected(_ kind: TranslationEngineKind) -> Binding<Bool> {
        Binding(get: { selection == kind.rawValue }, set: { if $0 { select(kind) } })
    }

    private func select(_ kind: TranslationEngineKind) {
        guard selection != kind.rawValue else { return }
        selection = kind.rawValue
        onChange()
    }
}

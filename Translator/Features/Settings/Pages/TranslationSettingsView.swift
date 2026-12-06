import SwiftUI
import Translation

/// The translation engine, and the AI provider's connection details.
struct TranslationSettingsView: View {
    @AppStorage(Preferences.Key.engine) private var engine = Preferences.Default.engine.rawValue
    @AppStorage(Preferences.Key.llmProvider) private var provider = Preferences.Default.llmProvider.rawValue
    @AppStorage(Preferences.Key.baseURL) private var baseURL = Preferences.Default.baseURL
    @AppStorage(Preferences.Key.model) private var model = Preferences.Default.model
    @AppStorage(Preferences.Key.targetLanguage) private var targetLanguage = Preferences.Default.targetLanguage
    @AppStorage(Preferences.Key.alternateLanguage) private var alternateLanguage = Preferences.Default.alternateLanguage

    @EnvironmentObject private var settings: SettingsModel
    @State private var isBrowsingModels = false
    @State private var isReplacingKey = false

    private var selectedEngine: TranslationEngineKind { TranslationEngineKind(rawValue: engine) ?? Preferences.Default.engine }
    private var selectedProvider: LLMProvider { LLMProvider(rawValue: provider) ?? .custom }

    var body: some View {
        SettingsPage {
            SettingsSection("Translation service") {
                HStack(spacing: 10) {
                    SelectionCard(
                        title: TranslationEngineKind.apple.title,
                        subtitle: "Apple Translation. Private, fast, and available offline.",
                        symbolName: TranslationEngineKind.apple.symbolName,
                        isSelected: selectedEngine == .apple
                    ) { select(.apple) }
                    SelectionCard(
                        title: TranslationEngineKind.llm.title,
                        subtitle: "Large language models. More natural, context-aware results.",
                        symbolName: TranslationEngineKind.llm.symbolName,
                        isSelected: selectedEngine == .llm
                    ) { select(.llm) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            switch selectedEngine {
            case .llm:
                providerSection
                connectionSection
            case .apple:
                languagePacksSection
            }
        }
        .onAppear {
            settings.refreshAppleAvailability(alternateLanguage, targetLanguage)
            // A model ID left over from another provider, e.g. after an upgrade.
            if !selectedProvider.accepts(model: model) { model = selectedProvider.defaultModel }
        }
        .onChange(of: provider) { oldValue, newValue in
            let newProvider = LLMProvider(rawValue: newValue) ?? .custom
            model = settings.model(afterSwitchingFrom: LLMProvider(rawValue: oldValue), to: newProvider, currentModel: model)
            if let url = newProvider.baseURL { baseURL = url }
        }
        .onChange(of: settings.hasAPIKey) { _, _ in isReplacingKey = false }
        .translationTask(settings.languageDownload) { session in
            // `TranslationSession` isn't `Sendable`; the framework hands it to this task for its sole use.
            nonisolated(unsafe) let session = session
            var downloadError: (any Error)?
            do {
                try await session.prepareTranslation()
            } catch {
                downloadError = error
            }
            settings.languageDownloadDidFinish(alternateLanguage, targetLanguage, error: downloadError)
        }
    }

    private func select(_ kind: TranslationEngineKind) {
        withAnimation(.easeOut(duration: 0.15)) { engine = kind.rawValue }
    }

    // MARK: AI provider

    private var providerSection: some View {
        SettingsSection("Provider", footer: selectedProvider.summary) {
            SettingsGroup {
                SettingsRow("Service") {
                    Picker("Service", selection: $provider) {
                        ForEach(LLMProvider.allCases.filter { $0 != .custom }) { Text($0.title).tag($0.rawValue) }
                        Divider()
                        Text(LLMProvider.custom.title).tag(LLMProvider.custom.rawValue)
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                }

                if selectedProvider == .custom {
                    SettingsRow("Endpoint URL", subtitle: "OpenAI-compatible base URL.") {
                        TextField("Endpoint URL", text: $baseURL, prompt: Text("https://example.com/v1"))
                            .labelsHidden()
                            .settingsField()
                            .frame(width: SettingsMetrics.controlWidth)
                    }
                }

                if !selectedProvider.isLocal {
                    apiKeyRow
                    if let status = settings.apiKeyStatus {
                        SettingsStatusRow(text: status.text, isError: status.isError)
                    }
                }

                SettingsRow("Model", subtitle: selectedProvider.modelHint) {
                    TextField("Model", text: $model, prompt: Text(selectedProvider.modelPlaceholder))
                        .labelsHidden()
                        .settingsField(trailingPadding: 28)
                        .overlay(alignment: .trailing) {
                            FieldAccessoryButton(help: "Browse available models") {
                                isBrowsingModels = true
                            } label: {
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(.secondary)
                            }
                            .popover(isPresented: $isBrowsingModels, arrowEdge: .bottom) {
                                ModelBrowser(selection: $model, isPresented: $isBrowsingModels)
                            }
                        }
                        .frame(width: SettingsMetrics.controlWidth)
                }
            }
        }
    }

    /// Without a saved key: a field to paste one, saved with Return or the inline Save button.
    /// With a saved key: its status, and buttons to replace or remove it.
    @ViewBuilder
    private var apiKeyRow: some View {
        if settings.hasAPIKey && !isReplacingKey {
            SettingsRow("API key") {
                HStack(spacing: 10) {
                    StatusLabel(text: "Stored in Keychain", isError: false)
                    Button("Replace…") { isReplacingKey = true }
                    Button("Remove", role: .destructive, action: settings.removeAPIKey)
                }
            }
        } else {
            let hasDraft = !settings.apiKeyDraft.isBlank
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: SettingsMetrics.rowTextSpacing) {
                    Text("API key").font(.system(size: 13))
                    if let page = selectedProvider.apiKeyPage {
                        ExternalLink("Create a key on \(selectedProvider.shortTitle)", destination: page)
                    } else {
                        Text("Stored securely in your Keychain.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                SecureField("API key", text: $settings.apiKeyDraft, prompt: Text(selectedProvider.apiKeyPlaceholder))
                    .labelsHidden()
                    .settingsField(trailingPadding: hasDraft ? 46 : 8)
                    .onSubmit(settings.saveAPIKey)
                    .overlay(alignment: .trailing) {
                        if hasDraft {
                            FieldAccessoryButton(help: "Save to Keychain", action: settings.saveAPIKey) {
                                Text("Save")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                    .frame(width: SettingsMetrics.controlWidth)
            }
            .padding(SettingsMetrics.rowPadding)
            .frame(minHeight: SettingsMetrics.rowMinHeight)
        }
    }

    private var connectionSection: some View {
        SettingsSection("Connection") {
            SettingsGroup {
                SettingsRow("Test connection", subtitle: "Sends a short sample translation to the provider.") {
                    HStack(spacing: 8) {
                        if settings.isTestingConnection {
                            ProgressView().controlSize(.small)
                        }
                        Button("Run Test") { settings.testConnection() }
                            .disabled(settings.isTestingConnection)
                    }
                }
                if let status = settings.connectionStatus {
                    SettingsStatusRow(text: status.text, isError: status.isError)
                }
            }
        }
    }

    // MARK: On-device

    private var languagePacksSection: some View {
        SettingsSection(
            "Language packs",
            footer: "Text never leaves your Mac. Language packs follow your languages in the Languages pane."
        ) {
            SettingsGroup {
                SettingsRow(
                    "\(Language.name(for: targetLanguage)) ↔ \(Language.name(for: alternateLanguage))",
                    subtitle: packSubtitle
                ) {
                    switch settings.appleAvailability {
                    case .installed:
                        StatusLabel(text: "Installed", isError: false)
                    case .supported:
                        Button("Download…") { settings.requestLanguageDownload(alternateLanguage, targetLanguage) }
                    case .unsupported:
                        StatusLabel(text: "Not supported", isError: true)
                    default:
                        ProgressView().controlSize(.small)
                    }
                }
                if let error = settings.downloadError {
                    SettingsStatusRow(text: error, isError: true)
                }
            }
        }
    }

    private var packSubtitle: String? {
        switch settings.appleAvailability {
        case .installed: "Ready for offline use."
        case .supported: "Download required before first use."
        case .unsupported: "This language pair isn’t available on-device."
        default: nil
        }
    }
}

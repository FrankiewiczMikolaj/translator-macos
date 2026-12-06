import SwiftUI

/// The translator panel: source pane, translation pane, swap button, and bottom action bar.
struct TranslatorView: View {
    @ObservedObject var model: TranslatorModel
    @ObservedObject var speech: SpeechController
    let actions: PanelActions

    @AppStorage(Preferences.Key.engine) private var engine = Preferences.Default.engine.rawValue

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                HStack(spacing: 0) {
                    sourcePane
                        .background(
                            RoundedRectangle(cornerRadius: PanelTheme.cardCornerRadius, style: .continuous)
                                .fill(PanelTheme.card)
                        )
                        .padding([.leading, .top, .bottom], 10)
                    translationPane
                        .padding([.trailing, .top, .bottom], 10)
                }
                SwapButton(action: model.swapLanguages)
            }
            bottomBar
        }
        .background(PanelTheme.backgroundTint)
        // Dragging any empty part of the panel moves it; buttons and the text field keep their own clicks.
        .contentShape(Rectangle())
        .gesture(WindowDragGesture())
        .overlayPreferenceValue(LanguagePickerAnchorKey.self) { anchors in
            GeometryReader { proxy in
                if let side = model.openLanguagePicker, let anchor = anchors[side] {
                    languageDropdown(for: side, below: proxy[anchor])
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: PanelTheme.cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: PanelTheme.cornerRadius, style: .continuous)
                .strokeBorder(PanelTheme.border, lineWidth: 0.5)
        )
        .environment(\.colorScheme, .dark)
    }

    // MARK: Source pane

    private var sourcePane: some View {
        VStack(spacing: 14) {
            languageButton(for: .source)

            ZStack(alignment: .topLeading) {
                SourceTextView(text: $model.sourceText, fontSize: PanelTheme.fontSize(for: model.sourceText))
                if model.sourceText.isEmpty {
                    Text("Enter text…")
                        .font(.system(size: PanelTheme.placeholderFontSize))
                        .foregroundStyle(PanelTheme.tertiary)
                        .allowsHitTesting(false)
                }
            }

            HStack(spacing: 2) {
                if !model.sourceText.isEmpty {
                    SpeakButton(isSpeaking: speech.speakingPane == .source, help: "Read aloud", action: model.toggleSourceSpeech)
                    IconButton(systemImage: "xmark", help: "Clear text") { model.sourceText = "" }
                    Spacer()
                    Text(TextStatistics(model.sourceText).summary)
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(PanelTheme.tertiary)
                } else {
                    Spacer()
                }
            }
            .frame(height: 28)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: Language pickers

    private func languageButton(for side: LanguagePickerSide) -> some View {
        LanguagePickerButton(
            side: side,
            title: model.languageTitle(for: side),
            isOpen: model.openLanguagePicker == side
        ) {
            withAnimation(.easeOut(duration: 0.12)) { model.toggleLanguagePicker(side) }
        }
    }

    /// The open dropdown, centered under its button, with a click-away layer behind it.
    private func languageDropdown(for side: LanguagePickerSide, below button: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            Color.black.opacity(0.001)
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.12)) { model.openLanguagePicker = nil }
                }
            LanguagePickerDropdown(
                selection: model.selectedLanguage(for: side),
                allowsAutoDetect: side == .source
            ) { code in
                model.chooseLanguage(code, for: side)
            }
            .offset(x: button.midX - LanguagePickerDropdown.width / 2, y: button.maxY + 6)
            .transition(.opacity.combined(with: .scale(scale: 0.97, anchor: .top)))
        }
    }

    // MARK: Translation pane

    private var translationPane: some View {
        VStack(spacing: 14) {
            languageButton(for: .target)

            ScrollView {
                translationContent
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .scrollIndicators(.never)

            HStack(spacing: 2) {
                if model.hasTranslation {
                    SpeakButton(
                        isSpeaking: speech.speakingPane == .translation,
                        help: "Read aloud (⌥⌘P)",
                        action: model.toggleTranslationSpeech
                    )
                    IconButton(
                        systemImage: model.didCopy ? "checkmark" : "doc.on.doc",
                        help: "Copy without closing",
                        action: model.copyTranslationInPlace
                    )
                }
                if let note = model.alternateLanguageNote {
                    NoteBadge(text: note).padding(.leading, 4)
                }
                Spacer()
            }
            .frame(height: 28)
        }
        .padding(.leading, 34) // clears the swap button
        .padding(.trailing, 22)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var translationContent: some View {
        if let errorMessage = model.errorMessage {
            ErrorCard(message: errorMessage, retry: model.translateNow) { actions.openSettings(.translation) }
        } else if model.translation.isEmpty && model.isTranslating {
            LoadingLines()
        } else if model.translation.isEmpty {
            Text("Translation")
                .font(.system(size: PanelTheme.placeholderFontSize))
                .foregroundStyle(PanelTheme.tertiary)
        } else {
            Text(highlightedTranslation)
                .font(.system(size: PanelTheme.fontSize(for: model.translation)))
                .foregroundStyle(PanelTheme.primary)
                .textSelection(.enabled)
        }
    }

    /// The translation with the word being read aloud highlighted.
    private var highlightedTranslation: AttributedString {
        var text = AttributedString(model.translation)
        if speech.speakingPane == .translation,
           let spokenRange = speech.spokenRange,
           let range = Range(spokenRange, in: text) {
            text[range].backgroundColor = PanelTheme.spokenWordHighlight
        }
        return text
    }

    // MARK: Bottom bar

    private var bottomBar: some View {
        HStack(spacing: 10) {
            AppMenu { actions.openSettings(nil) }
            EngineMenu(selection: $engine, onChange: model.translateNow)
            Spacer()
            ActionButton(title: "Copy Translation", keys: ["⌘", "↩"], isEnabled: model.hasTranslation, action: actions.copy)
            ActionButton(
                title: "Paste to \(model.previousAppName)",
                keys: ["⌥", "⌘", "↩"],
                isEnabled: model.hasTranslation,
                action: actions.paste
            )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(PanelTheme.bottomBar)
        .overlay(alignment: .top) {
            Rectangle().fill(PanelTheme.hairline).frame(height: 0.5)
        }
    }
}

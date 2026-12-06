#if DEBUG
import SwiftUI

// Every state of the translator panel. The real panel is blurred by macOS; previews use a
// stand-in backdrop instead.

private struct PanelPreview: View {
    let model: TranslatorModel

    var body: some View {
        TranslatorView(
            model: model,
            speech: model.speech,
            actions: .none
        )
        .frame(width: 820, height: 460)
        .background(
            LinearGradient(
                colors: [Color(red: 0.25, green: 0.12, blue: 0.55), Color(red: 0.05, green: 0.15, blue: 0.5)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: PanelTheme.cornerRadius, style: .continuous))
        )
        .padding(24)
    }
}

#Preview("Empty") {
    PanelPreview(model: .preview())
}

#Preview("Translating") {
    PanelPreview(model: .preview(
        source: "Could you send me the report by Friday?",
        isTranslating: true,
        detectedLanguage: "en"
    ))
}

#Preview("Result") {
    PanelPreview(model: .preview(
        source: "Could you send me the report by Friday?",
        translation: "Czy mógłbyś przesłać mi raport do piątku?",
        detectedLanguage: "en"
    ))
}

#Preview("Long text") {
    PanelPreview(model: .preview(
        source: String(repeating: "This sentence shows how the panel handles longer passages of text. ", count: 6),
        translation: String(repeating: "To zdanie pokazuje, jak panel radzi sobie z dłuższymi fragmentami tekstu. ", count: 6),
        detectedLanguage: "en"
    ))
}

#Preview("Language picker") {
    PanelPreview(model: .preview(
        source: "Could you send me the report by Friday?",
        translation: "Czy mógłbyś przesłać mi raport do piątku?",
        detectedLanguage: "en",
        openLanguagePicker: .target
    ))
}

#Preview("Error") {
    PanelPreview(model: .preview(
        source: "Hello",
        errorMessage: "Your API key was rejected. Check it in Settings.",
        detectedLanguage: "en"
    ))
}
#endif

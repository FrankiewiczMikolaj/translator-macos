import AVFoundation

/// Reads text aloud with the built-in macOS voices: free, offline, and synthesized in a system
/// process. Publishes the word being spoken so the UI can highlight it.
@MainActor
final class SpeechController: NSObject, ObservableObject {
    enum Pane {
        case source
        case translation
    }

    @Published private(set) var speakingPane: Pane?
    /// Range of the word currently being spoken.
    @Published private(set) var spokenRange: NSRange?

    private let synthesizer = AVSpeechSynthesizer()
    private var currentUtterance: AVSpeechUtterance?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    /// Starts reading `text`, or stops if this pane is already being read.
    func toggle(_ text: String, language: Language.Code?, pane: Pane) {
        if speakingPane == pane {
            stop()
            return
        }
        stop()
        guard !text.isBlank else { return }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = VoiceCatalog.bestVoice(for: language ?? Language.detect(in: text) ?? "en")
        utterance.rate = Float(Preferences.speechRate)
        currentUtterance = utterance
        speakingPane = pane
        synthesizer.speak(utterance)
    }

    func stop() {
        finish()
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }

    private func finish() {
        currentUtterance = nil
        speakingPane = nil
        spokenRange = nil
    }

    private func isCurrent(_ utterance: ObjectIdentifier) -> Bool {
        currentUtterance.map(ObjectIdentifier.init) == utterance
    }

    fileprivate func handleProgress(_ range: NSRange, for utterance: ObjectIdentifier) {
        guard isCurrent(utterance) else { return }
        spokenRange = range
    }

    fileprivate func handleEnd(of utterance: ObjectIdentifier) {
        guard isCurrent(utterance) else { return }
        finish()
    }
}

extension SpeechController: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        willSpeakRangeOfSpeechString characterRange: NSRange,
        utterance: AVSpeechUtterance
    ) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.handleProgress(characterRange, for: id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.handleEnd(of: id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.handleEnd(of: id) }
    }
}

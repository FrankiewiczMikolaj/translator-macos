import Foundation
import Translation

/// On-device translation with Apple's Translation framework: free, offline, and private.
/// Each language pair is downloaded once, from Settings → Translation.
struct AppleTranslationEngine: TranslationEngine {
    enum Failure: LocalizedError, Equatable {
        case unknownSource
        case languagesNotDownloaded(source: String, target: String)
        case unsupportedPair(source: String, target: String)

        var errorDescription: String? {
            switch self {
            case .unknownSource:
                "Couldn't detect the language. Pick the source language above."
            case .languagesNotDownloaded(let source, let target):
                "\(source) and \(target) need a one-time download for on-device translation. Open Settings (⌘,) → Translation to download them."
            case .unsupportedPair(let source, let target):
                "On-device translation doesn't support \(source) → \(target). Switch to an AI provider in Settings."
            }
        }
    }

    /// One session per language pair: creating a session is the slow part.
    @MainActor private static var sessions: [String: TranslationSession] = [:]

    func translate(_ request: TranslationRequest) -> AsyncThrowingStream<String, any Error> {
        AsyncThrowingStream { continuation in
            let task = Task { @MainActor in
                do {
                    continuation.yield(try await Self.translate(request))
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    /// Whether both languages are installed, need downloading, or aren't supported.
    static func availability(from source: Language.Code, to target: Language.Code) async -> LanguageAvailability.Status {
        await LanguageAvailability().status(from: Locale.Language(identifier: source), to: Locale.Language(identifier: target))
    }

    @MainActor
    private static func translate(_ request: TranslationRequest) async throws -> String {
        guard let source = request.source ?? request.detectedSource else { throw Failure.unknownSource }
        let target = request.target
        if Language.isSame(source, target) { return request.text }

        switch await availability(from: source, to: target) {
        case .unsupported:
            throw Failure.unsupportedPair(source: Language.name(for: source), target: Language.name(for: target))
        case .supported:
            throw Failure.languagesNotDownloaded(source: Language.name(for: source), target: Language.name(for: target))
        case .installed:
            break
        @unknown default:
            break
        }

        let key = "\(source)>\(target)"
        let session = sessions[key] ?? TranslationSession(
            installedSource: Locale.Language(identifier: source),
            target: Locale.Language(identifier: target)
        )
        sessions[key] = session
        // `TranslationSession` isn't `Sendable`. Sessions are created, cached, and used on the main actor only.
        nonisolated(unsafe) let mainActorSession = session
        return try await mainActorSession.translate(request.text).targetText
    }
}

import Foundation

/// Streams translations from any OpenAI-compatible Chat Completions API:
/// OpenRouter, OpenAI, or a local server such as Ollama or LM Studio.
struct OpenAICompatibleEngine: TranslationEngine {
    enum Failure: LocalizedError, Equatable {
        case missingAPIKey
        case missingModel
        case invalidBaseURL
        case http(status: Int, message: String)

        var errorDescription: String? {
            switch self {
            case .missingAPIKey: "Add your API key in Settings to start translating."
            case .missingModel: "Choose a model in Settings to start translating."
            case .invalidBaseURL: "The API base URL in Settings isn't valid."
            case .http(401, _): "Your API key was rejected. Check it in Settings."
            case .http(402, _): "Your account is out of credits."
            case .http(429, _): "Rate limited by the provider. Wait a moment and try again."
            case .http(let status, let message): message.isEmpty ? "The provider returned an error (\(status))." : message
            }
        }
    }

    private static let requestTimeout: TimeInterval = 60
    private static let maxErrorBodyLength = 4_000

    let configuration: LLMConfiguration
    var session: URLSession = .shared

    // MARK: Translation

    func translate(_ request: TranslationRequest) -> AsyncThrowingStream<String, any Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    try await streamCompletion(for: request) { continuation.yield($0) }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    private func streamCompletion(for request: TranslationRequest, onChunk: (String) -> Void) async throws {
        guard !configuration.model.isBlank else { throw Failure.missingModel }

        var urlRequest = try makeRequest(path: "chat/completions", method: "POST", requiresKey: true)
        urlRequest.httpBody = try JSONEncoder().encode(
            ChatCompletionsAPI.Request(model: configuration.model, messages: TranslationPrompt.messages(for: request))
        )

        let (bytes, response) = try await session.bytes(for: urlRequest)
        if let status = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(status) {
            var body = Data()
            for try await byte in bytes {
                body.append(byte)
                if body.count >= Self.maxErrorBodyLength { break }
            }
            throw Failure.http(status: status, message: ChatCompletionsAPI.errorMessage(from: body))
        }

        for try await line in bytes.lines {
            switch ChatCompletionsAPI.parseStreamLine(line) {
            case .content(let text): onChunk(text)
            case .failure(let error): throw Failure.http(status: error.code ?? 0, message: error.message ?? "")
            case .done: return
            case nil: continue
            }
        }
    }

    // MARK: Models

    /// Lists the model IDs offered by the provider.
    func availableModels() async throws -> [String] {
        let urlRequest = try makeRequest(path: "models", method: "GET", requiresKey: false)
        let (data, response) = try await session.data(for: urlRequest)
        if let status = (response as? HTTPURLResponse)?.statusCode, !(200..<300).contains(status) {
            throw Failure.http(status: status, message: ChatCompletionsAPI.errorMessage(from: data))
        }
        return try JSONDecoder().decode(ChatCompletionsAPI.ModelList.self, from: data).data
            .map(\.id)
            .filter { !$0.hasSuffix(":batch") }
            .sorted()
    }

    // MARK: Requests

    private func makeRequest(path: String, method: String, requiresKey: Bool) throws -> URLRequest {
        guard let url = configuration.url(for: path) else { throw Failure.invalidBaseURL }

        var request = URLRequest(url: url, timeoutInterval: Self.requestTimeout)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        // Shown as the app name in OpenRouter's activity log.
        request.setValue("Translator", forHTTPHeaderField: "X-Title")

        if let key = configuration.apiKey, !key.isBlank {
            request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        } else if requiresKey && !configuration.isLocalEndpoint {
            throw Failure.missingAPIKey
        }
        return request
    }
}

import Foundation
import Testing
@testable import Translator

struct ChatCompletionsStreamTests {
    @Test func parsesContentDelta() {
        let line = #"data: {"choices":[{"delta":{"content":"Cześć"}}]}"#
        #expect(ChatCompletionsAPI.parseStreamLine(line) == .content("Cześć"))
    }

    @Test func parsesDoneMarker() {
        #expect(ChatCompletionsAPI.parseStreamLine("data: [DONE]") == .done)
    }

    @Test(arguments: [
        ": OPENROUTER PROCESSING",
        "",
        "event: ping",
        #"data: {"choices":[{"delta":{}}]}"#,
        #"data: {"choices":[{"delta":{"content":""}}]}"#,
        "data: not json",
    ])
    func ignoresLinesWithoutContent(line: String) {
        #expect(ChatCompletionsAPI.parseStreamLine(line) == nil)
    }

    @Test func parsesStreamedErrorWithNumericCode() {
        let line = #"data: {"error":{"message":"Overloaded","code":503}}"#
        #expect(ChatCompletionsAPI.parseStreamLine(line) == .failure(.init(message: "Overloaded", code: 503)))
    }

    @Test func parsesStreamedErrorWithStringCode() {
        let line = #"data: {"error":{"message":"Bad key","code":"401"}}"#
        #expect(ChatCompletionsAPI.parseStreamLine(line) == .failure(.init(message: "Bad key", code: 401)))
    }

    @Test func extractsErrorMessageFromResponseBody() {
        let nested = Data(#"{"error":{"message":"Invalid model"}}"#.utf8)
        let flat = Data(#"{"message":"Not found"}"#.utf8)
        let plain = Data("Bad Gateway".utf8)

        #expect(ChatCompletionsAPI.errorMessage(from: nested) == "Invalid model")
        #expect(ChatCompletionsAPI.errorMessage(from: flat) == "Not found")
        #expect(ChatCompletionsAPI.errorMessage(from: plain) == "Bad Gateway")
    }
}

struct LLMConfigurationTests {
    @Test func buildsEndpointURLs() {
        let configuration = LLMConfiguration(baseURL: " https://openrouter.ai/api/v1// ", model: "m", apiKey: nil)
        #expect(configuration.url(for: "chat/completions")?.absoluteString == "https://openrouter.ai/api/v1/chat/completions")
    }

    @Test(arguments: ["", "openrouter.ai/api/v1", "ftp://example.com", "https://"])
    func rejectsInvalidBaseURLs(baseURL: String) {
        #expect(LLMConfiguration(baseURL: baseURL, model: "m", apiKey: nil).url(for: "models") == nil)
    }

    @Test(arguments: [
        ("http://localhost:11434/v1", true),
        ("http://127.0.0.1:1234/v1", true),
        ("http://[::1]:1234/v1", true),
        ("https://openrouter.ai/api/v1", false),
    ])
    func detectsLocalEndpoints(baseURL: String, isLocal: Bool) {
        #expect(LLMConfiguration(baseURL: baseURL, model: "m", apiKey: nil).isLocalEndpoint == isLocal)
    }
}

struct OpenAICompatibleEngineTests {
    private let request = TranslationRequest(text: "Hello", source: nil, detectedSource: "en", target: "pl")

    @Test func requiresModel() async {
        let engine = OpenAICompatibleEngine(configuration: .init(baseURL: "https://openrouter.ai/api/v1", model: " ", apiKey: "key"))
        await #expect(throws: OpenAICompatibleEngine.Failure.missingModel) {
            try await engine.translation(of: request)
        }
    }

    @Test func requiresAPIKeyForRemoteProviders() async {
        let engine = OpenAICompatibleEngine(configuration: .init(baseURL: "https://openrouter.ai/api/v1", model: "m", apiKey: nil))
        await #expect(throws: OpenAICompatibleEngine.Failure.missingAPIKey) {
            try await engine.translation(of: request)
        }
    }

    @Test func rejectsInvalidBaseURL() async {
        let engine = OpenAICompatibleEngine(configuration: .init(baseURL: "not a url", model: "m", apiKey: "key"))
        await #expect(throws: OpenAICompatibleEngine.Failure.invalidBaseURL) {
            try await engine.translation(of: request)
        }
    }

    @Test func promptWrapsTextAndNamesLanguages() {
        let messages = TranslationPrompt.messages(for: .init(text: "Hi", source: "en", detectedSource: nil, target: "pl"))
        #expect(messages.count == 2)
        #expect(messages[0].content.contains("from English into Polish"))
        #expect(messages[1].content == "<source_text>\nHi\n</source_text>")
    }
}

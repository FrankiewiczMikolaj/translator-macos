import Testing
@testable import Translator

struct LLMProviderTests {
    @Test(arguments: [
        ("https://openrouter.ai/api/v1", LLMProvider.openRouter),
        ("https://openrouter.ai/api/v1/", .openRouter),
        (" https://api.openai.com/v1 ", .openAI),
        ("http://localhost:11434/v1", .ollama),
        ("https://example.com/v1", .custom),
    ])
    func matchesPresetByBaseURL(url: String, provider: LLMProvider) {
        #expect(LLMProvider.matching(baseURL: url) == provider)
    }

    @Test func openRouterRequiresVendorPrefix() {
        #expect(LLMProvider.openRouter.accepts(model: "anthropic/claude-haiku-5.5"))
        #expect(!LLMProvider.openRouter.accepts(model: "gpt-6-luna"))
    }

    @Test func openAIRejectsVendorPrefix() {
        #expect(LLMProvider.openAI.accepts(model: "gpt-6-luna"))
        #expect(!LLMProvider.openAI.accepts(model: "anthropic/claude-haiku-5.5"))
        #expect(!LLMProvider.openAI.accepts(model: ""))
    }

    @Test func defaultModelsAreAccepted() {
        for provider in LLMProvider.allCases where !provider.defaultModel.isEmpty {
            #expect(provider.accepts(model: provider.defaultModel))
        }
    }

    @Test func onlyLocalServersSkipTheAPIKey() {
        #expect(LLMProvider.allCases.filter(\.isLocal) == [.ollama, .lmStudio])
    }
}

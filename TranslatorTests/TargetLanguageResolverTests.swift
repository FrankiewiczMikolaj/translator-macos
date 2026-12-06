import Testing
@testable import Translator

struct TargetLanguageResolverTests {
    private let resolver = TargetLanguageResolver(target: "pl", alternate: "en", translatesBothWays: true)

    @Test func translatesOtherLanguagesIntoTarget() {
        #expect(resolver.resolve(detected: "de") == "pl")
    }

    @Test func translatesTargetLanguageIntoAlternate() {
        #expect(resolver.resolve(detected: "pl") == "en")
    }

    @Test func usesTargetWhenDetectionFails() {
        #expect(resolver.resolve(detected: nil) == "pl")
    }

    @Test func usesTargetWhenTwoWayIsOff() {
        let oneWay = TargetLanguageResolver(target: "pl", alternate: "en", translatesBothWays: false)
        #expect(oneWay.resolve(detected: "pl") == "pl")
    }

    @Test func ignoresAlternateThatMatchesTarget() {
        let misconfigured = TargetLanguageResolver(target: "pt", alternate: "pt-BR", translatesBothWays: true)
        #expect(misconfigured.resolve(detected: "pt") == "pt")
    }
}

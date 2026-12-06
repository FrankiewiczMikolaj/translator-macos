import Testing
@testable import Translator

struct LanguageTests {
    @Test func catalogCodesAreUnique() {
        let codes = Language.all.map(\.code)
        #expect(Set(codes).count == codes.count)
    }

    @Test func catalogIsSortedByName() {
        let names = Language.all.map(\.name)
        #expect(names == names.sorted())
    }

    @Test(arguments: [("pl", "Polish"), ("zh-Hans", "Chinese (Simplified)"), ("en", "English")])
    func nameForKnownCode(code: String, name: String) {
        #expect(Language.name(for: code) == name)
    }

    @Test func nameForUnknownCodeFallsBackToSystemName() {
        #expect(Language.name(for: "haw") == "Hawaiian")
    }

    @Test func sameLanguageIgnoresRegion() {
        #expect(Language.isSame("pt", "pt-BR"))
        #expect(!Language.isSame("en", "pl"))
    }

    @Test func chineseScriptsAreDistinct() {
        #expect(!Language.isSame("zh-Hans", "zh-Hant"))
    }

    @Test(arguments: [("no", "nb"), ("nn", "nb"), ("pt-BR", "pt"), ("pl", "pl")])
    func normalizesToCatalogCodes(raw: String, expected: String) {
        #expect(Language.normalize(raw) == expected)
    }

    @Test func detectsLanguage() {
        #expect(Language.detect(in: "Czy mógłbyś przesłać mi raport do piątku?") == "pl")
        #expect(Language.detect(in: "") == nil)
    }

    @Test func searchRanksPrefixBeforeWordBeforeSubstring() throws {
        let english = try #require(Language.all.first { $0.code == "en" })
        let chinese = try #require(Language.all.first { $0.code == "zh-Hant" })

        #expect(english.searchRank(for: "eng") == 0)
        #expect(english.searchRank(for: "EN") == 0)
        #expect(chinese.searchRank(for: "trad") == 1)
        #expect(english.searchRank(for: "glis") == 2)
        #expect(english.searchRank(for: "xyz") == nil)
        #expect(english.searchRank(for: "  ") == 0)
    }

    @Test func searchMatchesNativeNames() throws {
        let german = try #require(Language.all.first { $0.code == "de" })
        #expect(german.searchRank(for: "deutsch") == 0)
    }
}

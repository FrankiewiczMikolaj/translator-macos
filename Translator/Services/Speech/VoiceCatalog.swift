import AVFoundation

/// Chooses system voices for languages.
enum VoiceCatalog {
    /// Speech voices use region codes where the catalog uses script codes.
    private static let voiceLanguageOverrides: [Language.Code: String] = ["zh-Hans": "zh-CN", "zh-Hant": "zh-TW"]

    /// The highest-quality installed voice (Premium, then Enhanced, then Default), preferring the
    /// system's default region for that language.
    static func bestVoice(for code: Language.Code) -> AVSpeechSynthesisVoice? {
        let voiceCode = voiceLanguageOverrides[code] ?? code
        let baseCode = Language.baseCode(of: voiceCode)
        let systemDefault = AVSpeechSynthesisVoice(language: voiceCode)?.language

        let candidates = AVSpeechSynthesisVoice.speechVoices().filter { voice in
            guard !voice.voiceTraits.contains(.isNoveltyVoice) else { return false }
            if voiceCode.contains("-") { return voice.language == voiceCode }
            let voiceBase = Language.baseCode(of: voice.language)
            return voiceBase == baseCode || (baseCode == "nb" && voiceBase == "no")
        }
        let best = candidates.max { lhs, rhs in
            if lhs.quality != rhs.quality { return lhs.quality.rawValue < rhs.quality.rawValue }
            return lhs.language != systemDefault && rhs.language == systemDefault
        }
        return best ?? AVSpeechSynthesisVoice(language: voiceCode)
    }
}

/// Short sentences for voice previews. Languages without one read their own name.
enum VoiceSample {
    private static let sentences: [Language.Code: String] = [
        "en": "Hello! This is how translations will sound.",
        "pl": "Cześć! Tak będą brzmiały tłumaczenia.",
        "de": "Hallo! So werden Übersetzungen klingen.",
        "es": "¡Hola! Así sonarán las traducciones.",
        "fr": "Bonjour ! Voici comment les traductions sonneront.",
        "it": "Ciao! Ecco come suoneranno le traduzioni.",
        "pt": "Olá! É assim que as traduções vão soar.",
        "nl": "Hallo! Zo klinken vertalingen.",
        "uk": "Привіт! Ось як звучатимуть переклади.",
        "cs": "Ahoj! Takhle budou znít překlady.",
        "sv": "Hej! Så här kommer översättningarna att låta.",
        "ja": "こんにちは。翻訳はこのように聞こえます。",
        "ko": "안녕하세요! 번역은 이렇게 들립니다.",
        "zh-Hans": "你好！翻译听起来会是这样。",
    ]

    static func text(for code: Language.Code) -> String {
        if let sentence = sentences[code] { return sentence }
        let language = Language.all.first { $0.code == code }
        return language?.nativeName ?? language?.name ?? "Hello!"
    }
}

<div align="center">

<img src="docs/images/icon.png" alt="Translator app icon" width="128" height="128">

# Translator

**Translate selected text in any Mac app with one keyboard shortcut.**

A native menu-bar app for macOS. Select text, press <kbd>⌥</kbd><kbd>⌘</kbd><kbd>T</kbd>, and a floating panel shows the translation, ready to copy, paste back, or read aloud.

![macOS 26+](https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![SwiftUI + AppKit](https://img.shields.io/badge/UI-SwiftUI%20%2B%20AppKit-0A84FF)
![No dependencies](https://img.shields.io/badge/dependencies-none-34C759)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

<img src="docs/images/social-preview.jpg" alt="Translator: the panel translating an English sentence into Polish" width="100%">

</div>

## Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Translation engines](#translation-engines)
- [Privacy](#privacy)
- [Architecture](#architecture)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## Features

- **Works in every app.** The selected text is read through the Accessibility API, with a clipboard fallback for apps that don't expose it. Nothing selected? The panel opens empty, ready for typing.
- **Two-way translation with one shortcut.** Text already in your target language goes to your alternate language instead, so Polish → English and English → Polish use the same keys.
- **Two engines, switchable from the panel:**
  - **On-device** with Apple Translation: free, offline, and private.
  - **AI provider** through OpenRouter, OpenAI, or any OpenAI-compatible API, including local servers such as Ollama and LM Studio. Results stream in as they're generated.
- **Paste back in place.** Replace the selection in the app you came from with a single keystroke.
- **Read aloud** with the best system voice installed for each language, highlighting each word as it's spoken.
- **Searchable language list** with about 95 languages. Type English or native names, such as "deutsch".
- **Lightweight.** Native Swift, no third-party dependencies, 0% CPU while idle.

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/images/panel-two-way.png" alt="Two-way translation: Polish text translated into English"></td>
    <td width="50%"><img src="docs/images/panel-language-picker.png" alt="Searchable language picker in the panel"></td>
  </tr>
  <tr>
    <td align="center"><sub>Two-way translation: text already in the target language goes to the alternate one</sub></td>
    <td align="center"><sub>Searchable language picker, fully keyboard-driven</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/settings-ai-provider.png" alt="Translation settings with an AI provider selected"></td>
    <td><img src="docs/images/settings-translation.png" alt="Translation settings with on-device translation selected"></td>
  </tr>
  <tr>
    <td align="center"><sub>AI provider: OpenRouter, OpenAI, local servers, or a custom endpoint</sub></td>
    <td align="center"><sub>On-device translation with downloadable language packs</sub></td>
  </tr>
  <tr>
    <td><img src="docs/images/settings-general.png" alt="General settings"></td>
    <td><img src="docs/images/settings-languages.png" alt="Language settings"></td>
  </tr>
  <tr>
    <td align="center"><sub>Configurable shortcut, launch at login, and permissions</sub></td>
    <td align="center"><sub>Default languages and two-way translation</sub></td>
  </tr>
  <tr>
    <td colspan="2" align="center"><img src="docs/images/settings-speech.png" alt="Speech settings" width="50%"></td>
  </tr>
  <tr>
    <td colspan="2" align="center"><sub>Speaking rate and voice previews</sub></td>
  </tr>
</table>

## Requirements

- macOS 26 or later
- Xcode 26 or later, to build from source
- For the AI engine: an API key from OpenRouter or another OpenAI-compatible provider, or a local server such as [Ollama](https://ollama.com) or [LM Studio](https://lmstudio.ai)

## Installation

Translator is built from source.

```bash
git clone https://github.com/FrankiewiczMikolaj/translator-macos.git
cd translator-macos
scripts/build.sh --run
```

Or open `Translator.xcodeproj` in Xcode and press <kbd>⌘</kbd><kbd>R</kbd>.

The app lives in the menu bar (look for the speech-bubble icon) and has no Dock icon.

### Code signing

The project uses automatic signing. In **Translator target → Signing & Capabilities**, select your own development team; a free Apple ID works (add it in **Xcode → Settings → Accounts**).

Use a real signing identity rather than ad-hoc signing: macOS ties the Accessibility permission and Keychain access to the app's signature, so an ad-hoc build asks for them again after every rebuild.

### First launch

1. **Allow Accessibility access** when prompted, in **System Settings → Privacy & Security → Accessibility**. Translator needs it to read the selected text and to paste translations back.
2. **Choose an engine** in **Settings → Translation**:
   - **On-Device:** if your language pair shows **Download…**, click it once.
   - **AI Provider:** pick a service, paste your API key, press <kbd>↩</kbd> to save it, then click **Run Test**.

## Usage

| Action | Shortcut |
| --- | --- |
| Open or close the translator | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>T</kbd> (configurable) |
| Copy the translation and close | <kbd>⌘</kbd><kbd>↩</kbd> |
| Paste the translation into the previous app | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>↩</kbd> |
| Swap languages | <kbd>⌘</kbd><kbd>S</kbd> |
| Read the translation aloud | <kbd>⌥</kbd><kbd>⌘</kbd><kbd>P</kbd> |
| Open Settings | <kbd>⌘</kbd><kbd>,</kbd> |
| Close the panel | <kbd>Esc</kbd> |

In the language list, type to filter, use <kbd>↑</kbd> <kbd>↓</kbd> to move, <kbd>↩</kbd> to choose, and <kbd>Esc</kbd> to close it.

Settings has five pages: **General** (shortcut, startup, permissions), **Languages** (defaults and two-way translation), **Translation** (engine and provider), **Speech** (rate and voices), and **About**.

## Translation engines

| | On-device | AI provider |
| --- | --- | --- |
| Quality | Good, more literal | Best with context, idioms, and tone |
| Cost | Free | Pay per use with your own key, or free with a local model |
| Privacy | Text stays on your Mac | Text is sent to the provider you configure |
| Offline | Yes, after a one-time download | Only with a local server |
| Output | Whole result at once | Streams as it's generated |

Supported AI providers:

| Provider | Base URL | API key |
| --- | --- | --- |
| OpenRouter (default) | `https://openrouter.ai/api/v1` | Required |
| OpenAI | `https://api.openai.com/v1` | Required |
| Ollama | `http://localhost:11434/v1` | Not needed |
| LM Studio | `http://localhost:1234/v1` | Not needed |
| Custom | Any OpenAI-compatible endpoint | Optional |

Each provider remembers its own model. Use the button in the **Model** field to browse the provider's model list.

> [!TIP]
> For natural-sounding speech, download an Enhanced or Premium voice in **System Settings → Accessibility → Spoken Content → System Voice → Manage Voices**. Translator picks the best installed voice automatically.

## Privacy

- **On-device translation** never sends text off your Mac.
- **AI providers** receive only the text you translate, and only the provider you configure.
- The API key is stored in the macOS **Keychain**. Preferences are stored in `UserDefaults`.
- Selected text is read only when you press the shortcut. If the clipboard is used to read it, its previous contents are restored.
- There are no analytics, no telemetry, and no network requests other than translations.

## Architecture

```
Translator/
├── App/                    Entry point, composition root, menu bar item, migrations
├── Core/                   UI-independent logic
│   ├── Errors/             User-facing error messages
│   ├── Extensions/         Small Foundation and AppKit helpers
│   ├── Language/           Language catalog, detection, two-way target resolution
│   ├── Logging/            os.Logger categories
│   ├── Models/             HotKey, LLMProvider, TranslationEngineKind
│   └── Preferences/        UserDefaults keys, defaults, and typed accessors
├── Services/               System and network integrations
│   ├── Keychain/           API key storage
│   ├── Speech/             Text-to-speech and voice selection
│   ├── System/             Global hot key, selection reading, synthetic keys, permissions
│   └── Translation/        TranslationEngine protocol
│       ├── Apple/          On-device engine (Translation framework)
│       └── LLM/            OpenAI-compatible engine, API types, prompt
├── Features/               User interface, one folder per window
│   ├── Panel/              Floating translator panel
│   └── Settings/           Settings window, its pages, and shared components
├── Debug/                  Debug-only launch options and SwiftUI previews
└── Resources/              Info.plist, asset catalog with the app icon
TranslatorTests/            Unit tests (Swift Testing)
scripts/
├── build.sh                Command-line build and test
└── render-app-icon.swift   Renders the app icon artwork
```

Dependencies point one way: `Features` → `Services` → `Core`.

- **`AppDelegate`** is the composition root. It creates `PanelController`, `SettingsWindowController`, and `StatusItemController` and connects them.
- **`PanelController`** owns a non-activating `NSPanel`: it takes keyboard input while the app you came from stays frontmost, which keeps "Paste to App" reliable. Key presses map to a `PanelCommand`.
- **`TranslatorModel`** holds the panel's state. It detects the source language, resolves the target with `TargetLanguageResolver`, and runs a `TranslationEngine`.
- **`TranslationEngine`** is a protocol returning an `AsyncThrowingStream<String, Error>`. Engines receive their configuration when they're created and don't read global state. Adding a provider means adding one type.
- **`GlobalHotKey`** uses the Carbon hot key API, so the app sleeps until the shortcut is pressed and needs no permission for it.

The project builds in the Swift 6 language mode with strict concurrency checking.

## Development

### Build and test

```bash
scripts/build.sh            # Release build to build/Translator.app
scripts/build.sh --debug    # Debug build, with the launch options below
scripts/build.sh --run      # Build and launch
scripts/build.sh --test     # Run the unit tests
```

In Xcode, <kbd>⌘</kbd><kbd>U</kbd> runs the tests. They cover language search and detection, two-way target resolution, provider presets, the streaming response parser, request validation, shortcut recording, and the panel's key commands.

### Previews

Open `Translator/Debug/Previews/PanelPreviews.swift` and show the canvas (<kbd>⌥</kbd><kbd>⌘</kbd><kbd>↩</kbd>) to see every panel state: empty, translating, result, long text, language picker, and error.

### Debug launch options

Debug builds accept these arguments (in Xcode: **Product → Scheme → Edit Scheme → Run → Arguments**):

| Argument | Effect |
| --- | --- |
| `--demo "text"` | Opens the panel with the given text instead of the selection. |
| `--picker source\|target` | With `--demo`, also opens that language list. |
| `--settings tab` | Opens Settings at `general`, `languages`, `translation`, `speech`, or `about`. |
| `--appearance light\|dark` | Overrides the system appearance. |
| `--snapshot path.png` | Saves an image of the open panel or Settings window after three seconds, then quits. |

The screenshots in this README are generated with these options.

### Logging

Errors are logged with `os.Logger` under the subsystem `dev.frankiewicz.Translator`. Filter by it in Console.app.

## Troubleshooting

**The shortcut opens an empty panel even with text selected.**
Accessibility access is missing or stale. In **System Settings → Privacy & Security → Accessibility**, remove Translator and add it again, or reset it from Terminal:

```bash
tccutil reset Accessibility dev.frankiewicz.Translator
```

**The shortcut doesn't respond.**
Another app may already use it. Choose a different one in **Settings → General**.

**"Unable to build chain to self-signed root" when signing.**
Apple's intermediate certificate is missing. Download [Apple Worldwide Developer Relations – G3](https://www.apple.com/certificateauthority/AppleWWDRCAG3.cer), open it, and add it to the **login** keychain.

**The menu-bar icon is missing.**
On Macs with a notch, icons can be hidden behind it when the menu bar is full. Switch to an app with a short menu, such as Finder, or use a menu-bar organizer.

## License

Translator is released under the [MIT License](LICENSE).

import SwiftUI

/// A pop-up menu of all languages, optionally starting with automatic detection.
struct LanguageMenuPicker: View {
    @Binding var selection: Language.Code
    var includesAutoDetect = false

    var body: some View {
        Picker("Language", selection: $selection) {
            if includesAutoDetect {
                Text("Detect Automatically").tag(Language.autoDetect)
                Divider()
            }
            ForEach(Language.all) { Text($0.name).tag($0.code) }
        }
        .labelsHidden()
        .pickerStyle(.menu)
        .fixedSize()
    }
}

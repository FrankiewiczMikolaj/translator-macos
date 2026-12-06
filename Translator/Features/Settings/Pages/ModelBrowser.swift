import SwiftUI

/// Searchable list of the provider's models, shown in a popover.
struct ModelBrowser: View {
    @Binding var selection: String
    @Binding var isPresented: Bool
    @EnvironmentObject private var settings: SettingsModel
    @State private var query = ""

    private var results: [String] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return settings.availableModels }
        return settings.availableModels.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search", text: $query)
                    .textFieldStyle(.plain)
            }
            .font(.system(size: 13))
            .padding(10)

            Divider()

            Group {
                if settings.isLoadingModels {
                    ProgressView("Loading models…").controlSize(.small)
                } else if let error = settings.modelsError {
                    StatusLabel(text: error, isError: true).padding()
                } else if results.isEmpty {
                    Text("No Results").foregroundStyle(.secondary)
                } else {
                    modelList
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider()

            Text("\(settings.availableModels.count) models from \(Preferences.llmProvider.title)")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .padding(8)
        }
        .frame(width: 380, height: 420)
        .onAppear {
            if settings.availableModels.isEmpty { settings.loadModels() }
        }
    }

    private var modelList: some View {
        ScrollViewReader { proxy in
            List(results, id: \.self) { id in
                Button {
                    selection = id
                    isPresented = false
                } label: {
                    HStack {
                        Text(id).font(.system(size: 12)).lineLimit(1)
                        Spacer()
                        if id == selection {
                            Image(systemName: "checkmark").foregroundStyle(Color.accentColor)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .id(id)
            }
            .listStyle(.plain)
            .onAppear { proxy.scrollTo(selection, anchor: .center) }
        }
    }
}

import SwiftUI

/// Searchable language list. It's drawn inside the panel rather than in a popover window,
/// so the panel keeps keyboard focus and doesn't close.
///
/// Type to filter, ↑ and ↓ to move, ↩ to choose. Esc closes it (handled by `PanelController`).
struct LanguagePickerDropdown: View {
    static let width: CGFloat = 260
    private static let rowHeight: CGFloat = 28
    private static let maxListHeight: CGFloat = 280

    let selection: Language.Code
    let allowsAutoDetect: Bool
    let onSelect: (Language.Code) -> Void

    @State private var query = ""
    @State private var highlighted: Language.Code?
    /// Set only by keyboard navigation, so hovering never scrolls the list.
    @State private var keyboardTarget: Language.Code?
    @FocusState private var isSearchFocused: Bool

    private var candidates: [Language] {
        guard allowsAutoDetect else { return Language.all }
        return [Language(code: Language.autoDetect, name: "Detect language")] + Language.all
    }

    /// Matching languages, best matches first.
    private var results: [Language] {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return candidates }

        var ranked: [(language: Language, rank: Int)] = []
        for language in candidates {
            if let rank = language.searchRank(for: query) {
                ranked.append((language, rank))
            }
        }
        ranked.sort { lhs, rhs in
            lhs.rank != rhs.rank ? lhs.rank < rhs.rank : lhs.language.name < rhs.language.name
        }
        return ranked.map(\.language)
    }

    var body: some View {
        VStack(spacing: 0) {
            searchField
            Rectangle().fill(PanelTheme.hairline).frame(height: 0.5)
            if results.isEmpty {
                Text("No matching languages")
                    .font(.system(size: 13))
                    .foregroundStyle(PanelTheme.tertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
            } else {
                list
            }
        }
        .frame(width: Self.width)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(PanelTheme.dropdownFill))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(PanelTheme.border, lineWidth: 0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: .black.opacity(0.35), radius: 18, y: 8)
        .onAppear {
            highlighted = selection
            isSearchFocused = true
        }
        .onChange(of: query) {
            highlighted = results.first?.code
            keyboardTarget = highlighted
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(PanelTheme.tertiary)
            TextField("Search…", text: $query)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .foregroundStyle(PanelTheme.primary)
                .focused($isSearchFocused)
                .onSubmit(chooseHighlighted)
                .onKeyPress(.downArrow) { moveHighlight(by: 1); return .handled }
                .onKeyPress(.upArrow) { moveHighlight(by: -1); return .handled }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private var list: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 1) {
                    ForEach(results) { language in
                        row(for: language).id(language.code)
                    }
                }
                .padding(5)
            }
            .scrollIndicators(.never)
            .frame(height: min(Self.maxListHeight, CGFloat(results.count) * (Self.rowHeight + 1) + 10))
            .onAppear { proxy.scrollTo(selection, anchor: .center) }
            .onChange(of: keyboardTarget) { _, target in
                if let target { proxy.scrollTo(target) }
            }
        }
    }

    private func row(for language: Language) -> some View {
        HStack {
            Text(language.name).font(.system(size: 13))
            Spacer()
            if language.code == selection {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .semibold))
            }
        }
        .foregroundStyle(PanelTheme.primary.opacity(0.92))
        .padding(.horizontal, 10)
        .frame(height: Self.rowHeight)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(language.code == highlighted ? PanelTheme.selection : .clear)
        )
        .contentShape(Rectangle())
        .onHover { if $0 { highlighted = language.code } }
        .onTapGesture { onSelect(language.code) }
    }

    private func moveHighlight(by offset: Int) {
        let codes = results.map(\.code)
        guard !codes.isEmpty else { return }
        let current = highlighted.flatMap { codes.firstIndex(of: $0) } ?? (offset > 0 ? -1 : codes.count)
        let next = codes[min(max(current + offset, 0), codes.count - 1)]
        highlighted = next
        keyboardTarget = next
    }

    private func chooseHighlighted() {
        if let highlighted, results.contains(where: { $0.code == highlighted }) {
            onSelect(highlighted)
        }
    }
}

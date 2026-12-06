import SwiftUI

/// Which tab is selected. Shared by the window controller and its SwiftUI content.
@MainActor
final class SettingsNavigation: ObservableObject {
    @Published var selectedTab: SettingsTab = .general
}

/// Sidebar on the left, the selected page on the right.
struct SettingsRootView: View {
    @ObservedObject var navigation: SettingsNavigation

    var body: some View {
        HStack(spacing: 0) {
            SettingsSidebar(selection: $navigation.selectedTab)
                .frame(width: SettingsMetrics.sidebarWidth)

            Rectangle()
                .fill(Color(nsColor: .separatorColor))
                .frame(width: 1)

            SettingsDetail(tab: navigation.selectedTab)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea() // the sidebar and page title run up into the transparent title bar
    }
}

/// The page title, level with the window buttons, and the page below it in a scroll view.
private struct SettingsDetail: View {
    let tab: SettingsTab

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(tab.title)
                .font(.system(size: 15, weight: .semibold))
                .padding(.horizontal, SettingsMetrics.pagePadding.leading + 4)
                .frame(maxWidth: .infinity, minHeight: SettingsMetrics.headerHeight, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            // A new scroll view per page, so every page starts scrolled to the top.
            ScrollView(.vertical) {
                tab.content
            }
            .scrollIndicators(.automatic)
            .scrollBounceBehavior(.basedOnSize)
            .id(tab)
            .transition(.asymmetric(insertion: .opacity, removal: .identity))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

/// The list of pages. ⌘1–⌘5 switch pages.
private struct SettingsSidebar: View {
    @Binding var selection: SettingsTab

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(SettingsTab.allCases.filter { !$0.isPinnedToBottom }) { item($0) }
            Spacer(minLength: 0)
            ForEach(SettingsTab.allCases.filter(\.isPinnedToBottom)) { item($0) }
        }
        .padding(.horizontal, 10)
        .padding(.top, SettingsMetrics.headerHeight + 2) // below the window buttons
        .padding(.bottom, 12)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(SidebarBackground())
    }

    private func item(_ tab: SettingsTab) -> some View {
        let index = SettingsTab.allCases.firstIndex(of: tab) ?? 0
        return SettingsSidebarItem(tab: tab, isSelected: tab == selection) {
            withAnimation(.easeOut(duration: 0.15)) { selection = tab }
        }
        .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
    }
}

private struct SettingsSidebarItem: View {
    let tab: SettingsTab
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: tab.symbolName)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(tab.tint.gradient)
                    )
                    .shadow(color: .black.opacity(0.12), radius: 0.5, y: 0.5)
                Text(tab.title)
                    .font(.system(size: 13))
                    .foregroundStyle(.primary)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 7)
            .frame(height: 30)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Color.primary.opacity(isSelected ? 0.1 : (isHovering ? 0.05 : 0)))
            )
            .contentShape(RoundedRectangle(cornerRadius: 7))
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.1), value: isHovering)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// The translucent sidebar material used by Mac apps.
private struct SidebarBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .sidebar
        view.blendingMode = .behindWindow
        view.state = .followsWindowActiveState
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

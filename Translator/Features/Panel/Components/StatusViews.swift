import SwiftUI

/// Small informational pill, e.g. "Already in Polish, so → English".
struct NoteBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundStyle(PanelTheme.secondary)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(PanelTheme.hover))
    }
}

/// Pulsing placeholder lines while a translation is on its way.
struct LoadingLines: View {
    private static let lineWidths: [CGFloat] = [0.92, 0.74, 0.48]

    var body: some View {
        TimelineView(.animation) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(Self.lineWidths.enumerated()), id: \.offset) { index, width in
                    let phase = (sin(time * 3.2 - Double(index) * 0.6) + 1) / 2
                    GeometryReader { geometry in
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color.white.opacity(0.07 + 0.08 * phase))
                            .frame(width: geometry.size.width * width)
                    }
                    .frame(height: 16)
                }
            }
            .padding(.top, 6)
        }
        .accessibilityLabel("Translating")
    }
}

/// Error message with ways to recover.
struct ErrorCard: View {
    let message: String
    let retry: () -> Void
    let openSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(PanelTheme.warning)
                Text(message)
                    .font(.system(size: 14))
                    .foregroundStyle(PanelTheme.primary.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            HStack(spacing: 8) {
                PillButton(title: "Try again", action: retry)
                PillButton(title: "Open Settings", action: openSettings)
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.07)))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(PanelTheme.hairline, lineWidth: 0.5))
    }
}

import SwiftUI

struct StatusBadge: View {
    enum Style {
        case glassOverlay
        case compact
    }

    @Environment(\.oshiPalette) private var palette
    let status: LiveStatus
    var style: Style = .glassOverlay

    private var accent: Color {
        switch status {
        case .planned: palette.primary
        case .attended: ThemeSystem.successColor
        case .cancelled: .secondary
        }
    }

    var body: some View {
        HStack(spacing: style == .compact ? 4 : 5) {
            Circle()
                .fill(accent)
                .frame(width: style == .compact ? 5.5 : 6.5, height: style == .compact ? 5.5 : 6.5)

            Text(status.localizedName)
                .font(style == .compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
                .lineLimit(1)
        }
        .foregroundStyle(style == .glassOverlay ? .white : (status == .cancelled ? .secondary : .primary))
        .padding(.horizontal, style == .compact ? 8 : 11)
        .padding(.vertical, style == .compact ? 4 : 6)
        .frame(minHeight: style == .compact ? nil : 28)
        .modifier(StatusBadgeBackground(accent: accent, style: style, palette: palette))
        .accessibilityElement(children: .combine)
    }
}

private struct StatusBadgeBackground: ViewModifier {
    let accent: Color
    let style: StatusBadge.Style
    let palette: ThemePalette

    @ViewBuilder
    func body(content: Content) -> some View {
        switch style {
        case .glassOverlay:
            content
                .glassEffect(.regular.tint(.black.opacity(0.32)), in: .capsule)
        case .compact:
            content
                .background(palette.surfaceSubtle, in: .capsule)
                .overlay {
                    Capsule()
                        .stroke(palette.hairline, lineWidth: 0.75)
                }
        }
    }
}

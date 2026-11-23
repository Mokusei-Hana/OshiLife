import SwiftUI

struct VenueTag: View {
    enum Style {
        case surface
        case glass
    }

    @Environment(\.oshiPalette) private var palette
    let venue: String
    var style: Style = .surface

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "mappin")
                .font(.caption2.weight(.bold))
                .foregroundStyle(style == .glass ? .white.opacity(0.85) : ThemeSystem.locationColor)
            Text(venue)
                .font(.caption.weight(.medium))
                .foregroundStyle(style == .glass ? .white.opacity(0.95) : .secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, style == .glass ? 9 : 8)
        .padding(.vertical, 4)
        .modifier(VenueTagBackground(style: style, palette: palette))
    }
}

private struct VenueTagBackground: ViewModifier {
    let style: VenueTag.Style
    let palette: ThemePalette

    @ViewBuilder
    func body(content: Content) -> some View {
        switch style {
        case .surface:
            content
                .background(palette.surfaceSubtle, in: .capsule)
        case .glass:
            content
                .glassEffect(.regular.tint(.black.opacity(0.28)), in: .capsule)
        }
    }
}

import SwiftUI

struct VenueTag: View {
    enum Style {
        case surface
        case glass
    }

    let venue: String
    var style: Style = .surface

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "mappin.and.ellipse")
                .font(.caption.weight(.semibold))
                .foregroundStyle(ThemeSystem.locationColor)
            Text(venue)
                .font(.caption.weight(.medium))
                .foregroundStyle(style == .glass ? .white : .primary)
                .lineLimit(1)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .modifier(VenueTagBackground(style: style))
    }
}

private struct VenueTagBackground: ViewModifier {
    let style: VenueTag.Style

    @ViewBuilder
    func body(content: Content) -> some View {
        switch style {
        case .surface:
            content
                .background(
                    ThemeSystem.locationColor.opacity(0.11),
                    in: .capsule
                )
                .overlay {
                    Capsule()
                        .stroke(ThemeSystem.locationColor.opacity(0.22), lineWidth: 0.75)
                }
        case .glass:
            content
                .glassEffect(.regular.tint(.black.opacity(0.22)), in: .capsule)
        }
    }
}

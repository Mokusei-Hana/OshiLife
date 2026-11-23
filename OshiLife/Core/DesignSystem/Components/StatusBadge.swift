import SwiftUI

struct StatusBadge: View {
    enum Style {
        case glassOverlay
        case compact
    }

    let status: LiveStatus
    var style: Style = .glassOverlay

    var body: some View {
        HStack(spacing: style == .compact ? 4 : 6) {
            if status == .planned {
                Circle()
                    .fill(status.tint)
                    .frame(width: style == .compact ? 6 : 7, height: style == .compact ? 6 : 7)
                    .shadow(color: status.tint.opacity(0.7), radius: 3)
            } else {
                Image(systemName: status.systemImage)
                    .font(style == .compact ? .caption2.weight(.bold) : .caption.weight(.semibold))
            }

            Text(status.localizedName)
                .font(style == .compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
                .lineLimit(1)
        }
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, style == .compact ? 8 : 11)
        .padding(.vertical, style == .compact ? 4 : 6)
        .modifier(StatusBadgeBackground(status: status, style: style))
        .accessibilityElement(children: .combine)
    }

    private var foregroundColor: Color {
        switch style {
        case .glassOverlay:
            status == .cancelled ? .secondary : status.tint
        case .compact:
            status == .cancelled ? .secondary : status.tint
        }
    }
}

private struct StatusBadgeBackground: ViewModifier {
    let status: LiveStatus
    let style: StatusBadge.Style

    @ViewBuilder
    func body(content: Content) -> some View {
        switch style {
        case .glassOverlay:
            content
                .glassEffect(.regular.tint(status.tint.opacity(0.18)), in: .capsule)
        case .compact:
            content
                .background(status.tint.opacity(0.14), in: .capsule)
                .overlay {
                    Capsule()
                        .stroke(status.tint.opacity(0.28), lineWidth: 0.75)
                }
        }
    }
}

import SwiftUI

struct CarouselPageIndicator: View {
    @Environment(\.oshiPalette) private var palette
    let numberOfPages: Int
    let currentPage: Int

    var body: some View {
        if numberOfPages > 1 {
            HStack(spacing: 6) {
                ForEach(0..<numberOfPages, id: \.self) { index in
                    let isActive = index == currentPage
                    Capsule()
                        .fill(
                            isActive
                                ? AnyShapeStyle(palette.accentGradient)
                                : AnyShapeStyle(Color.primary.opacity(0.22))
                        )
                        .frame(width: isActive ? 22 : 7, height: 7)
                        .animation(DesignMotion.bouncy, value: currentPage)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .glassEffect(.regular, in: .capsule)
            .accessibilityHidden(true)
        }
    }
}

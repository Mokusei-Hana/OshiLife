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
                        .fill(isActive ? palette.primary : Color.primary.opacity(0.16))
                        .frame(width: isActive ? 22 : 6, height: 6)
                        .animation(DesignMotion.snappy, value: currentPage)
                }
            }
            .padding(.vertical, 4)
            .accessibilityHidden(true)
        }
    }
}

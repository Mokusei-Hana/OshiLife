import SwiftUI

struct CoverImageView: View {
    @Environment(\.oshiPalette) private var palette
    let relativePath: String?
    let imageStore: ImageStore
    var height: CGFloat = 240
    var aspectRatio: CGFloat? = nil
    var showsBottomScrim: Bool = false

    @State private var image: UIImage?

    var body: some View {
        coverContent
            .frame(maxWidth: .infinity)
            .modifier(CoverImageSize(height: height, aspectRatio: aspectRatio))
            .overlay(alignment: .bottom) {
                if showsBottomScrim {
                    LinearGradient(
                        colors: [
                            .clear,
                            .black.opacity(0.22),
                            .black.opacity(0.76)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(maxHeight: .infinity)
                    .allowsHitTesting(false)
                }
            }
            .clipped()
            .task(id: relativePath) {
                let loaded = imageStore.image(at: relativePath)
                withAnimation(DesignMotion.quick) {
                    image = loaded
                }
            }
            .accessibilityLabel(relativePath == nil ? Text("cover.placeholder") : Text("cover.image"))
    }

    private var coverContent: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .transition(.opacity)
            } else {
                // Modern Japanese graphic poster placeholder (clean geometric grid + minimal typography mark)
                ZStack {
                    LinearGradient(
                        colors: palette.colorScheme == .dark
                            ? [Color(red: 0.11, green: 0.11, blue: 0.14), Color(red: 0.07, green: 0.07, blue: 0.09)]
                            : [Color(red: 0.14, green: 0.14, blue: 0.17), Color(red: 0.08, green: 0.08, blue: 0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Crisp editorial accent band
                    Rectangle()
                        .fill(palette.primary.opacity(0.22))
                        .frame(width: 140)
                        .rotationEffect(.degrees(-24))
                        .offset(x: 68, y: -32)

                    VStack(spacing: 6) {
                        Image(systemName: "ticket")
                            .font(.system(size: 28, weight: .light))
                            .foregroundStyle(.white.opacity(0.82))
                        Text("LIVE PASS")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(2.4)
                            .foregroundStyle(.white.opacity(0.45))
                    }
                    .accessibilityHidden(true)
                }
            }
        }
    }
}

private struct CoverImageSize: ViewModifier {
    let height: CGFloat
    let aspectRatio: CGFloat?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let aspectRatio {
            content.aspectRatio(aspectRatio, contentMode: .fill)
        } else {
            content.frame(height: height)
        }
    }
}

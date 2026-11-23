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
        Color.clear
            .frame(maxWidth: .infinity)
            .modifier(CoverImageSize(height: height, aspectRatio: aspectRatio))
            .overlay {
                coverContent
            }
            .overlay(alignment: .bottom) {
                if showsBottomScrim {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.0),
                            .init(color: .clear, location: 0.56),
                            .init(color: .black.opacity(0.18), location: 0.78),
                            .init(color: .black.opacity(0.54), location: 1.0)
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
                // Soft Japanese Sakura-accented poster gradient placeholder
                ZStack {
                    LinearGradient(
                        colors: palette.colorScheme == .dark
                            ? [
                                palette.primary.opacity(0.68),
                                palette.primary.opacity(0.36),
                                Color(red: 0.16, green: 0.12, blue: 0.16)
                            ]
                            : [
                                palette.primary.opacity(0.76),
                                palette.primary.opacity(0.52),
                                palette.primary.opacity(0.26)
                            ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Subtle atmospheric light bloom
                    RadialGradient(
                        colors: [
                            Color.white.opacity(palette.colorScheme == .dark ? 0.14 : 0.28),
                            Color.clear
                        ],
                        center: .topTrailing,
                        startRadius: 10,
                        endRadius: 220
                    )

                    VStack(spacing: 6) {
                        Image(systemName: "ticket")
                            .font(.system(size: 26, weight: .light))
                            .foregroundStyle(.white.opacity(0.84))
                        Text("LIVE PASS")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(2.4)
                            .foregroundStyle(.white.opacity(0.60))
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
            content.aspectRatio(aspectRatio, contentMode: .fit)
        } else {
            content.frame(height: height)
        }
    }
}

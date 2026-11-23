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
                            .black.opacity(0.18),
                            .black.opacity(0.62)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 120)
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
                ZStack {
                    LinearGradient(
                        colors: [
                            palette.primary.opacity(palette.colorScheme == .dark ? 0.55 : 0.72),
                            palette.secondaryGlow.opacity(palette.colorScheme == .dark ? 0.42 : 0.55),
                            palette.colorScheme == .dark
                                ? Color(red: 0.12, green: 0.11, blue: 0.22)
                                : Color(red: 0.24, green: 0.20, blue: 0.36).opacity(0.75)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Subtle penlight spotlight beams
                    Circle()
                        .fill(Color.white.opacity(0.22))
                        .frame(width: 180, height: 180)
                        .blur(radius: 42)
                        .offset(x: -55, y: -45)

                    Circle()
                        .fill(palette.secondaryGlow.opacity(0.35))
                        .frame(width: 140, height: 140)
                        .blur(radius: 36)
                        .offset(x: 65, y: 55)

                    VStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 34, weight: .medium))
                            .foregroundStyle(.white.opacity(0.92))
                            .symbolRenderingMode(.hierarchical)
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

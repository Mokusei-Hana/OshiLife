import SwiftUI

// MARK: - Ambient Stage Canvas

/// Signature atmospheric background with subtle penlight-inspired radial glow
/// tuned for both Light and Dark themes.
struct OshiCanvasBackground: View {
    @Environment(\.oshiPalette) private var palette

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [palette.canvasTop, palette.canvasBottom],
                startPoint: .top,
                endPoint: .bottom
            )

            GeometryReader { proxy in
                let width = proxy.size.width
                ZStack {
                    Circle()
                        .fill(
                            palette.primary.opacity(
                                palette.colorScheme == .dark ? 0.22 : 0.13
                            )
                        )
                        .frame(width: width * 0.95, height: width * 0.95)
                        .blur(radius: 95)
                        .offset(x: -width * 0.28, y: -width * 0.34)

                    Circle()
                        .fill(
                            palette.secondaryGlow.opacity(
                                palette.colorScheme == .dark ? 0.16 : 0.09
                            )
                        )
                        .frame(width: width * 0.80, height: width * 0.80)
                        .blur(radius: 90)
                        .offset(x: width * 0.38, y: width * 0.14)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Layered Stage Surface Card

struct OshiSurfaceCard<Content: View>: View {
    @Environment(\.oshiPalette) private var palette
    var cornerRadius: CGFloat = DesignRadius.large
    var padding: CGFloat = DesignSpacing.lg
    var tinted: Bool = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(tinted ? palette.background : palette.surface)
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                tinted ? palette.border : palette.specularTop.opacity(palette.colorScheme == .dark ? 0.65 : 0.9),
                                palette.hairline
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: palette.cardShadow, radius: 14, y: 6)
    }
}

// MARK: - Section Header

struct OshiSectionHeader: View {
    @Environment(\.oshiPalette) private var palette
    let title: LocalizedStringKey
    let systemImage: String
    var count: Int? = nil

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.primary)
                .frame(width: 30, height: 30)
                .background(palette.background, in: Circle())
                .overlay {
                    Circle()
                        .stroke(palette.border.opacity(0.6), lineWidth: 0.75)
                }

            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(.primary)

            if let count {
                Text("\(count)")
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(palette.primary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(palette.background, in: .capsule)
            }

            Spacer(minLength: 0)
        }
    }
}

// MARK: - Ticket Perforation Divider

/// Collectible live-ticket perforated seam with side cutouts.
struct TicketPerforationDivider: View {
    @Environment(\.oshiPalette) private var palette
    var notchRadius: CGFloat = 9

    var body: some View {
        HStack(spacing: 0) {
            Circle()
                .fill(palette.canvasBottom)
                .frame(width: notchRadius * 2, height: notchRadius * 2)
                .offset(x: -notchRadius)

            GeometryReader { proxy in
                Path { path in
                    let y = proxy.size.height / 2
                    path.move(to: CGPoint(x: 4, y: y))
                    path.addLine(to: CGPoint(x: max(4, proxy.size.width - 4), y: y))
                }
                .stroke(
                    palette.border.opacity(0.55),
                    style: StrokeStyle(lineWidth: 1.25, lineCap: .round, dash: [5, 6])
                )
            }
            .frame(height: notchRadius * 2)

            Circle()
                .fill(palette.canvasBottom)
                .frame(width: notchRadius * 2, height: notchRadius * 2)
                .offset(x: notchRadius)
        }
        .frame(height: notchRadius * 2)
        .accessibilityHidden(true)
    }
}

// MARK: - Tactile Spring Press Button Style

struct OshiPressButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.975

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .brightness(configuration.isPressed ? -0.02 : 0)
            .animation(DesignMotion.snappy, value: configuration.isPressed)
    }
}

// MARK: - Date Stamp Badge

struct DateStampBadge: View {
    @Environment(\.oshiPalette) private var palette
    let date: Date
    var style: Style = .glass

    enum Style {
        case glass
        case surface
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(date, format: .dateTime.month(.abbreviated))
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .textCase(.uppercase)
                .foregroundStyle(style == .glass ? .white.opacity(0.88) : palette.primary)

            Text(date, format: .dateTime.day())
                .font(.system(size: 19, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(style == .glass ? .white : .primary)

            Text(date, format: .dateTime.weekday(.abbreviated))
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundStyle(style == .glass ? .white.opacity(0.76) : .secondary)
        }
        .frame(width: 48, height: 54)
        .modifier(DateStampBackground(style: style, palette: palette))
    }
}

private struct DateStampBackground: ViewModifier {
    let style: DateStampBadge.Style
    let palette: ThemePalette

    @ViewBuilder
    func body(content: Content) -> some View {
        switch style {
        case .glass:
            content
                .glassEffect(.regular.tint(.black.opacity(0.32)), in: .rect(cornerRadius: 14))
        case .surface:
            content
                .background(palette.background, in: .rect(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(palette.border.opacity(0.55), lineWidth: 0.75)
                }
        }
    }
}

// MARK: - Status Filter Glass Rail

struct StatusFilterRail: View {
    @Environment(\.oshiPalette) private var palette
    @Binding var selection: LiveListViewModel.StatusFilter
    var counts: [LiveListViewModel.StatusFilter: Int] = [:]
    @Namespace private var filterNamespace

    var body: some View {
        ScrollView(.horizontal) {
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(LiveListViewModel.StatusFilter.allCases) { item in
                        let isSelected = selection == item
                        Button {
                            withAnimation(DesignMotion.snappy) {
                                selection = item
                            }
                        } label: {
                            HStack(spacing: 6) {
                                if let status = item.status {
                                    Image(systemName: status.systemImage)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(isSelected ? palette.onAccent : status.tint)
                                } else {
                                    Image(systemName: "sparkles")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(isSelected ? palette.onAccent : palette.primary)
                                }

                                Text(item.title)
                                    .font(.subheadline.weight(isSelected ? .semibold : .medium))

                                if let count = counts[item], count > 0 {
                                    Text("\(count)")
                                        .font(.caption2.weight(.bold))
                                        .monospacedDigit()
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(
                                            isSelected
                                                ? palette.onAccent.opacity(0.22)
                                                : Color.primary.opacity(0.08),
                                            in: .capsule
                                        )
                                }
                            }
                            .foregroundStyle(isSelected ? palette.onAccent : .primary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(palette.accentGradient)
                                        .matchedGeometryEffect(id: "activeFilterPill", in: filterNamespace)
                                }
                            }
                            .glassEffect(
                                isSelected ? .clear : .regular,
                                in: .capsule
                            )
                            .contentShape(.capsule)
                        }
                        .buttonStyle(OshiPressButtonStyle(scale: 0.95))
                        .sensoryFeedback(.selection, trigger: selection)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 4)
            }
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - Form Card & Field Helpers

struct OshiFormSection<Content: View>: View {
    @Environment(\.oshiPalette) private var palette
    let title: LocalizedStringKey
    let systemImage: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(palette.primary)
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.secondary)
                    .textCase(.none)
            }
            .padding(.horizontal, 4)

            OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 16) {
                content()
            }
        }
    }
}

struct OshiFieldRow<Content: View>: View {
    @Environment(\.oshiPalette) private var palette
    let label: LocalizedStringKey
    let systemImage: String?
    @ViewBuilder let content: () -> Content

    init(
        _ label: LocalizedStringKey,
        systemImage: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.label = label
        self.systemImage = systemImage
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(palette.primary)
                }
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            content()
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    palette.colorScheme == .dark
                        ? Color.white.opacity(0.06)
                        : Color.black.opacity(0.035),
                    in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                        .stroke(palette.hairline, lineWidth: 0.75)
                }
        }
    }
}

// MARK: - Wrapping Flow Layout (Performers / Chips)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat = 8

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += rowHeight + lineSpacing
                rowHeight = 0
            }
            rowHeight = max(rowHeight, size.height)
            currentX += size.width + spacing
            totalWidth = max(totalWidth, min(currentX - spacing, maxWidth))
        }

        return CGSize(width: totalWidth, height: currentY + rowHeight)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX, currentX > bounds.minX {
                currentX = bounds.minX
                currentY += rowHeight + lineSpacing
                rowHeight = 0
            }

            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                proposal: ProposedViewSize(size)
            )
            rowHeight = max(rowHeight, size.height)
            currentX += size.width + spacing
        }
    }
}

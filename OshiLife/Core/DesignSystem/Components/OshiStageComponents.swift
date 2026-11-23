import SwiftUI

// MARK: - Editorial Gallery Canvas

/// Crisp Japanese editorial neutral canvas (warm gallery paper in Light,
/// deep obsidian charcoal in Dark) — clean backdrop so cover art, Oshi colors,
/// and floating iOS 26 Liquid Glass chrome stay razor sharp.
struct OshiCanvasBackground: View {
    @Environment(\.oshiPalette) private var palette

    var body: some View {
        palette.canvas
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

// MARK: - Architectural Bento Card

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
            .background(
                tinted ? palette.background : palette.surface,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        tinted ? palette.border : palette.hairline,
                        lineWidth: 1
                    )
            }
            .shadow(color: palette.cardShadow, radius: 10, y: 3)
    }
}

// MARK: - Editorial Section Header

struct OshiSectionHeader: View {
    @Environment(\.oshiPalette) private var palette
    let title: LocalizedStringKey
    let systemImage: String
    var count: Int? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(.primary)

            if let count {
                Text("\(count)")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(palette.primary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(palette.background, in: .capsule)
            }

            Spacer(minLength: 0)
        }
    }
}

// MARK: - Ticket Perforation Divider

/// Minimal Japanese live-ticket tear seam with crisp side notches.
struct TicketPerforationDivider: View {
    @Environment(\.oshiPalette) private var palette
    var notchRadius: CGFloat = 8

    var body: some View {
        HStack(spacing: 0) {
            Circle()
                .fill(palette.canvas)
                .frame(width: notchRadius * 2, height: notchRadius * 2)
                .offset(x: -notchRadius)

            GeometryReader { proxy in
                Path { path in
                    let y = proxy.size.height / 2
                    path.move(to: CGPoint(x: 4, y: y))
                    path.addLine(to: CGPoint(x: max(4, proxy.size.width - 4), y: y))
                }
                .stroke(
                    palette.hairline,
                    style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [4, 5])
                )
            }
            .frame(height: notchRadius * 2)

            Circle()
                .fill(palette.canvas)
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
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(DesignMotion.snappy, value: configuration.isPressed)
    }
}

// MARK: - Editorial Date Stamp

struct DateStampBadge: View {
    @Environment(\.oshiPalette) private var palette
    let date: Date
    var style: Style = .glass

    enum Style {
        case glass
        case surface
    }

    var body: some View {
        HStack(spacing: 5) {
            Text(date, format: .dateTime.month(.twoDigits).day(.twoDigits))
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .monospacedDigit()
            Text(date, format: .dateTime.weekday(.abbreviated))
                .font(.system(size: 11, weight: .semibold))
                .opacity(0.75)
        }
        .foregroundStyle(style == .glass ? .white : .primary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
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
                .glassEffect(.regular.tint(.black.opacity(0.32)), in: .capsule)
        case .surface:
            content
                .background(palette.surfaceSubtle, in: .capsule)
                .overlay {
                    Capsule()
                        .stroke(palette.hairline, lineWidth: 0.75)
                }
        }
    }
}

// MARK: - Minimal Ink Filter Rail

struct StatusFilterRail: View {
    @Environment(\.oshiPalette) private var palette
    @Binding var selection: LiveListViewModel.StatusFilter
    var counts: [LiveListViewModel.StatusFilter: Int] = [:]
    @Namespace private var filterNamespace

    var body: some View {
        ScrollView(.horizontal) {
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
                                Circle()
                                    .fill(statusDotColor(status, isSelected: isSelected))
                                    .frame(width: 6, height: 6)
                            }

                            Text(item.title)
                                .font(.subheadline.weight(isSelected ? .semibold : .medium))

                            if let count = counts[item], count > 0 {
                                Text("\(count)")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(isSelected ? palette.onInk.opacity(0.72) : .secondary)
                            }
                        }
                        .foregroundStyle(isSelected ? palette.onInk : .primary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(palette.ink)
                                    .matchedGeometryEffect(id: "activeFilterPill", in: filterNamespace)
                            } else {
                                Capsule()
                                    .fill(palette.surface)
                                    .overlay {
                                        Capsule()
                                            .strokeBorder(palette.hairline, lineWidth: 0.9)
                                    }
                            }
                        }
                        .contentShape(.capsule)
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.96))
                    .sensoryFeedback(.selection, trigger: selection)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
    }

    private func statusDotColor(_ status: LiveStatus, isSelected: Bool) -> Color {
        switch status {
        case .planned: palette.primary
        case .attended: ThemeSystem.successColor
        case .cancelled: isSelected ? palette.onInk.opacity(0.6) : .secondary
        }
    }
}

// MARK: - Form Section & Field Helpers

struct OshiFormSection<Content: View>: View {
    @Environment(\.oshiPalette) private var palette
    let title: LocalizedStringKey
    let systemImage: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(palette.primary)
                Text(title)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.secondary)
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
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            content()
                .padding(.horizontal, 13)
                .padding(.vertical, 11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    palette.surfaceSubtle,
                    in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                        .stroke(palette.hairline, lineWidth: 0.75)
                }
        }
    }
}

// MARK: - Wrapping Flow Layout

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

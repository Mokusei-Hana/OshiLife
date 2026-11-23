import SwiftUI

// MARK: - Editorial Gallery Canvas

/// Creamy Japanese sakura-paper canvas (Light) / warm obsidian charcoal (Dark)
/// with a whisper-soft ambient sakura blush at the top edge.
struct OshiCanvasBackground: View {
    @Environment(\.oshiPalette) private var palette

    var body: some View {
        ZStack(alignment: .top) {
            palette.canvas

            RadialGradient(
                colors: [
                    palette.primary.opacity(palette.colorScheme == .dark ? 0.08 : 0.065),
                    Color.clear
                ],
                center: .top,
                startRadius: 20,
                endRadius: 360
            )
            .frame(height: 360)
        }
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
        .padding(.horizontal, 11)
        .padding(.vertical, 6)
        .frame(minHeight: style == .glass ? 28 : nil)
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
                                    .foregroundStyle(isSelected ? palette.onAccent.opacity(0.84) : .secondary)
                            }
                        }
                        .foregroundStyle(isSelected ? palette.onAccent : .primary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(palette.primary)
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
        if isSelected {
            return palette.onAccent.opacity(0.92)
        }
        switch status {
        case .planned: return palette.primary
        case .attended: return ThemeSystem.successColor
        case .cancelled: return .secondary
        }
    }
}

// MARK: - Ticket Barcode Texture

/// Crisp procedural Japanese live-ticket barcode accent.
struct TicketBarcodeView: View {
    var height: CGFloat = 28

    private static let barWidths: [CGFloat] = [
        2.0, 1.0, 2.5, 1.0, 1.5, 2.5, 1.0, 1.5, 1.0, 2.5, 1.5, 1.0, 2.0, 1.0, 2.5, 1.5, 1.0, 2.0
    ]

    var body: some View {
        HStack(alignment: .center, spacing: 1.8) {
            ForEach(Array(Self.barWidths.enumerated()), id: \.offset) { index, width in
                RoundedRectangle(cornerRadius: 0.6)
                    .fill(Color.primary.opacity(index.isMultiple(of: 3) ? 0.34 : 0.20))
                    .frame(width: width, height: height)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Interactive Scissors Perforation Seam

/// Stationary dashed perforation line that stays locked to the ticket paper
/// (zero dash-crawling!) and gets cleanly masked away from left to right as it tears.
struct TicketPerforationLine: View {
    @Environment(\.oshiPalette) private var palette
    let progress: CGFloat
    var isDetached: Bool = false

    var body: some View {
        GeometryReader { proxy in
            let totalWidth = max(60, proxy.size.width)
            let clamped = min(max(progress, 0), 1)
            let cutX = totalWidth * clamped

            if clamped < 0.99 && !isDetached {
                Path { path in
                    let y = proxy.size.height / 2
                    path.move(to: CGPoint(x: 10, y: y))
                    path.addLine(to: CGPoint(x: totalWidth - 10, y: y))
                }
                .stroke(
                    palette.primary.opacity(palette.colorScheme == .dark ? 0.44 : 0.38),
                    style: StrokeStyle(lineWidth: 1.25, lineCap: .round, dash: [4, 4.5])
                )
                .mask(alignment: .trailing) {
                    Rectangle()
                        .frame(width: max(0, totalWidth - cutX))
                }
            }
        }
        .frame(height: 4)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Animated Sakura Scissors badge that rests on the left of the seam and tracks
/// the exact tear vertex monotonically with zero backward jump.
struct TicketScissorsBadge: View {
    @Environment(\.oshiPalette) private var palette
    let progress: CGFloat
    var isDragging: Bool = false
    var isDetached: Bool = false

    @State private var idleNudge = false

    var body: some View {
        GeometryReader { proxy in
            let totalWidth = max(60, proxy.size.width)
            let clamped = min(max(progress, 0), 1)
            let minCenterX: CGFloat = 24
            let maxCenterX: CGFloat = max(minCenterX, totalWidth - 16)
            let tearX = totalWidth * clamped
            let scissorsCenterX = clamped == 0
                ? minCenterX
                : min(maxCenterX, max(minCenterX, tearX))
            let showIdle = clamped == 0 && !isDragging && !isDetached
            let snipAngle: Double = isDragging
                ? sin(Double(clamped) * .pi * 10) * 11 - 4
                : (showIdle && idleNudge ? -10 : 0)

            ZStack {
                Circle()
                    .fill(palette.surface)
                    .frame(width: 28, height: 28)
                    .overlay {
                        Circle()
                            .strokeBorder(
                                palette.primary.opacity(isDragging || clamped > 0 ? 0.78 : 0.36),
                                lineWidth: isDragging ? 1.5 : 1.0
                            )
                    }
                    .shadow(
                        color: palette.primary.opacity(isDragging ? 0.30 : 0.16),
                        radius: isDragging ? 7 : 3,
                        y: 1.5
                    )

                Image(systemName: "scissors")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(palette.primary)
                    .rotationEffect(.degrees(snipAngle))
            }
            .scaleEffect(isDetached ? 0.35 : (isDragging ? 1.10 : 1.0))
            .opacity(isDetached ? 0 : 1)
            .offset(x: scissorsCenterX - 14)
            .offset(x: showIdle && idleNudge ? 6 : 0)
            .animation(
                showIdle
                    ? .easeInOut(duration: 1.35).repeatForever(autoreverses: true)
                    : .easeOut(duration: 0.16),
                value: showIdle && idleNudge
            )
        }
        .frame(height: 28)
        .onAppear {
            idleNudge = true
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Realistic Left-to-Right Paper Peel Back Flap

/// Renders the curled underside of a ticket stub being peeled from left to right,
/// with realistic cylindrical paper lighting, subtle crease angle, and cast shadow
/// over the still-attached right portion of the stub.
struct TicketPaperPeelFlap: View {
    @Environment(\.oshiPalette) private var palette
    let progress: CGFloat
    let totalWidth: CGFloat
    let stubHeight: CGFloat
    let cornerRadius: CGFloat
    let isDetached: Bool

    var body: some View {
        let clamped = min(max(progress, 0), 1)
        let tearX = totalWidth * clamped
        // Folded-over paper back flap anchored flush at x = tearX
        let flapWidth = min(tearX * 0.94, max(0, totalWidth - tearX) + 56)
        let isDark = palette.colorScheme == .dark

        if clamped > 0.005 || isDetached {
            ZStack(alignment: .leading) {
                // Clean matte paper underside with cylindrical curl highlight & crease shading
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: 2,
                    bottomTrailingRadius: cornerRadius,
                    topTrailingRadius: 2,
                    style: .continuous
                )
                .fill(
                    LinearGradient(
                        stops: isDark
                            ? [
                                .init(color: Color(red: 0.12, green: 0.10, blue: 0.13), location: 0.0),
                                .init(color: Color(red: 0.23, green: 0.19, blue: 0.24), location: 0.18),
                                .init(color: Color(red: 0.18, green: 0.15, blue: 0.19), location: 0.62),
                                .init(color: Color(red: 0.14, green: 0.12, blue: 0.15), location: 1.0)
                            ]
                            : [
                                .init(color: Color(red: 0.91, green: 0.87, blue: 0.88), location: 0.0),
                                .init(color: Color(red: 1.00, green: 0.99, blue: 0.99), location: 0.16),
                                .init(color: Color(red: 0.97, green: 0.94, blue: 0.95), location: 0.58),
                                .init(color: Color(red: 0.94, green: 0.90, blue: 0.91), location: 1.0)
                            ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay {
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: 2,
                        bottomTrailingRadius: cornerRadius,
                        topTrailingRadius: 2,
                        style: .continuous
                    )
                    .strokeBorder(
                        isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.07),
                        lineWidth: 0.75
                    )
                }
                .overlay(alignment: .leading) {
                    // Soft inner fold crease shadow strictly along the fold line
                    LinearGradient(
                        colors: [
                            Color.black.opacity(isDark ? 0.34 : 0.12),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: min(16, max(0, flapWidth * 0.32)))
                }
            }
            .frame(width: max(0, flapWidth), height: stubHeight)
            .shadow(
                color: Color.black.opacity(isDark ? 0.42 : 0.16),
                radius: 8 + clamped * 5,
                x: 5,
                y: 3 + clamped * 3
            )
            .rotation3DEffect(
                .degrees(isDetached ? -26 : -Double(min(clamped * 18, 14))),
                axis: (x: 0, y: 1, z: 0),
                anchor: .leading,
                perspective: 0.55
            )
            .rotationEffect(
                .degrees(isDetached ? 14 : 0),
                anchor: .topLeading
            )
            .offset(
                x: isDetached ? totalWidth + 46 : max(0, tearX - 1.5),
                y: isDetached ? 64 : 0
            )
            .opacity(isDetached ? 0 : 1)
            .allowsHitTesting(false)
        }
    }
}

/// Delicate serrated paper tear edge revealed along the bottom of the upper ticket
/// as the lower stub is peeled away from left to right.
struct TicketSerratedTearEdge: View {
    @Environment(\.oshiPalette) private var palette
    let progress: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let tornWidth = proxy.size.width * min(max(progress, 0), 1)
            if tornWidth > 2 {
                Path { path in
                    let toothWidth: CGFloat = 7
                    let toothHeight: CGFloat = 3.2
                    var x: CGFloat = 0
                    path.move(to: CGPoint(x: 0, y: 0))
                    while x < tornWidth {
                        let nextMid = min(x + toothWidth / 2, tornWidth)
                        let nextEnd = min(x + toothWidth, tornWidth)
                        path.addLine(to: CGPoint(x: nextMid, y: toothHeight))
                        path.addLine(to: CGPoint(x: nextEnd, y: 0))
                        x += toothWidth
                    }
                    path.addLine(to: CGPoint(x: tornWidth, y: 0))
                    path.closeSubpath()
                }
                .fill(palette.surface)
                .shadow(color: Color.black.opacity(0.06), radius: 1, y: 1)
            }
        }
        .frame(height: 4)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Sakura Petal Burst Effect

/// Celebratory sakura petal burst triggered when a live ticket stub is torn.
struct SakuraPetalBurstView: View {
    @Environment(\.oshiPalette) private var palette
    let isActive: Bool

    private struct PetalSpec: Identifiable {
        let id: Int
        let dx: CGFloat
        let dy: CGFloat
        let rotation: Double
        let scale: CGFloat
        let delay: Double
    }

    private static let petals: [PetalSpec] = [
        PetalSpec(id: 0, dx: -118, dy: -46, rotation: -65, scale: 1.05, delay: 0.00),
        PetalSpec(id: 1, dx: -86, dy: -74, rotation: 48, scale: 0.85, delay: 0.02),
        PetalSpec(id: 2, dx: -48, dy: -88, rotation: -35, scale: 1.15, delay: 0.01),
        PetalSpec(id: 3, dx: -12, dy: -94, rotation: 72, scale: 0.90, delay: 0.03),
        PetalSpec(id: 4, dx: 34, dy: -84, rotation: -52, scale: 1.10, delay: 0.01),
        PetalSpec(id: 5, dx: 78, dy: -66, rotation: 62, scale: 0.95, delay: 0.02),
        PetalSpec(id: 6, dx: 114, dy: -38, rotation: -42, scale: 1.00, delay: 0.04),
        PetalSpec(id: 7, dx: -102, dy: 28, rotation: 85, scale: 0.88, delay: 0.03),
        PetalSpec(id: 8, dx: -56, dy: 54, rotation: -78, scale: 1.02, delay: 0.02),
        PetalSpec(id: 9, dx: 4, dy: 64, rotation: 44, scale: 0.92, delay: 0.01),
        PetalSpec(id: 10, dx: 58, dy: 48, rotation: -64, scale: 1.08, delay: 0.04),
        PetalSpec(id: 11, dx: 106, dy: 26, rotation: 54, scale: 0.86, delay: 0.02),
        PetalSpec(id: 12, dx: -24, dy: -32, rotation: 110, scale: 0.78, delay: 0.05),
        PetalSpec(id: 13, dx: 42, dy: -26, rotation: -95, scale: 0.82, delay: 0.05)
    ]

    var body: some View {
        ZStack {
            ForEach(Self.petals) { petal in
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [
                                palette.primary,
                                palette.primary.opacity(0.55)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 11 * petal.scale, height: 6.5 * petal.scale)
                    .offset(
                        x: isActive ? petal.dx : 0,
                        y: isActive ? petal.dy : 0
                    )
                    .rotationEffect(.degrees(isActive ? petal.rotation : 0))
                    .scaleEffect(isActive ? 1.0 : 0.15)
                    .opacity(isActive ? 0.0 : 0.95)
                    .animation(
                        isActive
                            ? .easeOut(duration: 0.72).delay(petal.delay)
                            : .none,
                        value: isActive
                    )
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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

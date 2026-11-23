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
        HStack(alignment: .center, spacing: 8) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(.primary)

            if let count {
                Text("\(count)")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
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
                                .lineLimit(1)

                            if let count = counts[item], count > 0 {
                                Text("\(count)")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(isSelected ? palette.onAccent.opacity(0.86) : .secondary)
                            }
                        }
                        .fixedSize()
                        .foregroundStyle(isSelected ? palette.onAccent : .primary)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 7.5)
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

/// Animated Sakura Scissors badge that rests on the left of the seam as an idle
/// visual affordance and smoothly hides itself once the tear gesture begins.
struct TicketScissorsBadge: View {
    @Environment(\.oshiPalette) private var palette
    let progress: CGFloat
    var isDragging: Bool = false
    var isDetached: Bool = false

    @State private var idleNudge = false

    var body: some View {
        let clamped = min(max(progress, 0), 1)
        let isHidden = isDragging || clamped > 0.015 || isDetached
        let showIdle = !isHidden

        HStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(palette.surface)
                    .frame(width: 28, height: 28)
                    .overlay {
                        Circle()
                            .strokeBorder(palette.primary.opacity(0.38), lineWidth: 1.0)
                    }
                    .shadow(
                        color: palette.primary.opacity(0.16),
                        radius: 3,
                        y: 1.5
                    )

                Image(systemName: "scissors")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(palette.primary)
                    .rotationEffect(.degrees(showIdle && idleNudge ? -10 : 0))
            }
            .scaleEffect(isHidden ? 0.55 : 1.0)
            .opacity(isHidden ? 0 : 1)
            .offset(x: showIdle && idleNudge ? 6 : 0)
            .animation(.easeOut(duration: 0.16), value: isHidden)
            .animation(
                showIdle
                    ? .easeInOut(duration: 1.35).repeatForever(autoreverses: true)
                    : .easeOut(duration: 0.14),
                value: showIdle && idleNudge
            )

            Spacer(minLength: 0)
        }
        .padding(.leading, 12)
        .frame(height: 28)
        .onAppear {
            idleNudge = true
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Subtle procedural cotton/washi paper grain texture for tactile physical ticket cards.
struct TicketPaperGrainOverlay: View {
    @Environment(\.oshiPalette) private var palette

    var body: some View {
        Canvas { context, size in
            let isDark = palette.colorScheme == .dark
            let speckColor = isDark
                ? Color.white.opacity(0.032)
                : Color(red: 0.32, green: 0.24, blue: 0.20).opacity(0.036)
            let fiberColor = isDark
                ? Color.white.opacity(0.018)
                : Color(red: 0.45, green: 0.34, blue: 0.28).opacity(0.025)

            // Deterministic pseudo-random specks & micro paper fibers (zero allocations per frame)
            let step: CGFloat = 14
            var row = 0
            var y: CGFloat = 4
            while y < size.height {
                var col = 0
                var x: CGFloat = 4
                while x < size.width {
                    let seed = (row &* 73856093) ^ (col &* 19349663)
                    let ox = CGFloat(abs(seed % 11)) - 5
                    let oy = CGFloat(abs((seed / 13) % 11)) - 5
                    let px = x + ox
                    let py = y + oy
                    if (seed & 3) == 0 {
                        let rect = CGRect(x: px, y: py, width: 1.2, height: 1.2)
                        context.fill(Path(ellipseIn: rect), with: .color(speckColor))
                    } else if (seed & 7) == 1 {
                        let rect = CGRect(x: px, y: py, width: 4.5, height: 0.7)
                        context.fill(Path(rect), with: .color(fiberColor))
                    }
                    col += 1
                    x += step
                }
                row += 1
                y += step
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Realistic Left-to-Right Paper Peel Back Flap

/// Renders the curled underside of a ticket stub being peeled from left to right,
/// with organic downward paper droop, curved peel edge, cylindrical paper lighting,
/// and a natural gravity-arc fall on detach.
struct TicketPaperPeelFlap: View {
    @Environment(\.oshiPalette) private var palette
    let progress: CGFloat
    let totalWidth: CGFloat
    let stubHeight: CGFloat
    let cornerRadius: CGFloat
    let isDetached: Bool
    var verticalPull: CGFloat = 0

    var body: some View {
        let clamped = min(max(progress, 0), 1)
        let tearX = totalWidth * clamped
        // Folded-over paper back flap anchored at x = tearX
        let flapWidth = min(tearX * 0.92, max(0, totalWidth - tearX) + 64)
        let isDark = palette.colorScheme == .dark
        // Organic diagonal droop increases naturally as more paper peels free, plus subtle finger pull
        let pullBonus = min(max(verticalPull / 90, -0.35), 0.75)
        let liveDroopAngle = Double(clamped * 13.5) + Double(pullBonus * 7.0 * min(1, clamped * 2.2))
        let liveDroopY = clamped * 11 + max(0, pullBonus) * 9 * clamped

        if clamped > 0.005 || isDetached {
            ZStack(alignment: .leading) {
                TicketCurledFlapShape(
                    cornerRadius: cornerRadius,
                    curlDepth: min(14, 4 + clamped * 10)
                )
                .fill(
                    LinearGradient(
                        stops: isDark
                            ? [
                                .init(color: Color(red: 0.12, green: 0.10, blue: 0.13), location: 0.0),
                                .init(color: Color(red: 0.24, green: 0.20, blue: 0.25), location: 0.18),
                                .init(color: Color(red: 0.18, green: 0.15, blue: 0.19), location: 0.62),
                                .init(color: Color(red: 0.13, green: 0.11, blue: 0.14), location: 1.0)
                            ]
                            : [
                                .init(color: Color(red: 0.90, green: 0.86, blue: 0.88), location: 0.0),
                                .init(color: Color(red: 1.00, green: 0.99, blue: 0.99), location: 0.16),
                                .init(color: Color(red: 0.97, green: 0.94, blue: 0.95), location: 0.58),
                                .init(color: Color(red: 0.93, green: 0.89, blue: 0.91), location: 1.0)
                            ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay {
                    TicketCurledFlapShape(
                        cornerRadius: cornerRadius,
                        curlDepth: min(14, 4 + clamped * 10)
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
                            Color.black.opacity(isDark ? 0.34 : 0.14),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: min(18, max(0, flapWidth * 0.34)))
                }
            }
            .frame(width: max(0, flapWidth), height: stubHeight)
            .shadow(
                color: Color.black.opacity(isDark ? 0.38 : 0.14),
                radius: 7 + clamped * 6,
                x: 4 + clamped * 3,
                y: 4 + clamped * 5
            )
            .rotation3DEffect(
                .degrees(isDetached ? -32 : -Double(min(clamped * 22, 18))),
                axis: (x: 0.18, y: 1, z: 0),
                anchor: .leading,
                perspective: 0.52
            )
            .rotationEffect(
                .degrees(isDetached ? 28 : liveDroopAngle),
                anchor: .topLeading
            )
            .offset(
                x: isDetached ? totalWidth + 52 : max(0, tearX - 1.5),
                y: isDetached ? 108 : liveDroopY
            )
            .scaleEffect(isDetached ? 0.92 : 1.0)
            .opacity(isDetached ? 0 : 1)
            .allowsHitTesting(false)
        }
    }
}

private struct TicketCurledFlapShape: InsettableShape {
    var cornerRadius: CGFloat
    var curlDepth: CGFloat
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> some InsettableShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        guard r.width > 1, r.height > 1 else { return Path() }

        let br = min(cornerRadius, r.width * 0.5, r.height * 0.5)
        let dip = min(curlDepth, r.height * 0.16)

        var p = Path()
        // Top-left anchored at the tear vertex
        p.move(to: CGPoint(x: r.minX, y: r.minY))
        // Gently curved top edge dipping slightly downward toward the free right end
        p.addQuadCurve(
            to: CGPoint(x: r.maxX, y: r.minY + dip * 0.55),
            control: CGPoint(x: r.minX + r.width * 0.55, y: r.minY + dip * 0.12)
        )
        // Right edge down to bottom-right rounded corner
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - br))
        p.addQuadCurve(
            to: CGPoint(x: r.maxX - br, y: r.maxY),
            control: CGPoint(x: r.maxX, y: r.maxY)
        )
        // Gently curved bottom edge back to fold hinge
        p.addQuadCurve(
            to: CGPoint(x: r.minX, y: r.maxY - dip * 0.25),
            control: CGPoint(x: r.minX + r.width * 0.45, y: r.maxY + dip * 0.22)
        )
        p.closeSubpath()
        return p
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

    @State private var expanded = false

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
            if isActive {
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
                            x: expanded ? petal.dx : 0,
                            y: expanded ? petal.dy : 0
                        )
                        .rotationEffect(.degrees(expanded ? petal.rotation : 0))
                        .scaleEffect(expanded ? 1.0 : 0.35)
                        .opacity(expanded ? 0.0 : 0.95)
                        .animation(
                            .easeOut(duration: 0.72).delay(petal.delay),
                            value: expanded
                        )
                }
                .onAppear {
                    expanded = true
                }
            }
        }
        .onChange(of: isActive) { _, active in
            if !active {
                expanded = false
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

import SwiftUI
import UIKit

/// Three-stage lifecycle hero card for OshiLife:
/// - Stage 1 (Upcoming): Full-bleed poster with floating Liquid Glass countdown
/// - Stage 2 (Live Day / Overdue Planned): Physical ticket with animated scissors
///   on the perforation seam; dragging right tears off the stub into Stage 3
/// - Stage 3 (Attended): Creamy Sakura Polaroid keepsake card
struct HomeEventCarouselCard: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let width: CGFloat
    let now: Date
    var onOpen: (() -> Void)? = nil
    var onEdit: (() -> Void)? = nil
    var onMarkAttended: (() -> Void)? = nil

    private let cardHeight: CGFloat = 468

    private var stage: LiveCardStage {
        event.cardStage(now: now)
    }

    var body: some View {
        ZStack {
            switch stage {
            case .upcomingPoster:
                upcomingPosterCard
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.96)),
                        removal: .opacity
                    ))
            case .liveDayTicket:
                LiveDayTicketCard(
                    event: event,
                    imageStore: imageStore,
                    width: width,
                    height: cardHeight,
                    now: now,
                    onOpen: onOpen,
                    onEdit: onEdit,
                    onMarkAttended: onMarkAttended
                )
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.97)),
                    removal: .opacity.combined(with: .scale(scale: 0.96))
                ))
            case .attendedKeepsake:
                attendedKeepsakeCard
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.94)),
                        removal: .opacity
                    ))
            case .cancelled:
                cancelledPosterCard
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.52, dampingFraction: 0.80), value: stage)
        .frame(width: width, height: cardHeight)
        .accessibilityIdentifier("eventCard")
    }

    // MARK: - Stage 1: Upcoming Full-Bleed Poster + Floating Liquid Glass Countdown

    private var upcomingPosterCard: some View {
        ZStack {
            CoverImageView(
                relativePath: event.coverImagePath,
                imageStore: imageStore,
                height: cardHeight,
                showsBottomScrim: true
            )

            VStack(alignment: .leading, spacing: 0) {
                // Top floating Liquid Glass bar
                HStack(alignment: .center) {
                    DateStampBadge(date: event.eventDate, style: .glass)
                    Spacer(minLength: 8)
                    StatusBadge(status: event.status, style: .glassOverlay)
                }
                .padding(16)

                Spacer()

                // Bottom editorial typography & floating Liquid Glass countdown dock
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        if !event.artistName.isEmpty {
                            Text(event.artistName)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(palette.onAccent)
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(palette.primary, in: .capsule)
                        }

                        if let selectedTicket = event.selectedTicket {
                            HStack(spacing: 4) {
                                Image(systemName: "ticket.fill")
                                    .font(.caption2.weight(.bold))
                                Text(selectedTicket.name)
                                    .font(.caption2.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .glassEffect(.regular.tint(.black.opacity(0.28)), in: .capsule)
                        }
                    }

                    Text(event.title)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack(alignment: .bottom, spacing: 10) {
                        VStack(alignment: .leading, spacing: 4) {
                            if !event.venue.isEmpty {
                                HStack(spacing: 4) {
                                    Image(systemName: "mappin")
                                        .font(.caption2.weight(.bold))
                                    Text(event.venue)
                                        .font(.caption.weight(.medium))
                                        .lineLimit(1)
                                }
                                .foregroundStyle(.white.opacity(0.88))
                            }

                            HStack(spacing: 6) {
                                Text(event.eventDate, format: .dateTime.year().month().day().weekday())
                                if let startTime = event.startTime {
                                    Text("·")
                                    Text(startTime, format: .dateTime.hour().minute())
                                        .monospacedDigit()
                                }
                            }
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.white.opacity(0.74))
                        }

                        Spacer(minLength: 6)

                        if event.eventDate > now {
                            VStack(alignment: .trailing, spacing: 1) {
                                Text("LIVE IN")
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .tracking(1.2)
                                    .foregroundStyle(.white.opacity(0.76))
                                Text(EventCountdownFormatter.shortText(until: event.eventDate, now: now))
                                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(.white)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .glassEffect(.regular.tint(palette.primary.opacity(0.24)), in: .rect(cornerRadius: 14))
                        }
                    }
                }
                .padding(18)
            }
        }
        .frame(width: width, height: cardHeight)
        .clipShape(.rect(cornerRadius: DesignRadius.hero, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                .strokeBorder(Color.white.opacity(palette.colorScheme == .dark ? 0.14 : 0.28), lineWidth: 1)
        }
        .shadow(color: palette.cardShadow, radius: 12, y: 5)
        .contentShape(.rect(cornerRadius: DesignRadius.hero))
        .onTapGesture { onOpen?() }
        .contextMenu {
            if let onEdit {
                Button("common.edit", systemImage: "pencil", action: onEdit)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Stage 3: Creamy Sakura Polaroid Keepsake Card

    private var attendedKeepsakeCard: some View {
        VStack(alignment: .leading, spacing: 11) {
            // Polaroid inset photo frame
            ZStack {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    height: 274,
                    showsBottomScrim: false
                )

                VStack {
                    HStack(alignment: .center) {
                        Text(event.eventDate, format: .dateTime.year().month(.twoDigits).day(.twoDigits))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .glassEffect(.regular.tint(.black.opacity(0.28)), in: .capsule)

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.caption2.weight(.bold))
                            Text("status.attended")
                                .font(.caption2.weight(.bold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .glassEffect(.regular.tint(palette.primary.opacity(0.45)), in: .capsule)
                    }
                    .padding(12)

                    Spacer()
                }
            }
            .frame(height: 274)
            .clipShape(.rect(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(palette.primary.opacity(0.18), lineWidth: 1)
            }

            // Airy Japanese Polaroid keepsake caption area
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(palette.primary)
                    Text("MEMORIES · LIVE RECORD")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(1.3)
                        .foregroundStyle(palette.primary)
                    Spacer()
                }

                if !event.artistName.isEmpty {
                    Text(event.artistName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(palette.primary)
                        .lineLimit(1)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(palette.background, in: .capsule)
                }

                Text(event.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 2)

                // Footer: venue/ticket + tilted sakura keepsake stamp
                HStack(alignment: .bottom, spacing: 8) {
                    VStack(alignment: .leading, spacing: 3) {
                        if !event.venue.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: "mappin")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(palette.primary.opacity(0.85))
                                Text(event.venue)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }

                        if let ticket = event.selectedTicket ?? event.ticketOptions.first {
                            HStack(spacing: 5) {
                                Text(ticket.name)
                                    .lineLimit(1)
                                if let price = ticket.price {
                                    Text("· ¥\(price.formatted())")
                                        .monospacedDigit()
                                }
                            }
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.tertiary)
                        }
                    }

                    Spacer(minLength: 4)

                    // Tilted Live-House Sakura Stamp
                    VStack(spacing: 1) {
                        Text("ATTENDED")
                            .font(.system(size: 8, weight: .heavy, design: .monospaced))
                            .tracking(1.2)
                        Text(event.eventDate, format: .dateTime.month(.twoDigits).day(.twoDigits))
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .monospacedDigit()
                    }
                    .foregroundStyle(palette.primary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(palette.background.opacity(0.65), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(
                                palette.primary.opacity(0.55),
                                style: StrokeStyle(lineWidth: 1.2, dash: [3, 2])
                            )
                    }
                    .rotationEffect(.degrees(-6))
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 4)
        }
        .padding(14)
        .frame(width: width, height: cardHeight, alignment: .topLeading)
        .background(
            palette.surface,
            in: RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                .strokeBorder(palette.primary.opacity(palette.colorScheme == .dark ? 0.30 : 0.24), lineWidth: 1.2)
        }
        .shadow(color: palette.cardShadow.opacity(1.3), radius: 16, y: 7)
        .contentShape(.rect(cornerRadius: DesignRadius.hero))
        .onTapGesture { onOpen?() }
        .contextMenu {
            if let onEdit {
                Button("common.edit", systemImage: "pencil", action: onEdit)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Cancelled Fallback Card

    private var cancelledPosterCard: some View {
        upcomingPosterCard
            .saturation(0.25)
            .opacity(0.78)
    }
}

// MARK: - Stage 2: Interactive Live-Day Ticket Stub Card

private struct LiveDayTicketCard: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let width: CGFloat
    let height: CGFloat
    let now: Date
    let onOpen: (() -> Void)?
    let onEdit: (() -> Void)?
    let onMarkAttended: (() -> Void)?

    @State private var tearProgress: CGFloat = 0
    @State private var tearVerticalPull: CGFloat = 0
    @State private var isDraggingTear = false
    @State private var isCompletingTear = false
    @State private var lastHapticStep = 0
    @State private var stubDetached = false
    @State private var showsPetals = false

    private var isToday: Bool {
        Calendar.current.isDate(event.eventDate, inSameDayAs: now)
    }

    private var primaryTicket: TicketOption? {
        event.selectedTicket ?? event.ticketOptions.first
    }

    private var hasTicketStubDetails: Bool {
        primaryTicket != nil
    }

    private var stubHeight: CGFloat {
        hasTicketStubDetails ? 128 : 72
    }

    /// Warm tactile Japanese matte cotton/washi ticket paper.
    private var mainTicketPaperGradient: LinearGradient {
        let isDark = palette.colorScheme == .dark
        return LinearGradient(
            stops: isDark
                ? [
                    .init(color: Color(red: 0.140, green: 0.125, blue: 0.145), location: 0.0),
                    .init(color: Color(red: 0.120, green: 0.108, blue: 0.125), location: 1.0)
                ]
                : [
                    .init(color: Color(red: 0.996, green: 0.988, blue: 0.976), location: 0.0),
                    .init(color: Color(red: 0.986, green: 0.973, blue: 0.956), location: 1.0)
                ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// Slightly warmer matte paper tone for the tear-off stub.
    private var stubPaperGradient: LinearGradient {
        let isDark = palette.colorScheme == .dark
        return LinearGradient(
            stops: isDark
                ? [
                    .init(color: Color(red: 0.128, green: 0.114, blue: 0.133), location: 0.0),
                    .init(color: Color(red: 0.112, green: 0.100, blue: 0.118), location: 1.0)
                ]
                : [
                    .init(color: Color(red: 0.982, green: 0.966, blue: 0.946), location: 0.0),
                    .init(color: Color(red: 0.970, green: 0.952, blue: 0.930), location: 1.0)
                ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// Fine tactile paper grain overlay.
    private var pearlSheenOverlay: some View {
        TicketPaperGrainOverlay()
    }

    var body: some View {
        let effectiveProgress: CGFloat = stubDetached ? 1 : tearProgress
        // Keep upperMainTicket strictly unrotated so iOS 26 Liquid Glass capsules never distort
        let upperLift: CGFloat = stubDetached ? -2 : -effectiveProgress * 2.5

        ZStack {
            VStack(spacing: 0) {
                // Upper Main Ticket (stays unrotated so Liquid Glass badges stay razor-sharp)
                upperMainTicket
                    .overlay(alignment: .bottom) {
                        TicketSerratedTearEdge(progress: effectiveProgress)
                            .offset(y: 3)
                    }
                    .offset(y: upperLift)
                    .contentShape(.rect(topLeadingRadius: DesignRadius.hero, topTrailingRadius: DesignRadius.hero))
                    .onTapGesture { onOpen?() }
                    .contextMenu {
                        if let onMarkAttended {
                            Button("ticket.tear_action", systemImage: "scissors") {
                                completeTear()
                            }
                        }
                        if let onEdit {
                            Button("common.edit", systemImage: "pencil", action: onEdit)
                        }
                    }

                // Lower Detachable Stub:
                // 1. Uncut right portion (subtle tension tug) + stationary dashed perforation line
                // 2. Organic curved paper peel underside drooping diagonally as you tear
                // 3. Animated scissors badge on top tracking the tear vertex
                ZStack(alignment: .topLeading) {
                    lowerTicketStub
                        .rotationEffect(.degrees(stubDetached ? 0 : Double(effectiveProgress * 1.4)), anchor: .topTrailing)
                        .offset(y: stubDetached ? 0 : effectiveProgress * 2.0)
                        .mask(alignment: .trailing) {
                            Rectangle()
                                .frame(width: max(0, width * (1 - effectiveProgress)))
                        }
                        .opacity(stubDetached ? 0 : 1)

                    TicketPerforationLine(
                        progress: effectiveProgress,
                        isDetached: stubDetached
                    )
                    .offset(y: -2)

                    TicketPaperPeelFlap(
                        progress: effectiveProgress,
                        totalWidth: width,
                        stubHeight: stubHeight,
                        cornerRadius: DesignRadius.hero,
                        isDetached: stubDetached,
                        verticalPull: tearVerticalPull
                    )
                }
                .frame(width: width, height: stubHeight, alignment: .topLeading)
                .overlay(alignment: .top) {
                    TicketScissorsBadge(
                        progress: effectiveProgress,
                        isDragging: isDraggingTear,
                        isDetached: stubDetached
                    )
                    .offset(y: -14 + effectiveProgress * 2.0)
                }
                .contentShape(.rect)
                .highPriorityGesture(tearGesture)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text("ticket.tear_accessibility"))
                .accessibilityAction(named: Text("ticket.tear_action")) {
                    completeTear()
                }
            }
            .frame(width: width, height: height, alignment: .top)
            .scaleEffect(stubDetached ? 1.015 : 1.0)
            .shadow(color: palette.cardShadow, radius: 12, y: 5)

            // Sakura Petal Burst overlay centered at the tear seam
            SakuraPetalBurstView(isActive: showsPetals)
                .offset(y: height * 0.22)
        }
    }

    private var upperMainTicket: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top poster area
            ZStack {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    height: 202,
                    showsBottomScrim: true
                )

                VStack(alignment: .leading) {
                    HStack(alignment: .center) {
                        Text(isToday ? "TODAY · LIVE PASS" : "LIVE PASS")
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(palette.onAccent)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 5)
                            .background(palette.primary, in: .capsule)

                        Spacer(minLength: 8)

                        DateStampBadge(date: event.eventDate, style: .glass)
                    }
                    .padding(14)

                    Spacer()

                    if !event.artistName.isEmpty {
                        Text(event.artistName)
                            .font(.subheadline.weight(.heavy))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)
                    }
                }
            }
            .frame(height: 202)
            .clipShape(
                .rect(
                    topLeadingRadius: DesignRadius.hero,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: DesignRadius.hero,
                    style: .continuous
                )
            )

            // Middle editorial ticket header info (compact natural height, no empty void above seam)
            VStack(alignment: .leading, spacing: 5) {
                Text("ADMIT ONE · LIVE ENTRY")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(palette.primary)

                Text(event.title)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if !event.venue.isEmpty || !event.address.isEmpty {
                    HStack(spacing: 5) {
                        Image(systemName: "mappin")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(palette.primary)
                        Text(venueLine)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .padding(.top, 1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 16)
            .background(mainTicketPaperGradient)
            .overlay(pearlSheenOverlay)
        }
        .background(
            mainTicketPaperGradient,
            in: UnevenRoundedRectangle(
                topLeadingRadius: DesignRadius.hero,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: DesignRadius.hero,
                style: .continuous
            )
        )
        .overlay(alignment: .top) {
            UnevenRoundedRectangle(
                topLeadingRadius: DesignRadius.hero,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: DesignRadius.hero,
                style: .continuous
            )
            .strokeBorder(palette.primary.opacity(palette.colorScheme == .dark ? 0.22 : 0.16), lineWidth: 1)
            .mask(alignment: .top) {
                Rectangle().padding(.bottom, 1.5)
            }
        }
    }

    private var lowerTicketStub: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Symmetric Live-Day timing row (no barcode)
            HStack(alignment: .center, spacing: 12) {
                if let openTime = event.openTime, let startTime = event.startTime {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("OPEN")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)
                        Text(openTime, format: .dateTime.hour().minute())
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Rectangle()
                        .fill(palette.hairline)
                        .frame(width: 1, height: 28)

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("START")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)
                        Text(startTime, format: .dateTime.hour().minute())
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                } else if let openTime = event.openTime {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("OPEN")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)
                        Text(openTime, format: .dateTime.hour().minute())
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(isToday ? "LIVE DAY" : "DATE")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)
                        Text(event.eventDate, format: .dateTime.month(.twoDigits).day(.twoDigits).weekday(.abbreviated))
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                } else if let startTime = event.startTime {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isToday ? "LIVE DAY" : "DATE")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)
                        Text(event.eventDate, format: .dateTime.month(.twoDigits).day(.twoDigits).weekday(.abbreviated))
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("START")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)
                        Text(startTime, format: .dateTime.hour().minute())
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isToday ? "LIVE DAY" : "DATE")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)
                        Text(event.eventDate, format: .dateTime.month(.twoDigits).day(.twoDigits).weekday(.abbreviated))
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            // Only show bottom ticket/seat section when ticket details exist (Plan A 4-cell grid)
            if let ticket = primaryTicket {
                Rectangle()
                    .fill(palette.hairline)
                    .frame(height: 0.75)

                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("TICKET")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(1.1)
                            .foregroundStyle(.secondary)

                        Text(ticket.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        if let price = ticket.price {
                            Text("¥\(price.formatted())")
                                .font(.system(.caption, design: .rounded, weight: .semibold))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    if let seat = ticket.seatNumber, !seat.isEmpty {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("NO. / SEAT")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .tracking(1.1)
                                .foregroundStyle(.secondary)

                            Text(seat)
                                .font(.system(size: 20, weight: .heavy, design: .monospaced))
                                .foregroundStyle(palette.primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    } else if event.selectedTicketID == ticket.id {
                        VStack(alignment: .trailing, spacing: 3) {
                            Text("STATUS")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .tracking(1.1)
                                .foregroundStyle(.secondary)

                            Text("ticket.selected")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(palette.primary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(palette.background, in: .capsule)
                                .overlay {
                                    Capsule().strokeBorder(palette.border, lineWidth: 0.8)
                                }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, minHeight: stubHeight, alignment: .topLeading)
        .background(
            stubPaperGradient,
            in: UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: DesignRadius.hero,
                bottomTrailingRadius: DesignRadius.hero,
                topTrailingRadius: 0,
                style: .continuous
            )
        )
        .overlay {
            pearlSheenOverlay
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: DesignRadius.hero,
                        bottomTrailingRadius: DesignRadius.hero,
                        topTrailingRadius: 0,
                        style: .continuous
                    )
                )
        }
        .overlay {
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: DesignRadius.hero,
                bottomTrailingRadius: DesignRadius.hero,
                topTrailingRadius: 0,
                style: .continuous
            )
            .strokeBorder(palette.primary.opacity(palette.colorScheme == .dark ? 0.22 : 0.16), lineWidth: 1)
            .mask(alignment: .bottom) {
                Rectangle().padding(.top, 1.5)
            }
        }
    }

    private var venueLine: String {
        if !event.venue.isEmpty, !event.address.isEmpty {
            return "\(event.venue) · \(event.address)"
        }
        return event.venue.isEmpty ? event.address : event.venue
    }

    private var tearGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard !stubDetached, !isCompletingTear else { return }
                let dx = value.translation.width
                let dy = value.translation.height
                // Only capture deliberate left-to-right drags on the stub;
                // right-to-left swipes pass through to the horizontal carousel.
                guard dx > 0, abs(dx) >= abs(dy) * 0.75 else {
                    if !isDraggingTear { return }
                    return
                }

                isDraggingTear = true
                let travel = max(120, width - 72)
                let nextProgress = min(max(dx / travel, 0), 1)
                tearProgress = nextProgress
                tearVerticalPull = dy

                let step: Int
                if nextProgress >= 0.75 {
                    step = 3
                } else if nextProgress >= 0.48 {
                    step = 2
                } else if nextProgress >= 0.22 {
                    step = 1
                } else {
                    step = 0
                }

                if step > lastHapticStep {
                    lastHapticStep = step
                    let style: UIImpactFeedbackGenerator.FeedbackStyle = step == 3 ? .medium : .light
                    UIImpactFeedbackGenerator(style: style).impactOccurred()
                }

                // Auto-complete immediately once the user drags past 82%
                if nextProgress >= 0.82 {
                    completeTear()
                }
            }
            .onEnded { value in
                guard !stubDetached, !isCompletingTear else { return }
                let travel = max(120, width - 72)
                let startedNearScissors = value.startLocation.x <= width * 0.55
                let predictedProgress = value.predictedEndTranslation.width / travel
                let releaseThreshold: CGFloat = startedNearScissors ? 0.40 : 0.56
                let flickCommit = startedNearScissors
                    && value.translation.width >= 44
                    && predictedProgress >= 0.48

                if tearProgress >= releaseThreshold || flickCommit {
                    completeTear()
                } else {
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.78)) {
                        tearProgress = 0
                        tearVerticalPull = 0
                        isDraggingTear = false
                        lastHapticStep = 0
                    }
                }
            }
    }

    private func completeTear() {
        guard !stubDetached, !isCompletingTear else { return }
        isCompletingTear = true
        isDraggingTear = false

        let remaining = max(0, 1 - tearProgress)
        let peelDuration = max(0.14, min(0.28, Double(remaining) * 0.34))

        // Phase 1: smoothly peel the remainder of the stub off the perforation seam
        withAnimation(.easeOut(duration: peelDuration)) {
            tearProgress = 1
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(Int(peelDuration * 1000)))
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            showsPetals = true

            // Phase 2: detached stub falls away along a gravity arc
            withAnimation(.easeIn(duration: 0.34)) {
                stubDetached = true
            }

            try? await Task.sleep(for: .milliseconds(360))
            withAnimation(.spring(response: 0.56, dampingFraction: 0.82)) {
                onMarkAttended?()
            }
        }
    }
}

// MARK: - Sakura Polaroid Keepsake Shelf Card

/// Creamy Sakura Polaroid framed memory card for the attended live shelf.
struct HistoricalEventCard: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    height: 150
                )
                .clipShape(.rect(cornerRadius: 14, style: .continuous))

                Image(systemName: "checkmark.seal.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(6)
                    .glassEffect(.regular.tint(palette.primary.opacity(0.45)), in: .circle)
                    .padding(8)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(event.eventDate, format: .dateTime.year().month(.twoDigits).day(.twoDigits))
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)

                if !event.artistName.isEmpty {
                    Text(event.artistName)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(palette.primary)
                        .lineLimit(1)
                }

                Text(event.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                if !event.venue.isEmpty {
                    Text(event.venue)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .padding(10)
        .frame(width: 204, alignment: .topLeading)
        .background(
            palette.surface,
            in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                .strokeBorder(palette.primary.opacity(palette.colorScheme == .dark ? 0.24 : 0.18), lineWidth: 1)
        }
        .shadow(color: palette.cardShadow, radius: 10, y: 4)
        .contentShape(.rect(cornerRadius: DesignRadius.large))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("card.accessibility \(event.artistName) \(event.title)"))
        .accessibilityIdentifier("historicalEventCard")
    }
}

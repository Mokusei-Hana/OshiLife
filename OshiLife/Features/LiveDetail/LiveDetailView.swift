import SwiftUI
import UIKit

struct LiveDetailView: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onMarkAttended: (() -> Void)?

    @State private var confirmsDelete = false
    @State private var showsMapOptions = false
    @State private var mapError: String?

    init(
        event: LiveEvent,
        imageStore: ImageStore,
        onEdit: @escaping () -> Void,
        onDelete: @escaping () -> Void,
        onMarkAttended: (() -> Void)? = nil
    ) {
        self.event = event
        self.imageStore = imageStore
        self.onEdit = onEdit
        self.onDelete = onDelete
        self.onMarkAttended = onMarkAttended
    }

    var body: some View {
        ZStack {
            OshiCanvasBackground()

            TimelineView(.periodic(from: .now, by: 60)) { context in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        eventHeader(now: context.date)

                        infoSection

                        if !event.performers.isEmpty {
                            performersSection
                        }

                        if !event.ticketOptions.isEmpty
                            || event.ticketURL != nil
                            || (event.cardStage(now: context.date) == .liveDayTicket && onMarkAttended != nil)
                        {
                            ticketSection(now: context.date)
                        }

                        if !event.notes.isEmpty {
                            OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
                                VStack(alignment: .leading, spacing: 10) {
                                    sectionLabel("field.notes", systemImage: "note.text")
                                    Text(event.notes)
                                        .font(.body)
                                        .lineSpacing(5)
                                        .foregroundStyle(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .textSelection(.enabled)
                                }
                            }
                        }

                        if let sourceURL = event.sourceURL {
                            OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 16) {
                                VStack(alignment: .leading, spacing: 12) {
                                    sectionLabel("detail.links", systemImage: "link")
                                    Link(destination: sourceURL) {
                                        HStack(spacing: 10) {
                                            Image(systemName: "arrow.up.right.square")
                                                .foregroundStyle(palette.primary)
                                            Text("detail.source")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.primary)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(.tertiary)
                                        }
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 12)
                                        .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous))
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("detail.title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("common.edit", systemImage: "pencil", action: onEdit)
                Button("common.delete", systemImage: "trash", role: .destructive) {
                    confirmsDelete = true
                }
            }
        }
        .confirmationDialog("delete.title", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("common.delete", role: .destructive, action: onDelete)
            Button("common.cancel", role: .cancel) {}
        } message: {
            Text("delete.message")
        }
        .alert("common.error", isPresented: Binding(
            get: { mapError != nil },
            set: { if !$0 { mapError = nil } }
        )) {
            Button("common.ok") { mapError = nil }
        } message: {
            Text(mapError ?? "")
        }
    }

    // MARK: - Editorial Poster Header

    private func eventHeader(now: Date) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            CoverImageView(
                relativePath: event.coverImagePath,
                imageStore: imageStore,
                aspectRatio: 4.0 / 5.0,
                showsBottomScrim: false
            )
            .overlay(alignment: .top) {
                HStack(alignment: .center, spacing: 8) {
                    DateStampBadge(date: event.eventDate, style: .glass)
                    Spacer(minLength: 8)
                    StatusBadge(status: event.status, style: .glassOverlay)
                }
                .padding(14)
            }
            .overlay(alignment: .bottomLeading) {
                if event.status == .planned, event.eventDate > now {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(palette.primary)
                            .frame(width: 7, height: 7)
                        Text("detail.countdown")
                            .font(.caption.weight(.semibold))
                            .opacity(0.84)
                        Text(EventCountdownFormatter.shortText(until: event.eventDate, now: now))
                            .font(.system(.subheadline, design: .rounded, weight: .heavy))
                            .monospacedDigit()
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .glassEffect(.regular.tint(.black.opacity(0.36)), in: .capsule)
                    .padding(14)
                }
            }
            .clipShape(.rect(cornerRadius: DesignRadius.hero, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                    .strokeBorder(palette.hairline, lineWidth: 1)
            }
            .shadow(color: palette.cardShadow.opacity(1.5), radius: 16, y: 8)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity, alignment: .center)

            VStack(alignment: .leading, spacing: 8) {
                if !event.artistName.isEmpty {
                    Text(event.artistName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(palette.onAccent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(palette.primary, in: .capsule)
                }

                Text(event.title)
                    .font(.title.weight(.bold))
                    .foregroundStyle(.primary)
                    .textSelection(.enabled)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Schedule & Venue Bento Card

    private var infoSection: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                sectionLabel("detail.information", systemImage: "calendar")

                HStack(spacing: 10) {
                    Text(event.eventDate, format: .dateTime.year().month().day().weekday())
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                    Spacer()
                }

                if event.openTime != nil || event.startTime != nil {
                    HStack(spacing: 10) {
                        if let openTime = event.openTime {
                            stageTimeTile(
                                title: "field.open_time",
                                time: openTime,
                                isProminent: false
                            )
                        }

                        if let startTime = event.startTime {
                            stageTimeTile(
                                title: "field.start_time",
                                time: startTime,
                                isProminent: true
                            )
                        }
                    }
                }

                if !mapQuery.isEmpty {
                    Button {
                        showsMapOptions = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(ThemeSystem.locationColor)
                                .frame(width: 36, height: 36)
                                .background(
                                    ThemeSystem.locationColor.opacity(0.12),
                                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                if !event.venue.isEmpty {
                                    Text(event.venue)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(.leading)
                                }
                                if !event.address.isEmpty {
                                    Text(event.address)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.leading)
                                }
                            }

                            Spacer(minLength: 8)

                            Image(systemName: "arrow.up.right")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .padding(11)
                        .background(
                            palette.surfaceSubtle,
                            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                                .stroke(palette.hairline, lineWidth: 0.9)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.98))
                    .accessibilityHint(Text("detail.open_maps"))
                    .accessibilityIdentifier("venueMapButton")
                    .confirmationDialog(
                        "detail.open_maps",
                        isPresented: $showsMapOptions,
                        titleVisibility: .visible
                    ) {
                        Button {
                            openMap(with: .apple)
                        } label: {
                            Label("map.apple", systemImage: "apple.logo")
                        }
                        Button {
                            openMap(with: .google)
                        } label: {
                            Label("map.google", systemImage: "globe")
                        }
                        Button("common.cancel", role: .cancel) {}
                    }
                }
            }
        }
    }

    private func stageTimeTile(
        title: LocalizedStringKey,
        time: Date,
        isProminent: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(isProminent ? palette.primary : .secondary)

            Text(time, format: .dateTime.hour().minute())
                .font(.system(size: isProminent ? 26 : 22, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isProminent ? .primary : .secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            isProminent ? palette.background : palette.surfaceSubtle,
            in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                .stroke(isProminent ? palette.border : palette.hairline, lineWidth: 0.9)
        }
    }

    // MARK: - Performers Lineup

    private var performersSection: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                sectionLabel("field.performers", systemImage: "person.2")

                FlowLayout(spacing: 8, lineSpacing: 8) {
                    ForEach(Array(event.performers.enumerated()), id: \.offset) { _, performer in
                        Text(performer)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(palette.surfaceSubtle, in: .capsule)
                            .overlay {
                                Capsule()
                                    .stroke(palette.hairline, lineWidth: 0.75)
                            }
                            .textSelection(.enabled)
                    }
                }
            }
        }
    }

    // MARK: - Wallet-Style Digital Ticket Pass

    private func ticketSection(now: Date) -> some View {
        let canTearTicket = event.cardStage(now: now) == .liveDayTicket && onMarkAttended != nil

        return VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    sectionLabel("editor.tickets", systemImage: "ticket")
                    Spacer()
                    if let url = event.ticketURL, let platform = TicketPlatform.detect(from: url) {
                        Text(platform.displayName)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(palette.primary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(palette.background, in: .capsule)
                    }
                }

                if !event.ticketOptions.isEmpty {
                    VStack(spacing: 8) {
                        ForEach(event.ticketOptions) { option in
                            ticketRow(option, isSelected: option.id == event.selectedTicketID)
                        }
                    }
                }
            }
            .padding(18)

            if let actionURL = event.ticketActionURL {
                if !event.ticketOptions.isEmpty {
                    TicketPerforationDivider(notchRadius: 8)
                }

                Link(destination: actionURL) {
                    HStack(spacing: 8) {
                        Image(systemName: event.selectedTicketID == nil ? "cart.fill" : "ticket.fill")
                            .font(.subheadline.weight(.bold))
                        Text(event.selectedTicketID == nil ? "ticket.purchase" : "ticket.open_purchased")
                            .font(.subheadline.weight(.bold))
                    }
                    .foregroundStyle(palette.onAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(palette.primary, in: .capsule)
                }
                .accessibilityIdentifier("ticketActionButton")
                .padding(.horizontal, 18)
                .padding(.top, event.ticketOptions.isEmpty ? 0 : 8)
                .padding(.bottom, canTearTicket ? 12 : 18)
            }

            if canTearTicket, let onMarkAttended {
                DetailTicketTearStub(
                    event: event,
                    now: now,
                    onMarkAttended: onMarkAttended
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            palette.surface,
            in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 1)
        }
        .shadow(color: palette.cardShadow, radius: 10, y: 3)
    }

    private func ticketRow(_ option: TicketOption, isSelected: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(option.name)
                        .font(.subheadline.weight(isSelected ? .bold : .medium))
                        .foregroundStyle(.primary)

                    if isSelected {
                        Text("ticket.selected")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(palette.onAccent)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(palette.primary, in: .capsule)
                    }

                    if let seat = option.seatNumber, !seat.isEmpty {
                        Text(seat)
                            .font(.system(.caption2, design: .monospaced, weight: .bold))
                            .foregroundStyle(palette.primary)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(palette.background, in: .capsule)
                            .overlay {
                                Capsule().strokeBorder(palette.border, lineWidth: 0.8)
                            }
                    }
                }

                if let description = option.description, !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 8)

            if let price = option.price {
                Text("¥\(price.formatted())")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(isSelected ? palette.primary : .primary)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            isSelected ? palette.background : palette.surfaceSubtle,
            in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                .stroke(isSelected ? palette.border : palette.hairline, lineWidth: isSelected ? 1.1 : 0.75)
        }
        .textSelection(.enabled)
    }

    private func sectionLabel(_ title: LocalizedStringKey, systemImage: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.caption.weight(.bold))
                .foregroundStyle(palette.primary)
            Text(title)
                .font(.footnote.weight(.bold))
                .foregroundStyle(.secondary)
        }
    }

    private var mapQuery: String {
        let venue = event.venue.trimmingCharacters(in: .whitespacesAndNewlines)
        if !venue.isEmpty { return venue }
        return event.address.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    @MainActor
    private func openMap(with provider: MapProvider) {
        do {
            try MapService().open(
                provider: provider,
                venue: mapQuery
            )
        } catch {
            mapError = error.localizedDescription
        }
    }
}

private extension TicketPlatform {
    var displayName: String {
        switch self {
        case .ePlus: "e+"
        case .ticketPia: "Ticket Pia"
        case .lawsonTicket: "L-tike"
        case .livePocket: "LivePocket"
        case .tiget: "TIGET"
        case .zaiko: "ZAIKO"
        }
    }
}

/// Interactive scissors tear-off stub inside LiveDetailView so users can
/// tear their ticket and mark the live as attended from the detail screen too.
private struct DetailTicketTearStub: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let now: Date
    let onMarkAttended: () -> Void

    @State private var tearProgress: CGFloat = 0
    @State private var isDragging = false
    @State private var isCompletingTear = false
    @State private var lastHapticStep = 0
    @State private var stubDetached = false
    @State private var showsPetals = false

    private var primaryTicket: TicketOption? {
        event.selectedTicket ?? event.ticketOptions.first
    }

    private let stubHeight: CGFloat = 78

    var body: some View {
        let effectiveProgress: CGFloat = stubDetached ? 1 : tearProgress

        GeometryReader { proxy in
            let width = max(120, proxy.size.width)

            ZStack(alignment: .topLeading) {
                // Uncut right portion stays flush and unmoved
                stubContent
                    .frame(width: width, height: stubHeight)
                    .background(palette.surface)
                    .mask(alignment: .trailing) {
                        Rectangle()
                            .frame(width: max(0, width * (1 - effectiveProgress)))
                    }
                    .opacity(stubDetached ? 0 : 1)

                // Stationary dashed perforation line under the curling paper flap
                TicketPerforationLine(
                    progress: effectiveProgress,
                    isDetached: stubDetached
                )
                .offset(y: -2)

                // Realistic curled paper flap peeling from left to right
                TicketPaperPeelFlap(
                    progress: effectiveProgress,
                    totalWidth: width,
                    stubHeight: stubHeight,
                    cornerRadius: DesignRadius.large,
                    isDetached: stubDetached
                )

                // Scissors badge on top at the exact tear vertex
                TicketScissorsBadge(
                    progress: effectiveProgress,
                    isDragging: isDragging,
                    isDetached: stubDetached
                )
                .offset(y: -14)

                SakuraPetalBurstView(isActive: showsPetals)
                    .frame(width: width)
                    .offset(y: -4)
            }
            .contentShape(.rect)
            .highPriorityGesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { value in
                        guard !stubDetached, !isCompletingTear else { return }
                        let dx = value.translation.width
                        let dy = value.translation.height
                        guard dx > 0, abs(dx) >= abs(dy) * 0.75 else { return }
                        isDragging = true
                        let travel = max(120, width - 56)
                        let progress = min(max(dx / travel, 0), 1)
                        tearProgress = progress

                        let step = progress >= 0.75 ? 3 : (progress >= 0.48 ? 2 : (progress >= 0.22 ? 1 : 0))
                        if step > lastHapticStep {
                            lastHapticStep = step
                            UIImpactFeedbackGenerator(style: step == 3 ? .medium : .light).impactOccurred()
                        }

                        if progress >= 0.82 {
                            completeTear()
                        }
                    }
                    .onEnded { value in
                        guard !stubDetached, !isCompletingTear else { return }
                        let travel = max(120, width - 56)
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
                                isDragging = false
                                lastHapticStep = 0
                            }
                        }
                    }
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text("ticket.tear_accessibility"))
            .accessibilityAction(named: Text("ticket.tear_action")) {
                completeTear()
            }
        }
        .frame(height: stubHeight)
    }

    private var stubContent: some View {
        HStack(alignment: .center, spacing: 14) {
            if let openTime = event.openTime {
                VStack(alignment: .leading, spacing: 1) {
                    Text("OPEN")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Text(openTime, format: .dateTime.hour().minute())
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                }
            }

            if let startTime = event.startTime {
                VStack(alignment: .leading, spacing: 1) {
                    Text("START")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)
                    Text(startTime, format: .dateTime.hour().minute())
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(palette.primary)
                }
            }

            if event.openTime == nil && event.startTime == nil {
                VStack(alignment: .leading, spacing: 2) {
                    Text("ADMIT ONE")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.primary)
                    Text(primaryTicket?.name ?? String(localized: "ticket.tear_action"))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 6)
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 14)
    }

    private func completeTear() {
        guard !stubDetached, !isCompletingTear else { return }
        isCompletingTear = true
        isDragging = false

        let remaining = max(0, 1 - tearProgress)
        let peelDuration = max(0.14, min(0.28, Double(remaining) * 0.34))

        withAnimation(.easeOut(duration: peelDuration)) {
            tearProgress = 1
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(Int(peelDuration * 1000)))
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            showsPetals = true

            withAnimation(.easeIn(duration: 0.34)) {
                stubDetached = true
            }

            try? await Task.sleep(for: .milliseconds(360))
            withAnimation(.spring(response: 0.56, dampingFraction: 0.82)) {
                onMarkAttended()
            }
        }
    }
}

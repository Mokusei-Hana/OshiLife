import SwiftUI

struct LiveDetailView: View {
    @Environment(\.oshiPalette) private var palette
    let event: LiveEvent
    let imageStore: ImageStore
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var confirmsDelete = false
    @State private var showsMapOptions = false
    @State private var mapError: String?

    init(
        event: LiveEvent,
        imageStore: ImageStore,
        onEdit: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.event = event
        self.imageStore = imageStore
        self.onEdit = onEdit
        self.onDelete = onDelete
    }

    var body: some View {
        ZStack {
            OshiCanvasBackground()

            TimelineView(.periodic(from: .now, by: 60)) { context in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        eventHeader(now: context.date)

                        infoSection

                        if !event.performers.isEmpty {
                            performersSection
                        }

                        if !event.ticketOptions.isEmpty || event.ticketURL != nil {
                            ticketSection
                        }

                        if !event.notes.isEmpty {
                            OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
                                VStack(alignment: .leading, spacing: 12) {
                                    sectionLabel("field.notes", systemImage: "note.text")
                                    Text(event.notes)
                                        .font(.body)
                                        .lineSpacing(4)
                                        .foregroundStyle(.primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .textSelection(.enabled)
                                }
                            }
                        }

                        if let sourceURL = event.sourceURL {
                            OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
                                VStack(alignment: .leading, spacing: 12) {
                                    sectionLabel("detail.links", systemImage: "link")
                                    Link(destination: sourceURL) {
                                        HStack(spacing: 10) {
                                            Image(systemName: "arrow.up.right.square.fill")
                                                .foregroundStyle(palette.primary)
                                            Text("detail.source")
                                                .font(.subheadline.weight(.semibold))
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(.tertiary)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 4)
                                    }
                                    .buttonStyle(.glass)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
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

    // MARK: - Hero Header

    private func eventHeader(now: Date) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            ZStack {
                CoverImageView(
                    relativePath: event.coverImagePath,
                    imageStore: imageStore,
                    aspectRatio: 4.0 / 5.0,
                    showsBottomScrim: true
                )

                VStack {
                    HStack(alignment: .top) {
                        DateStampBadge(date: event.eventDate, style: .glass)
                        Spacer()
                        StatusBadge(status: event.status, style: .glassOverlay)
                    }
                    .padding(16)

                    Spacer()

                    if event.status == .planned, event.eventDate > now {
                        HStack {
                            HStack(spacing: 8) {
                                Image(systemName: "timer")
                                    .font(.caption.weight(.bold))
                                Text("detail.countdown")
                                    .font(.caption.weight(.semibold))
                                    .opacity(0.85)
                                Text(EventCountdownFormatter.shortText(until: event.eventDate, now: now))
                                    .font(.system(.subheadline, design: .rounded, weight: .heavy))
                                    .monospacedDigit()
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .glassEffect(.regular.tint(palette.primary.opacity(0.40)), in: .capsule)

                            Spacer()
                        }
                        .padding(16)
                    }
                }
            }
            .clipShape(.rect(cornerRadius: DesignRadius.hero, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [palette.specularTop.opacity(0.7), palette.hairline],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.1
                    )
            }
            .shadow(
                color: palette.colorScheme == .dark
                    ? palette.primary.opacity(0.22)
                    : .black.opacity(0.16),
                radius: 22,
                y: 12
            )
            .frame(maxWidth: 500)
            .frame(maxWidth: .infinity, alignment: .center)

            VStack(alignment: .leading, spacing: 8) {
                if !event.artistName.isEmpty {
                    Text(event.artistName)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(palette.primary)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 5)
                        .background(palette.background, in: .capsule)
                        .overlay {
                            Capsule()
                                .stroke(palette.border.opacity(0.55), lineWidth: 0.75)
                        }
                }

                Text(event.title)
                    .font(.system(.title, design: .default, weight: .bold))
                    .foregroundStyle(.primary)
                    .textSelection(.enabled)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Information & Venue

    private var infoSection: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
            VStack(alignment: .leading, spacing: 16) {
                sectionLabel("detail.information", systemImage: "calendar.badge.clock")

                HStack(spacing: 12) {
                    Image(systemName: "calendar")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.primary)
                        .frame(width: 34, height: 34)
                        .background(palette.background, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Text(event.eventDate, format: .dateTime.year().month().day().weekday())
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                }

                if event.openTime != nil || event.startTime != nil {
                    HStack(spacing: 12) {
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
                                .font(.body.weight(.semibold))
                                .foregroundStyle(ThemeSystem.locationColor)
                                .frame(width: 38, height: 38)
                                .background(
                                    ThemeSystem.locationColor.opacity(0.14),
                                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                                )

                            VStack(alignment: .leading, spacing: 3) {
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

                            Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ThemeSystem.locationColor)
                        }
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        .padding(12)
                        .background(
                            ThemeSystem.locationColor.opacity(0.08),
                            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                                .stroke(ThemeSystem.locationColor.opacity(0.24), lineWidth: 0.9)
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
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(isProminent ? palette.primary : .secondary)

            Text(time, format: .dateTime.hour().minute())
                .font(.system(size: isProminent ? 28 : 24, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isProminent ? .primary : .secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            isProminent ? palette.background : palette.surfaceElevated.opacity(0.65),
            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .stroke(isProminent ? palette.border.opacity(0.75) : palette.hairline, lineWidth: 0.9)
        }
    }

    // MARK: - Performers Chip Cloud

    private var performersSection: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                sectionLabel("field.performers", systemImage: "person.3.fill")

                FlowLayout(spacing: 8, lineSpacing: 8) {
                    ForEach(Array(event.performers.enumerated()), id: \.offset) { _, performer in
                        Text(performer)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(palette.background, in: .capsule)
                            .overlay {
                                Capsule()
                                    .stroke(palette.border.opacity(0.45), lineWidth: 0.75)
                            }
                            .textSelection(.enabled)
                    }
                }
            }
        }
    }

    // MARK: - Digital Ticket Pass Section

    private var ticketSection: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    sectionLabel("editor.tickets", systemImage: "ticket.fill")
                    Spacer()
                    if let url = event.ticketURL, let platform = TicketPlatform.detect(from: url) {
                        Text(platform.displayName)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(palette.primary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(palette.background, in: .capsule)
                    }
                }

                if !event.ticketOptions.isEmpty {
                    VStack(spacing: 10) {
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

                VStack(spacing: 0) {
                    Link(destination: actionURL) {
                        HStack(spacing: 8) {
                            Image(systemName: event.selectedTicketID == nil ? "cart.fill" : "ticket.fill")
                                .font(.subheadline.weight(.bold))
                            Text(event.selectedTicketID == nil ? "ticket.purchase" : "ticket.open_purchased")
                                .font(.headline.weight(.bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                    }
                    .buttonStyle(.glassProminent)
                    .accessibilityIdentifier("ticketActionButton")
                }
                .padding(.horizontal, 18)
                .padding(.top, event.ticketOptions.isEmpty ? 0 : 8)
                .padding(.bottom, 18)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                .fill(palette.surface)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                )
        }
        .clipShape(.rect(cornerRadius: DesignRadius.large, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [palette.specularTop.opacity(0.65), palette.hairline],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: palette.cardShadow, radius: 14, y: 6)
    }

    private func ticketRow(_ option: TicketOption, isSelected: Bool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(option.name)
                        .font(.body.weight(isSelected ? .bold : .medium))
                        .foregroundStyle(.primary)

                    if isSelected {
                        Label("ticket.selected", systemImage: "checkmark.circle.fill")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(palette.onAccent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(palette.accentGradient, in: .capsule)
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
                    .font(.system(.headline, design: .rounded, weight: isSelected ? .heavy : .semibold))
                    .foregroundStyle(isSelected ? palette.primary : .primary)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(
            isSelected ? palette.background : palette.colorScheme == .dark ? Color.white.opacity(0.04) : Color.black.opacity(0.028),
            in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                .stroke(isSelected ? palette.border : palette.hairline, lineWidth: isSelected ? 1.2 : 0.75)
        }
        .textSelection(.enabled)
    }

    private func sectionLabel(_ title: LocalizedStringKey, systemImage: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(palette.primary)
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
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

import SwiftUI

/// Card-style Home Stage Dashboard: upcoming ticket-poster hero carousel with
/// dynamic countdown stub, attended photocard memories shelf, and fallback list
/// for other filtered events.
struct HomeDashboardView: View {
    @Environment(\.oshiPalette) private var palette
    let events: [LiveEvent]
    let imageStore: ImageStore
    @Binding var focusedEventID: UUID?
    let onOpen: (LiveEvent) -> Void
    let onEdit: (LiveEvent) -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            content(now: context.date)
        }
    }

    private func content(now: Date) -> some View {
        let upcoming = LiveListViewModel.upcomingEvents(in: events, now: now)
        let history = LiveListViewModel.historicalEvents(in: events)
        let shownIDs = Set(upcoming.map(\.id)).union(history.map(\.id))
        let others = events.filter { !shownIDs.contains($0.id) }

        return LazyVStack(alignment: .leading, spacing: 26) {
            if !upcoming.isEmpty || (history.isEmpty && others.isEmpty) {
                VStack(alignment: .leading, spacing: 14) {
                    OshiSectionHeader(
                        title: "home.upcoming",
                        systemImage: "sparkles",
                        count: upcoming.isEmpty ? nil : upcoming.count
                    )
                    .padding(.horizontal, 18)

                    if upcoming.isEmpty {
                        noUpcomingCard
                            .padding(.horizontal, 18)
                    } else {
                        upcomingHero(events: upcoming, now: now)
                    }
                }
            }

            if !history.isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    OshiSectionHeader(
                        title: "home.attended",
                        systemImage: "checkmark.seal.fill",
                        count: history.count
                    )
                    .padding(.horizontal, 18)

                    historicalEvents(history)
                }
            }

            if !others.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    OshiSectionHeader(
                        title: "home.other_events",
                        systemImage: "rectangle.stack.fill",
                        count: others.count
                    )
                    .padding(.horizontal, 18)

                    LazyVStack(spacing: 10) {
                        ForEach(others) { event in
                            EventLinkButton(event: event, onOpen: onOpen, onEdit: onEdit) {
                                LiveListRowView(
                                    event: event,
                                    imageStore: imageStore,
                                    now: now
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                }
            }
        }
        .padding(.bottom, 28)
        .animation(DesignMotion.snappy, value: events.map(\.id))
    }

    private var noUpcomingCard: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 24) {
            HStack(spacing: 14) {
                Image(systemName: "calendar.badge.clock")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(palette.primary)
                    .frame(width: 48, height: 48)
                    .background(palette.background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text("home.no_upcoming")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text("list.empty.message")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
    }

    private func upcomingHero(events: [LiveEvent], now: Date) -> some View {
        VStack(spacing: 14) {
            eventCarousel(events, now: now)

            if events.count > 1 {
                CarouselPageIndicator(
                    numberOfPages: events.count,
                    currentPage: focusedEventIndex(in: events)
                )
            }
        }
    }

    private func eventCarousel(_ events: [LiveEvent], now: Date) -> some View {
        GeometryReader { proxy in
            let cardWidth = min(364, max(296, proxy.size.width - 36))
            let horizontalMargin = max(18, (proxy.size.width - cardWidth) / 2)

            ScrollView(.horizontal) {
                LazyHStack(spacing: 14) {
                    ForEach(events) { event in
                        EventLinkButton(event: event, onOpen: onOpen, onEdit: onEdit) {
                            eventHeroCard(event, now: now, width: cardWidth)
                                .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                    content
                                        .scaleEffect(phase.isIdentity ? 1.0 : 0.91)
                                        .opacity(phase.isIdentity ? 1.0 : 0.72)
                                        .rotation3DEffect(
                                            .degrees(phase.value * -6),
                                            axis: (x: 0, y: 1, z: 0),
                                            perspective: 0.65
                                        )
                                }
                        }
                        .zIndex(focusedEventID == event.id ? 1 : 0)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollClipDisabled()
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $focusedEventID, anchor: .center)
            .contentMargins(.horizontal, horizontalMargin, for: .scrollContent)
            .onAppear {
                synchronizeFocus(with: events)
            }
            .onChange(of: events.map(\.id)) { _, _ in
                synchronizeFocus(with: events)
            }
        }
        .frame(height: 558)
    }

    private func eventHeroCard(_ event: LiveEvent, now: Date, width: CGFloat) -> some View {
        VStack(spacing: 0) {
            HomeEventCarouselCard(
                event: event,
                imageStore: imageStore,
                width: width
            )

            TicketPerforationDivider(notchRadius: 9)

            countdownStub(for: event, now: now)
        }
        .frame(width: width)
        .background {
            RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                .fill(palette.surfaceElevated)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                )
        }
        .clipShape(.rect(cornerRadius: DesignRadius.hero, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.hero, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            palette.specularTop.opacity(palette.colorScheme == .dark ? 0.55 : 0.9),
                            palette.border.opacity(0.45),
                            palette.hairline
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.1
                )
        }
        .shadow(
            color: palette.colorScheme == .dark
                ? palette.primary.opacity(0.18)
                : palette.cardShadow,
            radius: 20,
            y: 10
        )
        .contentShape(.rect(cornerRadius: DesignRadius.hero))
    }

    private func countdownStub(for event: LiveEvent, now: Date) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    Image(systemName: "timer")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(palette.primary)
                    Text("home.selected_live_countdown")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Text(EventCountdownFormatter.shortText(until: event.eventDate, now: now))
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundStyle(palette.accentGradient)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            Spacer(minLength: 6)

            VStack(alignment: .trailing, spacing: 5) {
                Text(event.eventDate, format: .dateTime.year().month().day().weekday())
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(palette.onAccent)
                    .frame(width: 30, height: 30)
                    .background(palette.accentGradient, in: Circle())
                    .shadow(color: palette.primary.opacity(0.35), radius: 6, y: 3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .background(
            LinearGradient(
                colors: [
                    palette.background.opacity(0.55),
                    palette.background.opacity(0.95)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    private func historicalEvents(_ events: [LiveEvent]) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 14) {
                ForEach(events) { event in
                    EventLinkButton(event: event, onOpen: onOpen, onEdit: onEdit) {
                        HistoricalEventCard(
                            event: event,
                            imageStore: imageStore
                        )
                    }
                }
            }
            .scrollTargetLayout()
        }
        .frame(height: 230)
        .scrollClipDisabled()
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, 18, for: .scrollContent)
    }

    private func focusedEventIndex(in events: [LiveEvent]) -> Int {
        guard let focusedEventID else { return 0 }
        return events.firstIndex { $0.id == focusedEventID } ?? 0
    }

    private func synchronizeFocus(with events: [LiveEvent]) {
        guard focusedEventID == nil || !events.contains(where: { $0.id == focusedEventID }) else {
            return
        }
        focusedEventID = events.first?.id
    }
}

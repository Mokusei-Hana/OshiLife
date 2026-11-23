import SwiftUI

/// Card-style Home Stage Dashboard: 3-stage lifecycle hero carousel
/// (Upcoming Poster -> Live-Day Scissors Ticket -> Sakura Polaroid Keepsake),
/// attended memory shelf, and fallback list for other filtered events.
struct HomeDashboardView: View {
    @Environment(\.oshiPalette) private var palette
    let events: [LiveEvent]
    let imageStore: ImageStore
    @Binding var focusedEventID: UUID?
    let onOpen: (LiveEvent) -> Void
    let onEdit: (LiveEvent) -> Void
    let onMarkAttended: (LiveEvent) -> Void

    @State private var recentlyTornIDs: Set<UUID> = []

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            content(now: context.date)
        }
    }

    private func content(now: Date) -> some View {
        let staged = LiveListViewModel.stageEvents(
            in: events,
            now: now,
            recentlyTornIDs: recentlyTornIDs
        )
        let allHistory = LiveListViewModel.historicalEvents(in: events)
        // If there are no planned/staged events (e.g. attended filter or all attended),
        // promote attended events into the hero carousel as Stage 3 Sakura Polaroid big cards.
        let heroEvents = staged.isEmpty ? allHistory : staged
        let heroIDs = Set(heroEvents.map(\.id))
        let shelfHistory = allHistory.filter { !heroIDs.contains($0.id) }
        let shownIDs = heroIDs.union(shelfHistory.map(\.id))
        let others = events.filter { !shownIDs.contains($0.id) }

        return LazyVStack(alignment: .leading, spacing: 26) {
            if !heroEvents.isEmpty || (shelfHistory.isEmpty && others.isEmpty) {
                VStack(alignment: .leading, spacing: 10) {
                    OshiSectionHeader(
                        title: staged.isEmpty && !allHistory.isEmpty ? "home.attended" : "home.upcoming",
                        systemImage: staged.isEmpty && !allHistory.isEmpty ? "checkmark.seal" : "sparkles",
                        count: heroEvents.isEmpty ? nil : heroEvents.count
                    )
                    .padding(.horizontal, 18)

                    if heroEvents.isEmpty {
                        noUpcomingCard
                            .padding(.horizontal, 18)
                    } else {
                        upcomingHero(events: heroEvents, now: now)
                    }
                }
            }

            if !shelfHistory.isEmpty {
                VStack(alignment: .leading, spacing: 14) {
                    OshiSectionHeader(
                        title: "home.attended",
                        systemImage: "checkmark.seal",
                        count: shelfHistory.count
                    )
                    .padding(.horizontal, 18)

                    historicalEvents(shelfHistory)
                }
            }

            if !others.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    OshiSectionHeader(
                        title: "home.other_events",
                        systemImage: "rectangle.stack",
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
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 20) {
            HStack(spacing: 14) {
                Image(systemName: "calendar")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(palette.primary)
                    .frame(width: 44, height: 44)
                    .background(palette.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text("home.no_upcoming")
                        .font(.subheadline.weight(.bold))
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
        VStack(spacing: 12) {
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
            let cardWidth = min(356, max(292, proxy.size.width - 36))
            let horizontalMargin = max(18, (proxy.size.width - cardWidth) / 2)

            if events.count == 1, let singleEvent = events.first {
                HomeEventCarouselCard(
                    event: singleEvent,
                    imageStore: imageStore,
                    width: cardWidth,
                    now: now,
                    onOpen: { onOpen(singleEvent) },
                    onEdit: { onEdit(singleEvent) },
                    onMarkAttended: {
                        recentlyTornIDs.insert(singleEvent.id)
                        onMarkAttended(singleEvent)
                    }
                )
                .frame(width: proxy.size.width, alignment: .center)
                .onAppear {
                    synchronizeFocus(with: events)
                }
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 14) {
                        ForEach(events) { event in
                            HomeEventCarouselCard(
                                event: event,
                                imageStore: imageStore,
                                width: cardWidth,
                                now: now,
                                onOpen: { onOpen(event) },
                                onEdit: { onEdit(event) },
                                onMarkAttended: {
                                    recentlyTornIDs.insert(event.id)
                                    onMarkAttended(event)
                                }
                            )
                            .id(event.id)
                            .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                content
                                    .scaleEffect(phase.isIdentity ? 1.0 : 0.93)
                                    .opacity(phase.isIdentity ? 1.0 : 0.78)
                            }
                            .zIndex(focusedEventID == event.id ? 1 : 0)
                        }
                    }
                    .scrollTargetLayout()
                    .padding(.horizontal, horizontalMargin)
                }
                .scrollClipDisabled()
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $focusedEventID, anchor: .center)
                .onAppear {
                    synchronizeFocus(with: events)
                }
                .onChange(of: events.map(\.id)) { _, _ in
                    synchronizeFocus(with: events)
                }
            }
        }
        .frame(height: 478)
    }

    private func historicalEvents(_ events: [LiveEvent]) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 12) {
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
        .frame(height: 266)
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

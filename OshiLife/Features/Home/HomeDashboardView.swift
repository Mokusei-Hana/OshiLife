import SwiftUI

/// Card-style Home Stage Dashboard: full-bleed concert poster carousel,
/// Cheki-framed attended memory shelf, and fallback list for other filtered events.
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
                        systemImage: "checkmark.seal",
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

            ScrollView(.horizontal) {
                LazyHStack(spacing: 14) {
                    ForEach(events) { event in
                        EventLinkButton(event: event, onOpen: onOpen, onEdit: onEdit) {
                            HomeEventCarouselCard(
                                event: event,
                                imageStore: imageStore,
                                width: cardWidth,
                                now: now
                            )
                            .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                content
                                    .scaleEffect(phase.isIdentity ? 1.0 : 0.93)
                                    .opacity(phase.isIdentity ? 1.0 : 0.78)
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
        .frame(height: 458)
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

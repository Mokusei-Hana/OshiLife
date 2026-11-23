import SwiftUI

/// Dedicated chronological Japanese Techo / Schedule tab with live search,
/// monochrome status filter pills, and crisp monthly grouped timelines.
struct LiveScheduleView: View {
    @Environment(\.oshiPalette) private var palette
    let events: [LiveEvent]
    let imageStore: ImageStore
    @Binding var filter: LiveListViewModel.StatusFilter
    let onOpen: (LiveEvent) -> Void
    let onEdit: (LiveEvent) -> Void
    let onRefresh: () -> Void

    @State private var searchText = ""

    private struct MonthGroup: Identifiable {
        let id: String
        let monthDate: Date
        let events: [LiveEvent]
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let filtered = matchingEvents
            let groups = groupedByMonth(filtered)

            ZStack {
                OshiCanvasBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if !events.isEmpty {
                            scheduleBentoOverview(now: context.date)
                                .padding(.horizontal, 18)
                                .padding(.top, 4)
                        }

                        StatusFilterRail(
                            selection: $filter,
                            counts: filterCounts
                        )
                        .padding(.top, events.isEmpty ? 4 : 0)

                        if filtered.isEmpty {
                            emptyState
                                .padding(.horizontal, 18)
                                .padding(.top, 20)
                        } else {
                            LazyVStack(alignment: .leading, spacing: 24) {
                                ForEach(groups) { group in
                                    VStack(alignment: .leading, spacing: 10) {
                                        monthHeader(group)

                                        LazyVStack(spacing: 10) {
                                            ForEach(group.events) { event in
                                                EventLinkButton(
                                                    event: event,
                                                    onOpen: onOpen,
                                                    onEdit: onEdit
                                                ) {
                                                    LiveListRowView(
                                                        event: event,
                                                        imageStore: imageStore,
                                                        now: context.date
                                                    )
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.bottom, 28)
                        }
                    }
                }
                .refreshable { onRefresh() }
            }
        }
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .automatic),
            prompt: "schedule.search.placeholder"
        )
    }

    private var matchingEvents: [LiveEvent] {
        let statusFiltered: [LiveEvent]
        if let status = filter.status {
            statusFiltered = events.filter { $0.status == status }
        } else {
            statusFiltered = events
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return statusFiltered }
        return statusFiltered.filter { event in
            event.title.localizedStandardContains(query)
                || event.artistName.localizedStandardContains(query)
                || event.venue.localizedStandardContains(query)
                || event.notes.localizedStandardContains(query)
                || event.performers.contains { $0.localizedStandardContains(query) }
        }
    }

    private var filterCounts: [LiveListViewModel.StatusFilter: Int] {
        [
            .all: events.count,
            .planned: events.filter { $0.status == .planned }.count,
            .attended: events.filter { $0.status == .attended }.count,
            .cancelled: events.filter { $0.status == .cancelled }.count
        ]
    }

    private func groupedByMonth(_ events: [LiveEvent]) -> [MonthGroup] {
        let calendar = Calendar.current
        var order: [String] = []
        var bucket: [String: (Date, [LiveEvent])] = [:]

        for event in events {
            let comps = calendar.dateComponents([.year, .month], from: event.eventDate)
            let year = comps.year ?? 0
            let month = comps.month ?? 0
            let key = "\(year)-\(month)"
            if bucket[key] == nil {
                order.append(key)
                let startOfMonth = calendar.date(from: comps) ?? event.eventDate
                bucket[key] = (startOfMonth, [event])
            } else {
                bucket[key]?.1.append(event)
            }
        }

        return order.compactMap { key in
            guard let (date, items) = bucket[key] else { return nil }
            return MonthGroup(id: key, monthDate: date, events: items)
        }
    }

    private func monthHeader(_ group: MonthGroup) -> some View {
        HStack(spacing: 10) {
            Text(group.monthDate, format: .dateTime.year().month(.wide))
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)

            Rectangle()
                .fill(palette.hairline)
                .frame(height: 1)

            Text("schedule.count \(group.events.count)")
                .font(.system(.caption2, design: .monospaced, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 2)
    }

    // MARK: - Schedule Bento Stats Overview

    private func scheduleBentoOverview(now: Date) -> some View {
        let plannedAll = events.filter { $0.status == .planned }
        let upcoming = LiveListViewModel.upcomingEvents(in: events, now: now)
        let attendedCount = LiveListViewModel.historicalEvents(in: events).count
        let liveDayEvent = LiveListViewModel.stageEvents(in: events, now: now).first {
            $0.cardStage(now: now) == .liveDayTicket
        }
        let spotlightEvent = liveDayEvent ?? upcoming.first

        return HStack(spacing: 10) {
            // Left: Spotlight Bento Tile (Live Day / Next Live Countdown / Total)
            Button {
                if let spotlightEvent {
                    onOpen(spotlightEvent)
                } else {
                    withAnimation(DesignMotion.snappy) {
                        filter = .all
                    }
                }
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(spotlightEvent != nil ? palette.primary : Color.secondary)
                            .frame(width: 7, height: 7)
                        Text(spotlightEvent != nil ? "home.next_live" : "home.stats.total")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(spotlightEvent != nil ? palette.primary : .secondary)
                            .lineLimit(1)
                        Spacer()
                        if spotlightEvent != nil {
                            Image(systemName: "arrow.up.right")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(palette.primary.opacity(0.65))
                        }
                    }

                    Spacer(minLength: 4)

                    if let spotlightEvent {
                        HStack(alignment: .center, spacing: 9) {
                            Capsule()
                                .fill(palette.primary)
                                .frame(width: 4, height: 28)

                            Text(spotlightEvent.title)
                                .font(.system(size: 30, weight: .heavy, design: .rounded))
                                .foregroundStyle(palette.primary)
                                .lineLimit(2)
                                .minimumScaleFactor(0.65)
                                .multilineTextAlignment(.leading)
                        }

                        HStack(spacing: 5) {
                            if spotlightEvent.eventDate > now {
                                Text(EventCountdownFormatter.shortText(until: spotlightEvent.eventDate, now: now))
                                    .font(.system(.caption, design: .rounded, weight: .heavy))
                                    .monospacedDigit()
                                    .foregroundStyle(palette.onAccent)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(palette.primary, in: .capsule)
                                    .fixedSize()
                            } else if Calendar.current.isDate(spotlightEvent.eventDate, inSameDayAs: now) {
                                Text("TODAY")
                                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                                    .foregroundStyle(palette.onAccent)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(palette.primary, in: .capsule)
                                    .fixedSize()
                            }

                            Text(spotlightEvent.eventDate, format: .dateTime.month(.defaultDigits).day())
                                .font(.caption.weight(.semibold))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .fixedSize()

                            if !spotlightEvent.artistName.isEmpty {
                                Text("·")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.quaternary)
                                Text(spotlightEvent.artistName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    } else {
                        Text("\(events.count)")
                            .font(.system(size: 34, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)

                        Text("home.no_upcoming")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, minHeight: 120, maxHeight: .infinity, alignment: .topLeading)
                .background(
                    LinearGradient(
                        colors: [
                            spotlightEvent != nil ? palette.background.opacity(0.55) : palette.surface,
                            palette.surface
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                        .strokeBorder(spotlightEvent != nil ? palette.border : palette.hairline, lineWidth: 1)
                }
                .shadow(color: palette.cardShadow, radius: 8, y: 3)
            }
            .buttonStyle(OshiPressButtonStyle(scale: 0.97))

            // Right: Stacked Pending & Attended stat tiles
            VStack(spacing: 10) {
                miniBentoStatTile(
                    value: plannedAll.count,
                    label: "home.stats.upcoming",
                    dotColor: palette.primary,
                    targetFilter: .planned
                )

                miniBentoStatTile(
                    value: attendedCount,
                    label: "home.stats.attended",
                    dotColor: ThemeSystem.successColor,
                    targetFilter: .attended
                )
            }
            .frame(width: 116)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func miniBentoStatTile(
        value: Int,
        label: LocalizedStringKey,
        dotColor: Color,
        targetFilter: LiveListViewModel.StatusFilter
    ) -> some View {
        let isSelected = filter == targetFilter
        return Button {
            withAnimation(DesignMotion.snappy) {
                filter = isSelected ? .all : targetFilter
            }
        } label: {
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(value)")
                        .font(.system(size: 19, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(isSelected ? palette.onAccent : .primary)
                    Text(label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isSelected ? palette.onAccent.opacity(0.84) : .secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 2)
                Circle()
                    .fill(isSelected ? palette.onAccent : dotColor)
                    .frame(width: 6, height: 6)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, minHeight: 51, alignment: .leading)
            .background(
                isSelected ? palette.primary : palette.surface,
                in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                    .strokeBorder(isSelected ? Color.clear : palette.hairline, lineWidth: 1)
            }
            .shadow(color: palette.cardShadow, radius: 6, y: 2)
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.96))
        .sensoryFeedback(.selection, trigger: filter)
    }

    private var emptyState: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 28) {
            VStack(spacing: 12) {
                Image(systemName: searchText.isEmpty ? "calendar" : "magnifyingglass")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(palette.primary)
                    .frame(width: 56, height: 56)
                    .background(palette.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                Text(searchText.isEmpty ? "list.empty.title" : "schedule.empty.search")
                    .font(.headline.weight(.bold))
                    .multilineTextAlignment(.center)

                if searchText.isEmpty {
                    Text("list.empty.message")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

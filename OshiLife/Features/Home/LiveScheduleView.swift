import SwiftUI

/// Dedicated chronological Schedule & Archive tab with live search, status
/// filtering, and month-grouped concert timeline sections.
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
                    VStack(alignment: .leading, spacing: 16) {
                        StatusFilterRail(
                            selection: $filter,
                            counts: filterCounts
                        )
                        .padding(.top, 4)

                        if filtered.isEmpty {
                            emptyState
                                .padding(.horizontal, 18)
                                .padding(.top, 24)
                        } else {
                            LazyVStack(alignment: .leading, spacing: 22) {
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
        HStack(spacing: 8) {
            Circle()
                .fill(palette.accentGradient)
                .frame(width: 8, height: 8)

            Text(group.monthDate, format: .dateTime.year().month(.wide))
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)

            Spacer()

            Text("schedule.count \(group.events.count)")
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(palette.primary)
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .background(palette.background, in: .capsule)
        }
        .padding(.horizontal, 2)
    }

    private var emptyState: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 28) {
            VStack(spacing: 12) {
                Image(systemName: searchText.isEmpty ? "calendar.badge.exclamationmark" : "magnifyingglass")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(palette.primary)
                    .frame(width: 60, height: 60)
                    .background(palette.background, in: Circle())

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

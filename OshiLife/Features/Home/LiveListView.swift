import SwiftUI

private struct EditorRoute: Identifiable {
    let id = UUID()
    let event: LiveEvent?
}

private enum AppTab: Hashable {
    case home
    case schedule
    case settings
}

struct LiveListView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.oshiPalette) private var palette
    @Environment(AppSettings.self) private var settings
    private let liveStore: LiveStore
    private let imageStore: ImageStore
    private let startupWarning: String?

    @State private var viewModel: LiveListViewModel
    @State private var importCoordinator: PendingImportCoordinator
    @State private var selectedTab: AppTab = .home
    @State private var editorRoute: EditorRoute?
    @State private var showsManualImport = false
    @State private var manualImportDraft: PendingShareImport?
    @State private var homePath: [UUID] = []
    @State private var schedulePath: [UUID] = []
    @State private var focusedEventID: UUID?

    init(
        liveStore: LiveStore,
        imageStore: ImageStore,
        pendingStore: PendingImportStore?,
        startupWarning: String?
    ) {
        self.liveStore = liveStore
        self.imageStore = imageStore
        self.startupWarning = startupWarning
        _viewModel = State(initialValue: LiveListViewModel(store: liveStore))
        _importCoordinator = State(initialValue: PendingImportCoordinator(pendingStore: pendingStore, liveStore: liveStore))
    }

    var body: some View {
        @Bindable var importCoordinator = importCoordinator

        TabView(selection: $selectedTab) {
            Tab("tab.home", systemImage: "ticket.fill", value: AppTab.home) {
                homeTabContent
            }

            Tab("tab.schedule", systemImage: "calendar", value: AppTab.schedule) {
                scheduleTabContent
            }

            Tab("tab.settings", systemImage: "slider.horizontal.3", value: AppTab.settings) {
                NavigationStack {
                    SettingsView(settings: settings)
                }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .task {
            viewModel.load()
            importCoordinator.checkQueue()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            viewModel.load()
            importCoordinator.checkQueue()
        }
        .onOpenURL { importCoordinator.open(url: $0) }
        .sheet(item: $editorRoute) { route in
            LiveEditorHost(
                store: liveStore,
                imageStore: imageStore,
                event: route.event,
                onSaved: { viewModel.load() }
            )
        }
        .sheet(isPresented: $showsManualImport, onDismiss: {
            guard let draft = manualImportDraft else { return }
            manualImportDraft = nil
            importCoordinator.presentManual(draft)
        }) {
            ManualXImportView { pending in
                manualImportDraft = pending
                showsManualImport = false
            }
        }
        .sheet(item: $importCoordinator.current) { pending in
            ImportEditorHost(
                store: liveStore,
                imageStore: imageStore,
                pending: pending,
                imageData: importCoordinator.currentImageData,
                duplicate: importCoordinator.duplicateEvent,
                onOpenDuplicate: { event in
                    importCoordinator.discardCurrent()
                    selectedTab = .home
                    homePath.append(event.id)
                },
                onSaved: {
                    importCoordinator.consumeCurrent()
                    viewModel.load()
                },
                onDiscard: { importCoordinator.discardCurrent() }
            )
            .interactiveDismissDisabled()
        }
        .alert("common.error", isPresented: Binding(
            get: { viewModel.errorMessage != nil || importCoordinator.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil; importCoordinator.errorMessage = nil } }
        )) {
            Button("common.ok") {
                viewModel.errorMessage = nil
                importCoordinator.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? importCoordinator.errorMessage ?? "")
        }
    }

    // MARK: - Home Tab

    private var homeTabContent: some View {
        @Bindable var viewModel = viewModel

        return NavigationStack(path: $homePath) {
            ZStack {
                OshiCanvasBackground()

                Group {
                    if viewModel.isLoading && viewModel.events.isEmpty {
                        ProgressView("common.loading")
                            .padding(24)
                            .glassEffect(.regular, in: .rect(cornerRadius: DesignRadius.large))
                    } else if viewModel.events.isEmpty {
                        emptyStageView
                    } else {
                        TimelineView(.periodic(from: .now, by: 60)) { context in
                            ScrollView {
                                VStack(alignment: .leading, spacing: 18) {
                                    if let startupWarning {
                                        warningBanner(startupWarning)
                                            .padding(.horizontal, 18)
                                    }

                                    bentoOverview(now: context.date)
                                        .padding(.horizontal, 18)

                                    StatusFilterRail(
                                        selection: $viewModel.filter,
                                        counts: statusCounts
                                    )

                                    if viewModel.filteredEvents.isEmpty {
                                        filteredEmptyCard
                                            .padding(.horizontal, 18)
                                            .padding(.top, 10)
                                    } else {
                                        eventContent(viewModel.filteredEvents)
                                            .id(settings.homeDisplayStyle)
                                    }
                                }
                                .padding(.top, 6)
                            }
                            .scrollIndicators(.hidden)
                            .refreshable { viewModel.load() }
                        }
                    }
                }
            }
            .navigationTitle("app.name")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    displayStyleToggle
                }
                ToolbarItem(placement: .topBarTrailing) {
                    addMenu
                        .buttonStyle(.glassProminent)
                }
            }
            .navigationDestination(for: UUID.self) { id in
                eventDestination(id: id, path: $homePath)
            }
        }
    }

    // MARK: - Schedule Tab

    private var scheduleTabContent: some View {
        @Bindable var viewModel = viewModel

        return NavigationStack(path: $schedulePath) {
            LiveScheduleView(
                events: viewModel.events,
                imageStore: imageStore,
                filter: $viewModel.filter,
                onOpen: { schedulePath.append($0.id) },
                onEdit: { editorRoute = EditorRoute(event: $0) },
                onRefresh: { viewModel.load() }
            )
            .navigationTitle("schedule.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    addMenu
                        .buttonStyle(.glassProminent)
                }
            }
            .navigationDestination(for: UUID.self) { id in
                eventDestination(id: id, path: $schedulePath)
            }
        }
    }

    // MARK: - Asymmetric Japanese Bento Overview

    private func bentoOverview(now: Date) -> some View {
        let upcoming = LiveListViewModel.upcomingEvents(in: viewModel.events, now: now)
        let attendedCount = LiveListViewModel.historicalEvents(in: viewModel.events).count
        let nextLive = upcoming.first

        return HStack(spacing: 10) {
            // Left: Next Live Countdown Spotlight Bento Tile
            Button {
                if let nextLive {
                    homePath.append(nextLive.id)
                } else {
                    withAnimation(DesignMotion.snappy) {
                        viewModel.filter = .all
                    }
                }
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(nextLive != nil ? palette.primary : Color.secondary)
                            .frame(width: 7, height: 7)
                        Text(nextLive != nil ? "home.next_live" : "home.stats.total")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Spacer()
                        if nextLive != nil {
                            Image(systemName: "arrow.up.right")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.tertiary)
                        }
                    }

                    Spacer(minLength: 4)

                    if let nextLive {
                        Text(EventCountdownFormatter.shortText(until: nextLive.eventDate, now: now))
                            .font(.system(size: 32, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Text(nextLive.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                    } else {
                        Text("\(viewModel.events.count)")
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
                .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
                .background(
                    palette.surface,
                    in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 1)
                }
                .shadow(color: palette.cardShadow, radius: 8, y: 3)
            }
            .buttonStyle(OshiPressButtonStyle(scale: 0.97))

            // Right: Two stacked crisp stat bento tiles
            VStack(spacing: 10) {
                miniBentoStatTile(
                    value: upcoming.count,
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
            .frame(width: 118)
        }
    }

    private func miniBentoStatTile(
        value: Int,
        label: LocalizedStringKey,
        dotColor: Color,
        targetFilter: LiveListViewModel.StatusFilter
    ) -> some View {
        let isSelected = viewModel.filter == targetFilter
        return Button {
            withAnimation(DesignMotion.snappy) {
                viewModel.filter = isSelected ? .all : targetFilter
            }
        } label: {
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(value)")
                        .font(.system(size: 19, weight: .heavy, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(isSelected ? palette.onInk : .primary)
                    Text(label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isSelected ? palette.onInk.opacity(0.76) : .secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 2)
                Circle()
                    .fill(dotColor)
                    .frame(width: 6, height: 6)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, minHeight: 51, alignment: .leading)
            .background(
                isSelected ? palette.ink : palette.surface,
                in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                    .strokeBorder(isSelected ? Color.clear : palette.hairline, lineWidth: 1)
            }
            .shadow(color: palette.cardShadow, radius: 6, y: 2)
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.96))
        .sensoryFeedback(.selection, trigger: viewModel.filter)
    }

    private var statusCounts: [LiveListViewModel.StatusFilter: Int] {
        [
            .all: viewModel.events.count,
            .planned: viewModel.events.filter { $0.status == .planned }.count,
            .attended: viewModel.events.filter { $0.status == .attended }.count,
            .cancelled: viewModel.events.filter { $0.status == .cancelled }.count
        ]
    }

    private var displayStyleToggle: some View {
        Button {
            withAnimation(DesignMotion.snappy) {
                settings.homeDisplayStyle = settings.homeDisplayStyle == .card ? .list : .card
            }
        } label: {
            Image(systemName: settings.homeDisplayStyle == .card ? "list.bullet" : "rectangle.stack")
                .contentTransition(.symbolEffect(.replace))
        }
        .accessibilityLabel(Text("display_mode.title"))
        .accessibilityIdentifier("displayStyleButton")
        .sensoryFeedback(.selection, trigger: settings.homeDisplayStyle)
    }

    private var addMenu: some View {
        Menu {
            Button("live.create_manually", systemImage: "square.and.pencil") {
                editorRoute = EditorRoute(event: nil)
            }

            Button("manual_import.title", systemImage: "square.and.arrow.down") {
                showsManualImport = true
            }
            .accessibilityIdentifier("manualXImportEntryButton")
        } label: {
            Label("live.add", systemImage: "plus")
        }
        .accessibilityIdentifier("addLiveButton")
    }

    // MARK: - Editorial Minimal Empty State

    private var emptyStageView: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let startupWarning {
                    warningBanner(startupWarning)
                        .padding(.horizontal, 18)
                        .padding(.top, 8)
                }

                // Editorial Zine Ticket Hero Card
                OshiSurfaceCard(cornerRadius: DesignRadius.hero, padding: 0) {
                    VStack(spacing: 0) {
                        // Top minimal ticket-stub graphic header
                        HStack(alignment: .center) {
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(palette.ink)
                                    .frame(width: 42, height: 42)
                                    .overlay {
                                        Image(systemName: "ticket.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundStyle(palette.onInk)
                                    }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("OSHI LIVE DIARY")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .tracking(1.6)
                                        .foregroundStyle(palette.primary)
                                    Text("NO. 001")
                                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(.secondary)
                                }
                            }

                            Spacer()

                            Circle()
                                .fill(palette.primary)
                                .frame(width: 10, height: 10)
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 22)
                        .padding(.bottom, 14)

                        TicketPerforationDivider(notchRadius: 8)

                        VStack(alignment: .leading, spacing: 18) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("list.empty.title")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(.primary)

                                Text("list.empty.message")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineSpacing(4)
                            }

                            VStack(spacing: 10) {
                                Button {
                                    editorRoute = EditorRoute(event: nil)
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "square.and.pencil")
                                            .font(.subheadline.weight(.bold))
                                        Text("live.create_manually")
                                            .font(.subheadline.weight(.bold))
                                    }
                                    .foregroundStyle(palette.onInk)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 15)
                                    .background(palette.ink, in: .capsule)
                                }
                                .buttonStyle(OshiPressButtonStyle(scale: 0.98))

                                Button {
                                    showsManualImport = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "square.and.arrow.down")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(palette.primary)
                                        Text("manual_import.title")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.primary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(palette.surfaceSubtle, in: .capsule)
                                    .overlay {
                                        Capsule()
                                            .strokeBorder(palette.hairline, lineWidth: 1)
                                    }
                                }
                                .buttonStyle(OshiPressButtonStyle(scale: 0.98))
                            }
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 10)
                        .padding(.bottom, 24)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, startupWarning == nil ? 28 : 4)
            }
        }
        .scrollIndicators(.hidden)
    }

    private var filteredEmptyCard: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 26) {
            VStack(spacing: 10) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(palette.primary)

                Text("list.empty.title")
                    .font(.headline.weight(.bold))

                Button("filter.all") {
                    withAnimation(DesignMotion.snappy) {
                        viewModel.filter = .all
                    }
                }
                .buttonStyle(.glass)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Event Content & Routing

    @ViewBuilder
    private func eventDestination(id: UUID, path: Binding<[UUID]>) -> some View {
        if let event = viewModel.events.first(where: { $0.id == id }) {
            LiveDetailView(
                event: event,
                imageStore: imageStore,
                onEdit: { editorRoute = EditorRoute(event: event) },
                onDelete: { delete(event, id: id, path: path) }
            )
        } else {
            ContentUnavailableView("error.missing_live", systemImage: "exclamationmark.triangle")
        }
    }

    private func delete(_ event: LiveEvent, id: UUID, path: Binding<[UUID]>) {
        viewModel.delete(event, imageStore: imageStore)
        path.wrappedValue.removeAll { $0 == id }
        homePath.removeAll { $0 == id }
        schedulePath.removeAll { $0 == id }
    }

    @ViewBuilder
    private func eventContent(_ events: [LiveEvent]) -> some View {
        switch settings.homeDisplayStyle {
        case .card:
            HomeDashboardView(
                events: events,
                imageStore: imageStore,
                focusedEventID: $focusedEventID,
                onOpen: { homePath.append($0.id) },
                onEdit: { editorRoute = EditorRoute(event: $0) }
            )
            .transition(.opacity.combined(with: .scale(scale: 0.99)))
        case .list:
            eventList(events)
                .transition(.opacity.combined(with: .scale(scale: 0.99)))
        }
    }

    private func eventList(_ events: [LiveEvent]) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            LazyVStack(spacing: 10) {
                ForEach(events) { event in
                    EventLinkButton(
                        event: event,
                        onOpen: { homePath.append($0.id) },
                        onEdit: { editorRoute = EditorRoute(event: $0) }
                    ) {
                        LiveListRowView(
                            event: event,
                            imageStore: imageStore,
                            now: context.date
                        )
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 28)
        }
    }

    private func warningBanner(_ message: String) -> some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.footnote.weight(.medium))
            .foregroundStyle(ThemeSystem.warningColor)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                ThemeSystem.warningColor.opacity(0.10),
                in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                    .strokeBorder(ThemeSystem.warningColor.opacity(0.28), lineWidth: 1)
            }
    }
}

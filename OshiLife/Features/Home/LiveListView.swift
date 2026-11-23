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
            Tab("tab.home", systemImage: "sparkles", value: AppTab.home) {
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
                        ScrollView {
                            VStack(alignment: .leading, spacing: 18) {
                                if let startupWarning {
                                    warningBanner(startupWarning)
                                        .padding(.horizontal, 18)
                                }

                                stageSummaryBar
                                    .padding(.horizontal, 18)

                                StatusFilterRail(
                                    selection: $viewModel.filter,
                                    counts: statusCounts
                                )

                                if viewModel.filteredEvents.isEmpty {
                                    filteredEmptyCard
                                        .padding(.horizontal, 18)
                                        .padding(.top, 12)
                                } else {
                                    eventContent(viewModel.filteredEvents)
                                        .id(settings.homeDisplayStyle)
                                }
                            }
                            .padding(.top, 8)
                        }
                        .scrollIndicators(.hidden)
                        .refreshable { viewModel.load() }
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

    // MARK: - Stage Summary & Controls

    private var stageSummaryBar: some View {
        let now = Date.now
        let upcomingCount = LiveListViewModel.upcomingEvents(in: viewModel.events, now: now).count
        let attendedCount = LiveListViewModel.historicalEvents(in: viewModel.events).count
        let totalCount = viewModel.events.count

        return HStack(spacing: 10) {
            summaryStatChip(
                value: upcomingCount,
                label: "home.stats.upcoming",
                icon: "sparkles",
                tint: palette.primary,
                targetFilter: .planned
            )

            summaryStatChip(
                value: attendedCount,
                label: "home.stats.attended",
                icon: "checkmark.seal.fill",
                tint: ThemeSystem.successColor,
                targetFilter: .attended
            )

            summaryStatChip(
                value: totalCount,
                label: "home.stats.total",
                icon: "music.note.list",
                tint: palette.secondaryGlow,
                targetFilter: .all
            )
        }
    }

    private func summaryStatChip(
        value: Int,
        label: LocalizedStringKey,
        icon: String,
        tint: Color,
        targetFilter: LiveListViewModel.StatusFilter
    ) -> some View {
        let isSelected = viewModel.filter == targetFilter
        return Button {
            withAnimation(DesignMotion.snappy) {
                viewModel.filter = targetFilter
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: icon)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(tint)
                    Spacer()
                }

                Text("\(value)")
                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)

                Text(label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                    .fill(isSelected ? palette.background : palette.surface)
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                    .strokeBorder(
                        isSelected ? palette.border : palette.hairline,
                        lineWidth: isSelected ? 1.2 : 0.85
                    )
            }
            .shadow(color: palette.cardShadow.opacity(0.65), radius: 8, y: 3)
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
            Image(systemName: settings.homeDisplayStyle == .card ? "list.bullet" : "rectangle.stack.fill")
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

    // MARK: - Empty States

    private var emptyStageView: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let startupWarning {
                    warningBanner(startupWarning)
                        .padding(.horizontal, 18)
                        .padding(.top, 8)
                }

                Spacer(minLength: startupWarning == nil ? 36 : 12)

                OshiSurfaceCard(cornerRadius: DesignRadius.hero, padding: 28) {
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(palette.accentGradient.opacity(0.22))
                                .frame(width: 96, height: 96)
                                .blur(radius: 10)

                            Circle()
                                .fill(palette.background)
                                .frame(width: 78, height: 78)
                                .overlay {
                                    Circle()
                                        .strokeBorder(palette.border, lineWidth: 1.2)
                                }

                            Image(systemName: "sparkles")
                                .font(.system(size: 34, weight: .semibold))
                                .foregroundStyle(palette.accentGradient)
                                .symbolEffect(.pulse.byLayer)
                        }

                        VStack(spacing: 8) {
                            Text("list.empty.title")
                                .font(.title2.weight(.bold))
                                .multilineTextAlignment(.center)

                            Text("list.empty.message")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(3)
                        }

                        GlassEffectContainer(spacing: 12) {
                            VStack(spacing: 10) {
                                Button {
                                    editorRoute = EditorRoute(event: nil)
                                } label: {
                                    Label("live.create_manually", systemImage: "square.and.pencil")
                                        .font(.headline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 6)
                                }
                                .buttonStyle(.glassProminent)

                                Button {
                                    showsManualImport = true
                                } label: {
                                    Label("manual_import.title", systemImage: "square.and.arrow.down")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 4)
                                }
                                .buttonStyle(.glass)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 20)
            }
        }
        .scrollIndicators(.hidden)
    }

    private var filteredEmptyCard: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 26) {
            VStack(spacing: 10) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.system(size: 30, weight: .medium))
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
            .transition(.opacity.combined(with: .scale(scale: 0.98)))
        case .list:
            eventList(events)
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
    }

    private func eventList(_ events: [LiveEvent]) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            LazyVStack(spacing: 11) {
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
            .foregroundStyle(.orange)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .glassEffect(.regular.tint(.orange.opacity(0.16)), in: .rect(cornerRadius: 18))
    }
}

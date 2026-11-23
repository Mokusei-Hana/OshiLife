import PhotosUI
import SwiftUI

struct LiveEditorView: View {
    @Environment(\.oshiPalette) private var palette
    @Environment(AppSettings.self) private var settings: AppSettings?
    @Bindable var viewModel: LiveEditorViewModel
    let imageStore: ImageStore
    var duplicate: LiveEvent? = nil
    var onOpenDuplicate: (() -> Void)? = nil
    let onSaved: () -> Void
    let onCancel: () -> Void

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showsVenuePicker = false
    @State private var showsTicketEntry = false

    var body: some View {
        NavigationStack {
            ZStack {
                OshiCanvasBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if let duplicate {
                            duplicateBanner(duplicate)
                        }

                        if let warning = viewModel.importWarning {
                            importWarningBanner(warning)
                        }

                        coverSection

                        basicInfoSection

                        scheduleSection

                        locationSection

                        ticketSection

                        linksSection

                        notesSection

                        if !viewModel.validationMessages.isEmpty {
                            validationSection
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 36)
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollIndicators(.hidden)
            }
            .navigationTitle(viewModel.isEditing ? "editor.edit_title" : "editor.new_title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("common.save") {
                        if viewModel.save(imageStore: imageStore) != nil {
                            onSaved()
                        }
                    }
                    .fontWeight(.bold)
                    .disabled(!viewModel.canSave)
                }
            }
            .alert("common.error", isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("common.ok") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .sheet(isPresented: $showsVenuePicker) {
                VenuePickerView { selection in
                    viewModel.selectVenue(selection)
                }
            }
            .sheet(isPresented: $showsTicketEntry) {
                TicketEntryView { name, price, seatNumber, description in
                    viewModel.addTicketOption(
                        name: name,
                        price: price,
                        seatNumber: seatNumber,
                        description: description
                    )
                }
                .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Alert Banners

    private func duplicateBanner(_ duplicate: LiveEvent) -> some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 16, tinted: true) {
            VStack(alignment: .leading, spacing: 10) {
                Label("import.duplicate.title", systemImage: "doc.on.doc.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(palette.primary)

                Text("import.duplicate.message \(duplicate.title)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Button("import.duplicate.open") {
                    onOpenDuplicate?()
                }
                .buttonStyle(.glass)
            }
        }
    }

    private func importWarningBanner(_ warning: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(warning, systemImage: "exclamationmark.triangle.fill")
                .font(.footnote.weight(.medium))
                .foregroundStyle(ThemeSystem.warningColor)

            Button {
                Task { await viewModel.retryImportMetadata() }
            } label: {
                if viewModel.isRetryingMetadata {
                    ProgressView()
                } else {
                    Label("import.retry", systemImage: "arrow.clockwise")
                        .font(.footnote.weight(.semibold))
                }
            }
            .buttonStyle(.glass)
            .disabled(viewModel.isRetryingMetadata)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            ThemeSystem.warningColor.opacity(0.10),
            in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                .strokeBorder(ThemeSystem.warningColor.opacity(0.28), lineWidth: 1)
        }
    }

    // MARK: - Cover Poster Studio

    private var hasCoverImage: Bool {
        viewModel.coverImageData != nil
            || (!viewModel.removesExistingCover && viewModel.existingCoverPath != nil)
    }

    private var coverSection: some View {
        OshiFormSection(title: "field.cover", systemImage: "photo") {
            VStack(spacing: 12) {
                if hasCoverImage {
                    ZStack(alignment: .bottomTrailing) {
                        Group {
                            if let data = viewModel.coverImageData, let image = UIImage(data: data) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 210)
                                    .frame(maxWidth: .infinity)
                            } else {
                                CoverImageView(
                                    relativePath: viewModel.existingCoverPath,
                                    imageStore: imageStore,
                                    height: 210
                                )
                            }
                        }
                        .clipShape(.rect(cornerRadius: DesignRadius.medium, style: .continuous))

                        GlassEffectContainer(spacing: 8) {
                            HStack(spacing: 8) {
                                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                                    Label("cover.choose", systemImage: "photo.on.rectangle")
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                }
                                .glassEffect(.regular.interactive(), in: .capsule)

                                Button(role: .destructive) {
                                    withAnimation(DesignMotion.snappy) {
                                        viewModel.coverImageData = nil
                                        viewModel.removesExistingCover = true
                                        selectedPhoto = nil
                                    }
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.red)
                                        .padding(8)
                                }
                                .glassEffect(.regular.interactive(), in: .circle)
                                .accessibilityLabel(Text("cover.remove"))
                            }
                            .padding(12)
                        }
                    }
                } else {
                    let currentPalette = palette
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        VStack(spacing: 8) {
                            Image(systemName: "photo.badge.plus")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundStyle(currentPalette.primary)
                                .frame(width: 48, height: 48)
                                .background(currentPalette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(currentPalette.hairline, lineWidth: 1)
                                }

                            Text("cover.choose")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 140)
                        .background(
                            currentPalette.surfaceSubtle,
                            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                                .strokeBorder(
                                    currentPalette.hairline,
                                    style: StrokeStyle(lineWidth: 1, dash: [5, 5])
                                )
                        }
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.98))
                }
            }
            .onChange(of: selectedPhoto) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self) {
                        withAnimation(DesignMotion.snappy) {
                            viewModel.coverImageData = data
                            viewModel.removesExistingCover = false
                        }
                    }
                }
            }
        }
    }

    // MARK: - Basic Info

    private var basicInfoSection: some View {
        OshiFormSection(title: "editor.basic", systemImage: "text.alignleft") {
            VStack(alignment: .leading, spacing: 14) {
                OshiFieldRow("field.artist") {
                    TextField("field.artist", text: $viewModel.artistName)
                        .textContentType(.organizationName)
                }

                if let group = settings?.selectedOshiGroup,
                   viewModel.artistName.trimmingCharacters(in: .whitespacesAndNewlines) != group.name
                {
                    Button {
                        withAnimation(DesignMotion.snappy) {
                            viewModel.artistName = group.name
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "heart.fill")
                                .font(.caption2.weight(.bold))
                            Text(group.name)
                                .font(.caption.weight(.bold))
                                .lineLimit(1)
                        }
                        .foregroundStyle(palette.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(palette.background, in: .capsule)
                        .overlay {
                            Capsule()
                                .strokeBorder(palette.border, lineWidth: 0.9)
                        }
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.96))
                }

                OshiFieldRow("field.title") {
                    TextField("field.title", text: $viewModel.title, axis: .vertical)
                        .lineLimit(1...3)
                }

                OshiFieldRow("field.performers") {
                    TextField("field.performers", text: $viewModel.performersText, axis: .vertical)
                        .lineLimit(1...3)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("field.status")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        ForEach(LiveStatus.allCases) { status in
                            let isSelected = viewModel.status == status
                            let dotColor: Color = switch status {
                            case .planned: palette.primary
                            case .attended: ThemeSystem.successColor
                            case .cancelled: .secondary
                            }
                            Button {
                                withAnimation(DesignMotion.snappy) {
                                    viewModel.status = status
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(isSelected ? dotColor : dotColor.opacity(0.75))
                                        .frame(width: 6, height: 6)
                                    Text(status.localizedName)
                                        .font(.caption.weight(.bold))
                                        .lineLimit(1)
                                }
                                .foregroundStyle(isSelected ? palette.onInk : .primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    isSelected ? palette.ink : palette.surfaceSubtle,
                                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(isSelected ? Color.clear : palette.hairline, lineWidth: 0.75)
                                }
                            }
                            .buttonStyle(OshiPressButtonStyle(scale: 0.96))
                            .sensoryFeedback(.selection, trigger: viewModel.status)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Schedule

    private var scheduleSection: some View {
        OshiFormSection(title: "editor.schedule", systemImage: "calendar") {
            VStack(alignment: .leading, spacing: 14) {
                if let eventDate = viewModel.eventDate {
                    HStack {
                        DatePicker(
                            "field.date",
                            selection: Binding(
                                get: { eventDate },
                                set: { viewModel.eventDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                        .font(.subheadline.weight(.semibold))

                        Button(role: .destructive) {
                            withAnimation(DesignMotion.snappy) {
                                viewModel.eventDate = nil
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .accessibilityLabel(Text("field.date.clear"))
                    }
                } else {
                    Button {
                        withAnimation(DesignMotion.snappy) {
                            viewModel.eventDate = .now
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "calendar.badge.plus")
                                .foregroundStyle(palette.primary)
                            Text("field.date.choose")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous))
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.98))
                }

                Divider().overlay(palette.hairline)

                VStack(spacing: 10) {
                    Toggle("field.open_time.enabled", isOn: $viewModel.hasOpenTime.animation(DesignMotion.snappy))
                        .font(.subheadline.weight(.medium))

                    if viewModel.hasOpenTime {
                        DatePicker(
                            "field.open_time",
                            selection: $viewModel.openTime,
                            displayedComponents: .hourAndMinute
                        )
                        .font(.subheadline)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }

                Divider().overlay(palette.hairline)

                VStack(spacing: 10) {
                    Toggle("field.start_time.enabled", isOn: $viewModel.hasStartTime.animation(DesignMotion.snappy))
                        .font(.subheadline.weight(.medium))

                    if viewModel.hasStartTime {
                        DatePicker(
                            "field.start_time",
                            selection: $viewModel.startTime,
                            displayedComponents: .hourAndMinute
                        )
                        .font(.subheadline)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
            }
        }
    }

    // MARK: - Location

    private var locationSection: some View {
        OshiFormSection(title: "editor.location", systemImage: "mappin.and.ellipse") {
            if viewModel.venue.isEmpty && viewModel.address.isEmpty {
                Button {
                    showsVenuePicker = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "map.fill")
                        Text("venue.choose")
                            .font(.subheadline.weight(.bold))
                    }
                    .foregroundStyle(palette.onInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(palette.ink, in: .capsule)
                }
                .buttonStyle(OshiPressButtonStyle(scale: 0.98))
            } else {
                VStack(alignment: .leading, spacing: 12) {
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
                            Text(viewModel.venue)
                                .font(.subheadline.weight(.bold))
                            if !viewModel.address.isEmpty {
                                Text(viewModel.address)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    HStack(spacing: 8) {
                        Button("venue.change", systemImage: "map") {
                            showsVenuePicker = true
                        }
                        .buttonStyle(.glass)

                        Button("venue.clear", systemImage: "xmark", role: .destructive) {
                            withAnimation(DesignMotion.snappy) {
                                viewModel.clearVenue()
                            }
                        }
                        .buttonStyle(.glass)
                    }
                }
            }
        }
    }

    // MARK: - Tickets

    private var ticketSection: some View {
        OshiFormSection(title: "editor.tickets", systemImage: "ticket") {
            VStack(alignment: .leading, spacing: 12) {
                if viewModel.ticketOptions.isEmpty {
                    Text("ticket.empty")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Text("editor.tap_to_select_ticket")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    VStack(spacing: 8) {
                        ForEach(Array(viewModel.ticketOptions.enumerated()), id: \.element.id) { index, option in
                            let isSelected = viewModel.selectedTicketID == option.id
                            HStack(spacing: 10) {
                                Button {
                                    withAnimation(DesignMotion.snappy) {
                                        viewModel.selectedTicketID = isSelected ? nil : option.id
                                    }
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(isSelected ? palette.primary : .secondary)

                                        VStack(alignment: .leading, spacing: 2) {
                                            HStack(spacing: 6) {
                                                Text(option.name)
                                                    .font(.subheadline.weight(isSelected ? .bold : .medium))
                                                    .foregroundStyle(.primary)
                                                if let seat = option.seatNumber, !seat.isEmpty {
                                                    Text(seat)
                                                        .font(.system(.caption2, design: .monospaced, weight: .bold))
                                                        .foregroundStyle(palette.primary)
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(palette.background, in: .capsule)
                                                }
                                            }
                                            if let description = option.description, !description.isEmpty {
                                                Text(description)
                                                    .font(.caption2)
                                                    .foregroundStyle(.secondary)
                                            }
                                        }

                                        Spacer()

                                        if let price = option.price {
                                            Text("¥\(price.formatted())")
                                                .font(.system(.subheadline, design: .rounded, weight: .bold))
                                                .monospacedDigit()
                                                .foregroundStyle(isSelected ? palette.primary : .primary)
                                        }
                                    }
                                    .contentShape(.rect)
                                }
                                .buttonStyle(.plain)

                                Button(role: .destructive) {
                                    withAnimation(DesignMotion.snappy) {
                                        viewModel.removeTicketOptions(at: IndexSet(integer: index))
                                    }
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.body)
                                        .foregroundStyle(.red.opacity(0.8))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Text("common.delete"))
                            }
                            .padding(12)
                            .background(
                                isSelected ? palette.background : palette.surfaceSubtle,
                                in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                    .stroke(isSelected ? palette.border : palette.hairline, lineWidth: isSelected ? 1.1 : 0.75)
                            }
                        }
                    }
                }

                Button {
                    showsTicketEntry = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.caption.weight(.bold))
                        Text("ticket.add")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(palette.surfaceSubtle, in: .capsule)
                    .overlay {
                        Capsule()
                            .strokeBorder(palette.hairline, lineWidth: 0.9)
                    }
                }
                .buttonStyle(OshiPressButtonStyle(scale: 0.98))
            }
        }
    }

    // MARK: - Links

    private var linksSection: some View {
        OshiFormSection(title: "editor.links", systemImage: "link") {
            VStack(alignment: .leading, spacing: 14) {
                OshiFieldRow("field.ticket_url") {
                    TextField("field.ticket_url", text: $viewModel.ticketURLString)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                if !viewModel.ticketURLString.isEmpty, LiveEvent.validHTTPURL(viewModel.ticketURLString) == nil {
                    validationLabel("validation.ticket_url")
                }

                OshiFieldRow("field.source_url") {
                    TextField("field.source_url", text: $viewModel.sourceURLString)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                if !viewModel.sourceURLString.isEmpty, LiveEvent.validHTTPURL(viewModel.sourceURLString) == nil {
                    validationLabel("validation.source_url")
                }
            }
        }
    }

    // MARK: - Notes

    private var notesSection: some View {
        OshiFormSection(title: "field.notes", systemImage: "note.text") {
            TextEditor(text: $viewModel.notes)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 120)
                .padding(10)
                .background(
                    palette.surfaceSubtle,
                    in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                        .stroke(palette.hairline, lineWidth: 0.75)
                }
        }
    }

    // MARK: - Validation Summary

    private var validationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("validation.title")
                .font(.caption.weight(.bold))
                .foregroundStyle(ThemeSystem.errorColor)
                .padding(.horizontal, 4)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(viewModel.validationMessages, id: \.self) { message in
                    Label(message, systemImage: "exclamationmark.circle.fill")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(ThemeSystem.errorColor)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                ThemeSystem.errorColor.opacity(palette.colorScheme == .dark ? 0.14 : 0.08),
                in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                    .stroke(ThemeSystem.errorColor.opacity(0.28), lineWidth: 0.9)
            }
        }
    }

    private func validationLabel(_ key: LocalizedStringKey) -> some View {
        Label(key, systemImage: "exclamationmark.circle.fill")
            .font(.caption.weight(.medium))
            .foregroundStyle(ThemeSystem.errorColor)
    }
}

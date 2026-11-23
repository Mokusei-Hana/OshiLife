import SwiftUI
import UIKit

struct OshiGroupIconView: View {
    @Environment(\.oshiPalette) private var palette
    let group: OshiGroup?
    var size: CGFloat = 44
    var cornerRadius: CGFloat = 12

    var body: some View {
        Group {
            if let assetName = group?.iconAssetName,
               let uiImage = UIImage(named: assetName)
            {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(palette.hairline, lineWidth: 0.9)
                    }
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(palette.background)
                        .frame(width: size, height: size)
                        .overlay {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .strokeBorder(palette.border, lineWidth: 1)
                        }

                    Image(systemName: group == nil ? "sparkles" : "heart.fill")
                        .font(.system(size: size * 0.40, weight: .semibold))
                        .foregroundStyle(palette.primary)
                }
            }
        }
    }
}

struct OshiGroupPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.oshiPalette) private var palette
    @Bindable var settings: AppSettings

    @State private var searchText = ""
    @State private var showsCustomComposer = false
    @State private var customName = ""
    @State private var customAgency = ""
    @State private var customMembersText = ""
    @FocusState private var isCustomNameFocused: Bool

    private var effectiveColorScheme: ColorScheme {
        settings.appearance.colorScheme ?? colorScheme
    }

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var filteredCustomGroups: [OshiGroup] {
        guard !trimmedQuery.isEmpty else { return settings.customOshiGroups }
        return settings.customOshiGroups.filter { matches($0, query: trimmedQuery) }
    }

    private var filteredHeroinesGroups: [OshiGroup] {
        guard !trimmedQuery.isEmpty else { return OshiGroup.heroinesPresets }
        return OshiGroup.heroinesPresets.filter { matches($0, query: trimmedQuery) }
    }

    private var canSaveCustomGroup: Bool {
        !customName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                OshiCanvasBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        searchBar

                        customComposerSection

                        if !filteredCustomGroups.isEmpty {
                            groupSection(
                                title: "settings.oshi_group.custom_section",
                                systemImage: "sparkles",
                                groups: filteredCustomGroups,
                                allowsDelete: true
                            )
                        }

                        if !filteredHeroinesGroups.isEmpty {
                            groupSection(
                                title: "settings.oshi_group.heroines_section",
                                systemImage: "star.fill",
                                groups: filteredHeroinesGroups,
                                allowsDelete: false
                            )
                        }

                        if filteredCustomGroups.isEmpty && filteredHeroinesGroups.isEmpty {
                            emptySearchState
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
                    .padding(.bottom, 32)
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollIndicators(.hidden)
            }
            .navigationTitle("settings.oshi_group.picker_title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.close") {
                        dismiss()
                    }
                }
                if settings.selectedOshiGroup != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("settings.oshi_group.clear") {
                            withAnimation(DesignMotion.snappy) {
                                settings.selectOshiGroup(nil)
                            }
                            dismiss()
                        }
                        .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            TextField("settings.oshi_group.search_placeholder", text: $searchText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                .strokeBorder(palette.hairline, lineWidth: 1)
        }
    }

    // MARK: - Custom Group Composer

    private var customComposerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if showsCustomComposer {
                OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("settings.oshi_group.add_custom", systemImage: "plus.circle.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(palette.primary)
                            Spacer()
                            Button {
                                withAnimation(DesignMotion.snappy) {
                                    showsCustomComposer = false
                                    customName = ""
                                    customAgency = ""
                                    customMembersText = ""
                                }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                                    .padding(6)
                                    .background(palette.surfaceSubtle, in: .circle)
                            }
                            .buttonStyle(.plain)
                        }

                        TextField("settings.oshi_group.name_placeholder", text: $customName)
                            .focused($isCustomNameFocused)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                    .strokeBorder(palette.hairline, lineWidth: 0.9)
                            }

                        TextField("settings.oshi_group.agency_placeholder", text: $customAgency)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                    .strokeBorder(palette.hairline, lineWidth: 0.9)
                            }

                        TextField("settings.oshi_group.members_placeholder", text: $customMembersText)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                    .strokeBorder(palette.hairline, lineWidth: 0.9)
                            }

                        Button {
                            let parsedMembers = parseCustomMembers(customMembersText)
                            if settings.addCustomOshiGroup(
                                name: customName,
                                agency: customAgency,
                                members: parsedMembers
                            ) != nil {
                                customName = ""
                                customAgency = ""
                                customMembersText = ""
                                showsCustomComposer = false
                                dismiss()
                            }
                        } label: {
                            Text("settings.oshi_group.save_custom")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(palette.onAccent)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                                .background(
                                    canSaveCustomGroup ? palette.primary : palette.primary.opacity(0.35),
                                    in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                )
                        }
                        .buttonStyle(OshiPressButtonStyle(scale: 0.98))
                        .disabled(!canSaveCustomGroup)
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            } else {
                Button {
                    withAnimation(DesignMotion.snappy) {
                        showsCustomComposer = true
                    }
                    isCustomNameFocused = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "plus")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(palette.primary)
                            .frame(width: 28, height: 28)
                            .background(palette.background, in: .circle)

                        Text("settings.oshi_group.add_custom")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(palette.surface, in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                            .strokeBorder(palette.hairline, lineWidth: 1)
                    }
                }
                .buttonStyle(OshiPressButtonStyle(scale: 0.98))
            }
        }
    }

    // MARK: - Group Section

    private func groupSection(
        title: LocalizedStringKey,
        systemImage: String,
        groups: [OshiGroup],
        allowsDelete: Bool
    ) -> some View {
        OshiFormSection(title: title, systemImage: systemImage) {
            VStack(spacing: 8) {
                ForEach(groups) { group in
                    groupRow(group, allowsDelete: allowsDelete)
                }
            }
        }
    }

    private func groupRow(_ group: OshiGroup, allowsDelete: Bool) -> some View {
        let isSelected = settings.selectedOshiGroupID == group.id
        let memberColors = group.members.compactMap(\.color)

        return HStack(spacing: 10) {
            Button {
                withAnimation(DesignMotion.snappy) {
                    settings.selectOshiGroup(group)
                }
                dismiss()
            } label: {
                HStack(spacing: 12) {
                    OshiGroupIconView(group: group, size: 42, cornerRadius: 11)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(group.name)
                            .font(.subheadline.weight(isSelected ? .bold : .semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        HStack(spacing: 6) {
                            if !group.members.isEmpty {
                                Text("settings.oshi_group.member_count \(group.members.count)")
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(.secondary)
                            } else if let agency = group.agency, !agency.isEmpty {
                                Text(agency)
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(.secondary)
                            }

                            if !memberColors.isEmpty {
                                HStack(spacing: 3) {
                                    ForEach(Array(memberColors.prefix(9).enumerated()), id: \.offset) { _, color in
                                        Circle()
                                            .fill(color.swatchColor(for: effectiveColorScheme))
                                            .frame(width: 6, height: 6)
                                            .overlay {
                                                Circle().strokeBorder(Color.black.opacity(0.12), lineWidth: 0.4)
                                            }
                                    }
                                }
                            }
                        }

                        if !group.members.isEmpty {
                            Text(group.members.map(\.name).joined(separator: " / "))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 6)

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.body)
                            .foregroundStyle(palette.primary)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 9)
                .background(
                    isSelected ? palette.surfaceSubtle : Color.clear,
                    in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                        .strokeBorder(isSelected ? palette.border : Color.clear, lineWidth: 1)
                }
                .contentShape(.rect)
            }
            .buttonStyle(OshiPressButtonStyle(scale: 0.98))
            .sensoryFeedback(.selection, trigger: settings.selectedOshiGroupID)

            if allowsDelete {
                Button(role: .destructive) {
                    withAnimation(DesignMotion.snappy) {
                        settings.deleteCustomOshiGroup(id: group.id)
                    }
                } label: {
                    Image(systemName: "trash")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 34, height: 34)
                        .background(palette.surfaceSubtle, in: .circle)
                }
                .buttonStyle(OshiPressButtonStyle(scale: 0.94))
                .accessibilityLabel(Text("common.delete"))
            }
        }
    }

    private var emptySearchState: some View {
        OshiSurfaceCard(cornerRadius: DesignRadius.large, padding: 20) {
            VStack(spacing: 10) {
                Text("settings.oshi_group.no_results")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                Button {
                    customName = trimmedQuery
                    withAnimation(DesignMotion.snappy) {
                        showsCustomComposer = true
                    }
                    isCustomNameFocused = true
                } label: {
                    Label("settings.oshi_group.create_from_search \(trimmedQuery)", systemImage: "plus.circle.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(palette.primary)
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func matches(_ group: OshiGroup, query: String) -> Bool {
        if group.name.localizedCaseInsensitiveContains(query) {
            return true
        }
        if let agency = group.agency, agency.localizedCaseInsensitiveContains(query) {
            return true
        }
        return group.members.contains { $0.name.localizedCaseInsensitiveContains(query) }
    }

    private func parseCustomMembers(_ raw: String) -> [OshiMember] {
        let separators = CharacterSet(charactersIn: ",，、/\n")
        return raw
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { OshiMember(name: $0) }
    }
}

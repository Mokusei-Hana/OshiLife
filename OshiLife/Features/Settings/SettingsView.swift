import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.oshiPalette) private var palette
    @Bindable var settings: AppSettings
    private let versionInfo: AppVersionInfo
    @State private var showsOshiGroupPicker = false

    init(settings: AppSettings, versionInfo: AppVersionInfo = AppVersionInfo()) {
        self.settings = settings
        self.versionInfo = versionInfo
    }

    private var effectiveColorScheme: ColorScheme {
        settings.appearance.colorScheme ?? colorScheme
    }

    var body: some View {
        ZStack {
            OshiCanvasBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    oshiGroupHeroCard

                    accentColorSection

                    appearanceSection

                    homeDisplaySection

                    languageSection

                    aboutSection
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("settings.title")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showsOshiGroupPicker) {
            OshiGroupPickerSheet(settings: settings)
        }
    }

    // MARK: - Oshi Group Card

    private var oshiGroupHeroCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("settings.oshi_group.section")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            VStack(alignment: .leading, spacing: 0) {
                Button {
                    showsOshiGroupPicker = true
                } label: {
                    HStack(alignment: .center, spacing: 14) {
                        OshiGroupIconView(
                            group: settings.selectedOshiGroup,
                            size: 52,
                            cornerRadius: 15
                        )

                        VStack(alignment: .leading, spacing: 4) {
                            if let group = settings.selectedOshiGroup {
                                HStack(spacing: 6) {
                                    if let agency = group.agency, !agency.isEmpty {
                                        Text(agency)
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .tracking(0.8)
                                            .foregroundStyle(palette.primary)
                                    }

                                    if let member = settings.selectedOshiMember {
                                        Text("· \(member.name)")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                    }
                                }

                                Text(group.name)
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                            } else {
                                Text("settings.oshi_group.unset_title")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(.primary)

                                Text("settings.oshi_group.unset_subtitle")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }

                        Spacer(minLength: 8)

                        HStack(spacing: 4) {
                            Text(settings.selectedOshiGroup == nil ? "settings.oshi_group.select" : "settings.oshi_group.change")
                                .font(.caption.weight(.bold))
                            Image(systemName: "chevron.right")
                                .font(.caption2.weight(.bold))
                        }
                        .foregroundStyle(palette.primary)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(palette.background, in: .capsule)
                        .overlay {
                            Capsule()
                                .strokeBorder(palette.border, lineWidth: 0.9)
                        }
                    }
                    .padding(16)
                    .contentShape(.rect)
                }
                .buttonStyle(OshiPressButtonStyle(scale: 0.985))

                if let group = settings.selectedOshiGroup, !group.members.isEmpty {
                    Divider()
                        .overlay(palette.hairline)
                        .padding(.horizontal, 16)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Text("settings.oshi_group.members_label")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.secondary)
                            Spacer()
                            if let member = settings.selectedOshiMember {
                                Text(member.name)
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(palette.primary)
                            }
                        }
                        .padding(.horizontal, 16)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(group.members) { member in
                                    memberChip(member)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 12)
                }
            }
            .background(
                palette.surface,
                in: RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                    .strokeBorder(palette.hairline, lineWidth: 1)
            }
            .shadow(color: palette.cardShadow, radius: 10, y: 3)
            .animation(DesignMotion.snappy, value: settings.selectedOshiGroupID)
            .animation(DesignMotion.snappy, value: settings.selectedOshiMemberID)
            .animation(DesignMotion.snappy, value: settings.accentColorMode)
            .animation(DesignMotion.snappy, value: settings.oshiColor)
        }
    }

    private func memberChip(_ member: OshiMember) -> some View {
        let isSelected = settings.selectedOshiMemberID == member.id
        let swatch = member.color?.swatchColor(for: effectiveColorScheme)

        return Button {
            withAnimation(DesignMotion.snappy) {
                if isSelected {
                    settings.selectOshiMember(nil, applyMemberColor: false)
                } else {
                    settings.selectOshiMember(member, applyMemberColor: true)
                }
            }
        } label: {
            HStack(spacing: 6) {
                if let swatch {
                    Circle()
                        .fill(swatch)
                        .frame(width: 8, height: 8)
                        .overlay {
                            Circle().strokeBorder(Color.black.opacity(0.14), lineWidth: 0.5)
                        }
                }

                Text(member.name)
                    .font(.caption.weight(isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? palette.onAccent : .primary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(
                isSelected ? palette.primary : palette.surfaceSubtle,
                in: .capsule
            )
            .overlay {
                Capsule()
                    .strokeBorder(isSelected ? Color.clear : palette.hairline, lineWidth: 0.85)
            }
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.96))
        .sensoryFeedback(.selection, trigger: settings.selectedOshiMemberID)
    }

    // MARK: - Accent / Oshi Color Swatch Studio

    private var accentColorSection: some View {
        OshiFormSection(title: "settings.accent_color_mode", systemImage: "paintpalette") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 6) {
                    ForEach(AccentColorMode.allCases) { mode in
                        let isSelected = settings.accentColorMode == mode
                        Button {
                            withAnimation(DesignMotion.snappy) {
                                settings.accentColorMode = mode
                            }
                        } label: {
                            Text(mode.title)
                                .font(.caption.weight(.bold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .foregroundStyle(isSelected ? palette.onAccent : .secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .padding(.horizontal, 6)
                                .background(
                                    isSelected ? palette.primary : palette.surfaceSubtle,
                                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                )
                        }
                        .buttonStyle(OshiPressButtonStyle(scale: 0.97))
                        .sensoryFeedback(.selection, trigger: settings.accentColorMode)
                    }
                }

                if settings.accentColorMode == .oshiColor {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                        spacing: 10
                    ) {
                        ForEach(OshiColor.allCases) { oshiColor in
                            oshiColorTile(oshiColor)
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                if settings.accentColorMode == .custom {
                    ColorPicker(
                        selection: Binding(
                            get: { settings.customAccentColor.color },
                            set: { settings.customAccentColor = AccentColorValue(color: $0) }
                        ),
                        supportsOpacity: false
                    ) {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(settings.customAccentColor.color)
                                .frame(width: 22, height: 22)
                                .overlay {
                                    Circle().stroke(palette.hairline, lineWidth: 1)
                                }
                            Text("settings.accent.custom_color")
                                .font(.subheadline.weight(.medium))
                        }
                    }
                    .padding(12)
                    .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous))
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    private func oshiColorTile(_ oshiColor: OshiColor) -> some View {
        let isSelected = settings.oshiColor == oshiColor
        let swatch = oshiColor.swatchColor(for: effectiveColorScheme)

        return Button {
            withAnimation(DesignMotion.snappy) {
                settings.oshiColor = oshiColor
            }
        } label: {
            VStack(spacing: 7) {
                ZStack {
                    Circle()
                        .fill(swatch)
                        .frame(width: 30, height: 30)
                        .overlay {
                            Circle()
                                .strokeBorder(Color.black.opacity(0.08), lineWidth: 0.75)
                        }

                    if isSelected {
                        Circle()
                            .strokeBorder(palette.primary, lineWidth: 2)
                            .frame(width: 38, height: 38)

                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .black))
                            .foregroundStyle((oshiColor == .white || oshiColor == .yellow) ? .black : .white)
                    }
                }
                .frame(height: 40)

                Text(oshiColor.displayName)
                    .font(.caption2.weight(isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? .primary : .secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                isSelected ? palette.surfaceSubtle : Color.clear,
                in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                    .strokeBorder(isSelected ? palette.hairline : Color.clear, lineWidth: 1)
            }
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.95))
        .sensoryFeedback(.selection, trigger: settings.oshiColor)
    }

    // MARK: - Appearance Cards

    private var appearanceSection: some View {
        OshiFormSection(title: "settings.appearance.section", systemImage: "circle.lefthalf.filled") {
            HStack(spacing: 10) {
                ForEach(AppAppearance.allCases) { appearance in
                    let isSelected = settings.appearance == appearance
                    Button {
                        withAnimation(DesignMotion.snappy) {
                            settings.appearance = appearance
                        }
                    } label: {
                        VStack(spacing: 8) {
                            appearancePreviewThumbnail(appearance)
                                .frame(height: 50)
                                .clipShape(.rect(cornerRadius: 10, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .strokeBorder(isSelected ? palette.primary : palette.hairline, lineWidth: isSelected ? 2 : 0.85)
                                }

                            Text(appearance.title)
                                .font(.caption.weight(isSelected ? .bold : .medium))
                                .foregroundStyle(isSelected ? .primary : .secondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(6)
                        .background(
                            isSelected ? palette.surfaceSubtle : Color.clear,
                            in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                        )
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.96))
                    .sensoryFeedback(.selection, trigger: settings.appearance)
                }
            }
        }
    }

    @ViewBuilder
    private func appearancePreviewThumbnail(_ appearance: AppAppearance) -> some View {
        switch appearance {
        case .light:
            ZStack {
                Color(red: 0.980, green: 0.969, blue: 0.957)
                VStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 3).fill(palette.primary).frame(width: 28, height: 8)
                    RoundedRectangle(cornerRadius: 3).fill(Color.black.opacity(0.12)).frame(width: 44, height: 6)
                }
            }
        case .dark:
            ZStack {
                Color(red: 0.075, green: 0.067, blue: 0.078)
                VStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 3).fill(palette.primary).frame(width: 28, height: 8)
                    RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.18)).frame(width: 44, height: 6)
                }
            }
        case .system:
            HStack(spacing: 0) {
                Color(red: 0.980, green: 0.969, blue: 0.957)
                Color(red: 0.075, green: 0.067, blue: 0.078)
            }
            .overlay {
                Circle()
                    .fill(palette.primary)
                    .frame(width: 14, height: 14)
            }
        }
    }

    // MARK: - Home Display Style

    private var homeDisplaySection: some View {
        OshiFormSection(title: "settings.home.section", systemImage: "rectangle.grid.1x2") {
            HStack(spacing: 10) {
                ForEach(HomeDisplayStyle.allCases) { style in
                    let isSelected = settings.homeDisplayStyle == style
                    Button {
                        withAnimation(DesignMotion.snappy) {
                            settings.homeDisplayStyle = style
                        }
                    } label: {
                        VStack(spacing: 9) {
                            displayStyleWireframe(style, isSelected: isSelected)
                                .frame(height: 54)

                            HStack(spacing: 5) {
                                Image(systemName: style.systemImage)
                                    .font(.caption.weight(.bold))
                                Text(style.title)
                                    .font(.subheadline.weight(isSelected ? .bold : .medium))
                            }
                            .foregroundStyle(isSelected ? .primary : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(
                            isSelected ? palette.surfaceSubtle : Color.clear,
                            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                                .strokeBorder(isSelected ? palette.primary : palette.hairline, lineWidth: isSelected ? 1.6 : 0.85)
                        }
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.96))
                    .sensoryFeedback(.selection, trigger: settings.homeDisplayStyle)
                }
            }
        }
    }

    @ViewBuilder
    private func displayStyleWireframe(_ style: HomeDisplayStyle, isSelected: Bool) -> some View {
        let accent = isSelected ? palette.primary : Color.secondary.opacity(0.45)
        switch style {
        case .card:
            HStack(spacing: 5) {
                RoundedRectangle(cornerRadius: 5).fill(Color.secondary.opacity(0.18)).frame(width: 12, height: 38)
                RoundedRectangle(cornerRadius: 6).fill(accent.opacity(0.85)).frame(width: 38, height: 46)
                RoundedRectangle(cornerRadius: 5).fill(Color.secondary.opacity(0.18)).frame(width: 12, height: 38)
            }
        case .list:
            VStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 2).fill(accent).frame(width: 3, height: 12)
                        RoundedRectangle(cornerRadius: 3).fill(Color.secondary.opacity(0.25)).frame(width: 48, height: 8)
                    }
                }
            }
        }
    }

    // MARK: - Language

    private var languageSection: some View {
        OshiFormSection(title: "settings.language.section", systemImage: "globe") {
            VStack(spacing: 6) {
                ForEach(AppLanguage.allCases) { language in
                    let isSelected = settings.language == language
                    Button {
                        withAnimation(DesignMotion.snappy) {
                            settings.language = language
                        }
                    } label: {
                        HStack {
                            Text(language.title)
                                .font(.subheadline.weight(isSelected ? .bold : .medium))
                                .foregroundStyle(.primary)
                            Spacer()
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.black))
                                    .foregroundStyle(palette.primary)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            isSelected ? palette.surfaceSubtle : Color.clear,
                            in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                        )
                        .contentShape(.rect)
                    }
                    .buttonStyle(OshiPressButtonStyle(scale: 0.98))
                    .sensoryFeedback(.selection, trigger: settings.language)
                }
            }
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        OshiFormSection(title: "settings.about.section", systemImage: "info.circle") {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(palette.primary)
                        .frame(width: 42, height: 42)
                        .overlay {
                            Image(systemName: "ticket.fill")
                                .font(.body.weight(.bold))
                                .foregroundStyle(palette.onAccent)
                        }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(versionInfo.applicationName)
                            .font(.headline.weight(.bold))
                        Text("v\(versionInfo.version) (\(versionInfo.build))")
                            .font(.system(.caption, design: .monospaced, weight: .medium))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }

                Divider().overlay(palette.hairline)

                Link(destination: ProjectLinks.github) {
                    aboutLinkRow(
                        title: "settings.github",
                        systemImage: "chevron.left.forwardslash.chevron.right"
                    )
                }

                Link(destination: ProjectLinks.feedback) {
                    aboutLinkRow(
                        title: "settings.feedback",
                        systemImage: "bubble.left.and.bubble.right"
                    )
                }
            }
        }
    }

    private func aboutLinkRow(title: LocalizedStringKey, systemImage: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.primary)
                .frame(width: 24)
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
            Spacer()
            Image(systemName: "arrow.up.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 5)
        .contentShape(.rect)
    }
}

private enum ProjectLinks {
    static let github = URL(string: "https://github.com/Mokusei-Hana/OshiLife")!
    static let feedback = URL(string: "https://github.com/Mokusei-Hana/OshiLife/issues")!
}

private extension HomeDisplayStyle {
    var title: LocalizedStringResource {
        switch self {
        case .card: "display_mode.card"
        case .list: "display_mode.list"
        }
    }

    var systemImage: String {
        switch self {
        case .card: "rectangle.grid.1x2"
        case .list: "list.bullet"
        }
    }
}

private extension AccentColorMode {
    var title: LocalizedStringResource {
        switch self {
        case .oshiLifeDefault: "settings.accent.default"
        case .oshiColor: "settings.accent.oshi"
        case .custom: "settings.accent.custom"
        }
    }
}

private extension AppAppearance {
    var title: LocalizedStringResource {
        switch self {
        case .system: "settings.appearance.system"
        case .light: "settings.appearance.light"
        case .dark: "settings.appearance.dark"
        }
    }
}

private extension AppLanguage {
    var title: LocalizedStringResource {
        switch self {
        case .system: "settings.language.system"
        case .japanese: "settings.language.japanese"
        case .simplifiedChinese: "settings.language.simplified_chinese"
        }
    }
}

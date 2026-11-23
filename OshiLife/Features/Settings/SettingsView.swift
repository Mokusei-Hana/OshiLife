import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.oshiPalette) private var palette
    @Bindable var settings: AppSettings
    private let versionInfo: AppVersionInfo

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
                    liveThemePreviewCard

                    accentColorSection

                    appearanceSection

                    homeDisplaySection

                    languageSection

                    aboutSection
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("settings.title")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Live Theme Preview Card

    private var liveThemePreviewCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "wand.and.stars")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(palette.primary)
                Text("settings.preview.title")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ZStack(alignment: .topLeading) {
                    LinearGradient(
                        colors: [
                            palette.primary,
                            palette.secondaryGlow,
                            palette.primary.opacity(0.65)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 112)

                    Circle()
                        .fill(Color.white.opacity(0.24))
                        .frame(width: 140, height: 140)
                        .blur(radius: 30)
                        .offset(x: -24, y: -30)

                    HStack(alignment: .center, spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("settings.preview.sample_artist")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .glassEffect(.regular.tint(.black.opacity(0.22)), in: .capsule)

                            Text("settings.preview.sample_event")
                                .font(.headline.weight(.heavy))
                                .foregroundStyle(.white)
                                .lineLimit(1)

                            HStack(spacing: 5) {
                                Image(systemName: "mappin.and.ellipse")
                                    .font(.caption2)
                                Text("settings.preview.sample_venue")
                                    .font(.caption.weight(.medium))
                            }
                            .foregroundStyle(.white.opacity(0.9))
                        }

                        Spacer()

                        VStack(spacing: 2) {
                            Text("3d 12h")
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(.white)
                            Image(systemName: "sparkles")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white.opacity(0.9))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.tint(.black.opacity(0.24)), in: .rect(cornerRadius: 16))
                    }
                    .padding(16)
                }
            }
            .clipShape(.rect(cornerRadius: DesignRadius.large, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.large, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.26), lineWidth: 1)
            }
            .shadow(color: palette.primary.opacity(0.28), radius: 18, y: 8)
            .animation(DesignMotion.smooth, value: settings.accentColorMode)
            .animation(DesignMotion.smooth, value: settings.oshiColor)
        }
    }

    // MARK: - Accent / Oshi Penlight Color Studio

    private var accentColorSection: some View {
        OshiFormSection(title: "settings.accent_color_mode", systemImage: "paintpalette.fill") {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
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
                                .foregroundStyle(isSelected ? palette.onAccent : .primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 6)
                                .background {
                                    if isSelected {
                                        RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                            .fill(palette.accentGradient)
                                    } else {
                                        RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                            .fill(
                                                palette.colorScheme == .dark
                                                    ? Color.white.opacity(0.06)
                                                    : Color.black.opacity(0.04)
                                            )
                                    }
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                                        .stroke(isSelected ? Color.clear : palette.hairline, lineWidth: 0.75)
                                }
                        }
                        .buttonStyle(OshiPressButtonStyle(scale: 0.96))
                        .sensoryFeedback(.selection, trigger: settings.accentColorMode)
                    }
                }

                if settings.accentColorMode == .oshiColor {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3),
                        spacing: 12
                    ) {
                        ForEach(OshiColor.allCases) { oshiColor in
                            oshiColorOrb(oshiColor)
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
                                .frame(width: 24, height: 24)
                                .overlay {
                                    Circle().stroke(.white.opacity(0.5), lineWidth: 1.5)
                                }
                            Text("settings.accent.custom_color")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    .padding(12)
                    .background(
                        palette.colorScheme == .dark ? Color.white.opacity(0.05) : Color.black.opacity(0.03),
                        in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    private func oshiColorOrb(_ oshiColor: OshiColor) -> some View {
        let isSelected = settings.oshiColor == oshiColor
        let swatch = oshiColor.swatchColor(for: effectiveColorScheme)
        let primary = oshiColor.primaryColor(for: effectiveColorScheme)

        return Button {
            withAnimation(DesignMotion.bouncy) {
                settings.oshiColor = oshiColor
            }
        } label: {
            VStack(spacing: 7) {
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(swatch.opacity(0.32))
                            .frame(width: 48, height: 48)
                            .blur(radius: 6)
                    }

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [swatch, oshiColor.secondaryGlowColor(for: effectiveColorScheme)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 36, height: 36)
                        .overlay {
                            Circle()
                                .strokeBorder(
                                    Color.white.opacity(isSelected ? 0.9 : 0.45),
                                    lineWidth: isSelected ? 2.5 : 1
                                )
                        }
                        .shadow(color: primary.opacity(isSelected ? 0.45 : 0.16), radius: isSelected ? 8 : 3, y: 2)

                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.caption.weight(.black))
                            .foregroundStyle(
                                (oshiColor == .white || oshiColor == .yellow) ? .black : .white
                            )
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(height: 46)

                Text(oshiColor.displayName)
                    .font(.caption2.weight(isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? .primary : .secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                isSelected
                    ? primary.opacity(effectiveColorScheme == .dark ? 0.16 : 0.09)
                    : Color.clear,
                in: RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: DesignRadius.small, style: .continuous)
                    .stroke(isSelected ? primary.opacity(0.45) : Color.clear, lineWidth: 1)
            }
        }
        .buttonStyle(OshiPressButtonStyle(scale: 0.94))
        .sensoryFeedback(.selection, trigger: settings.oshiColor)
    }

    // MARK: - Appearance Mode Cards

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
                        VStack(spacing: 9) {
                            appearancePreviewThumbnail(appearance)
                                .frame(height: 54)
                                .clipShape(.rect(cornerRadius: 12, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(isSelected ? palette.primary : palette.hairline, lineWidth: isSelected ? 2 : 0.85)
                                }

                            HStack(spacing: 4) {
                                Image(systemName: appearance.systemImage)
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(isSelected ? palette.primary : .secondary)
                                Text(appearance.title)
                                    .font(.caption.weight(isSelected ? .bold : .medium))
                                    .foregroundStyle(isSelected ? .primary : .secondary)
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(8)
                        .background(
                            isSelected ? palette.background : Color.clear,
                            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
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
                Color(red: 0.96, green: 0.96, blue: 0.98)
                VStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 4).fill(palette.primary.opacity(0.8)).frame(width: 34, height: 10)
                    RoundedRectangle(cornerRadius: 4).fill(Color.black.opacity(0.10)).frame(width: 46, height: 7)
                }
            }
        case .dark:
            ZStack {
                Color(red: 0.08, green: 0.08, blue: 0.13)
                VStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 4).fill(palette.primary).frame(width: 34, height: 10)
                    RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.18)).frame(width: 46, height: 7)
                }
            }
        case .system:
            HStack(spacing: 0) {
                Color(red: 0.96, green: 0.96, blue: 0.98)
                Color(red: 0.08, green: 0.08, blue: 0.13)
            }
            .overlay {
                Circle()
                    .fill(palette.accentGradient)
                    .frame(width: 18, height: 18)
                    .overlay {
                        Circle().stroke(.white.opacity(0.65), lineWidth: 1.5)
                    }
            }
        }
    }

    // MARK: - Home Display Style Cards

    private var homeDisplaySection: some View {
        OshiFormSection(title: "settings.home.section", systemImage: "rectangle.grid.1x2.fill") {
            HStack(spacing: 12) {
                ForEach(HomeDisplayStyle.allCases) { style in
                    let isSelected = settings.homeDisplayStyle == style
                    Button {
                        withAnimation(DesignMotion.snappy) {
                            settings.homeDisplayStyle = style
                        }
                    } label: {
                        VStack(spacing: 10) {
                            displayStyleWireframe(style, isSelected: isSelected)
                                .frame(height: 62)

                            HStack(spacing: 6) {
                                Image(systemName: style.systemImage)
                                    .font(.caption.weight(.bold))
                                Text(style.title)
                                    .font(.subheadline.weight(isSelected ? .bold : .medium))
                            }
                            .foregroundStyle(isSelected ? palette.primary : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(
                            isSelected ? palette.background : palette.colorScheme == .dark ? Color.white.opacity(0.04) : Color.black.opacity(0.03),
                            in: RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: DesignRadius.medium, style: .continuous)
                                .stroke(isSelected ? palette.border : palette.hairline, lineWidth: isSelected ? 1.4 : 0.85)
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
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 6).fill(accent.opacity(0.22)).frame(width: 14, height: 42)
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 6).fill(accent.opacity(0.75)).frame(height: 30)
                    RoundedRectangle(cornerRadius: 3).fill(accent.opacity(0.32)).frame(height: 10)
                }
                .frame(width: 44)
                RoundedRectangle(cornerRadius: 6).fill(accent.opacity(0.22)).frame(width: 14, height: 42)
            }
        case .list:
            VStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { _ in
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 4).fill(accent.opacity(0.7)).frame(width: 14, height: 14)
                        RoundedRectangle(cornerRadius: 3).fill(accent.opacity(0.3)).frame(width: 46, height: 9)
                    }
                }
            }
        }
    }

    // MARK: - Language Section

    private var languageSection: some View {
        OshiFormSection(title: "settings.language.section", systemImage: "globe") {
            VStack(spacing: 8) {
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
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(palette.primary)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(
                            isSelected ? palette.background : Color.clear,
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

    // MARK: - About Section

    private var aboutSection: some View {
        OshiFormSection(title: "settings.about.section", systemImage: "sparkles") {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(palette.accentGradient)
                            .frame(width: 46, height: 46)
                        Image(systemName: "sparkles")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(palette.onAccent)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(versionInfo.applicationName)
                            .font(.headline.weight(.bold))
                        Text("v\(versionInfo.version) (\(versionInfo.build))")
                            .font(.caption.weight(.medium))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(.bottom, 4)

                Divider()
                    .overlay(palette.hairline)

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
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.primary)
                .frame(width: 28)
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
            Spacer()
            Image(systemName: "arrow.up.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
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

    var systemImage: String {
        switch self {
        case .system: "iphone"
        case .light: "sun.max.fill"
        case .dark: "moon.stars.fill"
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

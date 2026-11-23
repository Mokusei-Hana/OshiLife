import Observation
import SwiftUI

enum AccentColorMode: String, CaseIterable, Identifiable {
    case oshiLifeDefault
    case oshiColor
    case custom

    var id: String { rawValue }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case japanese
    case simplifiedChinese

    var id: String { rawValue }

    var locale: Locale? {
        switch self {
        case .system: nil
        case .japanese: Locale(identifier: "ja")
        case .simplifiedChinese: Locale(identifier: "zh-Hans")
        }
    }
}

enum HomeDisplayStyle: String, CaseIterable, Identifiable {
    case card
    case list

    var id: String { rawValue }
}

@Observable
final class AppSettings {
    private enum Key {
        static let accentColorMode = "settings.accentColorMode"
        static let appearance = "settings.appearance"
        static let customAccentColor = "settings.customAccentColor"
        static let homeDisplayStyle = "settings.homeDisplayStyle"
        static let language = "settings.language"
        static let oshiColor = "settings.oshiColor"
        static let selectedOshiGroupID = "settings.selectedOshiGroupID"
        static let selectedOshiMemberID = "settings.selectedOshiMemberID"
        static let customOshiGroups = "settings.customOshiGroups"
        static let legacyHomeDisplayStyle = "eventDisplayMode"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var accentColorMode: AccentColorMode {
        didSet { defaults.set(accentColorMode.rawValue, forKey: Key.accentColorMode) }
    }

    var appearance: AppAppearance {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }

    var customAccentColor: AccentColorValue {
        didSet {
            if let data = try? JSONEncoder().encode(customAccentColor) {
                defaults.set(data, forKey: Key.customAccentColor)
            }
        }
    }

    var oshiColor: OshiColor {
        didSet { defaults.set(oshiColor.rawValue, forKey: Key.oshiColor) }
    }

    var selectedOshiGroupID: String? {
        didSet {
            if let selectedOshiGroupID {
                defaults.set(selectedOshiGroupID, forKey: Key.selectedOshiGroupID)
            } else {
                defaults.removeObject(forKey: Key.selectedOshiGroupID)
            }
        }
    }

    var selectedOshiMemberID: String? {
        didSet {
            if let selectedOshiMemberID {
                defaults.set(selectedOshiMemberID, forKey: Key.selectedOshiMemberID)
            } else {
                defaults.removeObject(forKey: Key.selectedOshiMemberID)
            }
        }
    }

    var customOshiGroups: [OshiGroup] {
        didSet {
            if let data = try? JSONEncoder().encode(customOshiGroups) {
                defaults.set(data, forKey: Key.customOshiGroups)
            }
        }
    }

    var allOshiGroups: [OshiGroup] {
        customOshiGroups + OshiGroup.allPresets
    }

    var selectedOshiGroup: OshiGroup? {
        guard let selectedOshiGroupID else { return nil }
        return allOshiGroups.first { $0.id == selectedOshiGroupID }
    }

    var selectedOshiMember: OshiMember? {
        guard let selectedOshiMemberID, let group = selectedOshiGroup else { return nil }
        return group.members.first { $0.id == selectedOshiMemberID }
    }

    var homeDisplayStyle: HomeDisplayStyle {
        didSet { defaults.set(homeDisplayStyle.rawValue, forKey: Key.homeDisplayStyle) }
    }

    var language: AppLanguage {
        didSet { defaults.set(language.rawValue, forKey: Key.language) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        accentColorMode = AccentColorMode(
            rawValue: defaults.string(forKey: Key.accentColorMode) ?? ""
        ) ?? .oshiLifeDefault
        appearance = AppAppearance(
            rawValue: defaults.string(forKey: Key.appearance) ?? ""
        ) ?? .system
        customAccentColor = defaults.data(forKey: Key.customAccentColor)
            .flatMap { try? JSONDecoder().decode(AccentColorValue.self, from: $0) }
            .flatMap { $0.isValid ? $0 : nil }
            ?? .oshiLifeDefault
        oshiColor = OshiColor(
            rawValue: defaults.string(forKey: Key.oshiColor) ?? ""
        ) ?? .purple
        let loadedCustomGroups = defaults.data(forKey: Key.customOshiGroups)
            .flatMap { try? JSONDecoder().decode([OshiGroup].self, from: $0) }
            ?? []
        customOshiGroups = loadedCustomGroups
        let storedGroupID = defaults.string(forKey: Key.selectedOshiGroupID)
        let availableGroups = loadedCustomGroups + OshiGroup.allPresets
        let matchedGroup = availableGroups.first { $0.id == storedGroupID }
        selectedOshiGroupID = matchedGroup?.id
        let storedMemberID = defaults.string(forKey: Key.selectedOshiMemberID)
        if let matchedGroup,
           let storedMemberID,
           matchedGroup.members.contains(where: { $0.id == storedMemberID })
        {
            selectedOshiMemberID = storedMemberID
        } else {
            selectedOshiMemberID = nil
        }
        homeDisplayStyle = HomeDisplayStyle(
            rawValue: defaults.string(forKey: Key.homeDisplayStyle)
                ?? defaults.string(forKey: Key.legacyHomeDisplayStyle)
                ?? ""
        ) ?? .card
        language = AppLanguage(
            rawValue: defaults.string(forKey: Key.language) ?? ""
        ) ?? .system

        if defaults.object(forKey: Key.homeDisplayStyle) == nil {
            defaults.set(homeDisplayStyle.rawValue, forKey: Key.homeDisplayStyle)
        }
    }

    @discardableResult
    func addCustomOshiGroup(
        name: String,
        agency: String? = nil,
        accentHint: OshiColor? = nil,
        members: [OshiMember] = []
    ) -> OshiGroup? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return nil }

        let trimmedAgency = agency?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedAgency = (trimmedAgency?.isEmpty == false) ? trimmedAgency : nil

        let group = OshiGroup(
            name: trimmedName,
            agency: normalizedAgency,
            accentHint: accentHint,
            isPreset: false,
            members: members
        )
        customOshiGroups.insert(group, at: 0)
        selectedOshiGroupID = group.id
        selectedOshiMemberID = nil
        return group
    }

    func deleteCustomOshiGroup(id: String) {
        customOshiGroups.removeAll { $0.id == id }
        if selectedOshiGroupID == id {
            selectedOshiGroupID = nil
            selectedOshiMemberID = nil
        }
    }

    func selectOshiGroup(_ group: OshiGroup?) {
        let changed = selectedOshiGroupID != group?.id
        selectedOshiGroupID = group?.id
        if changed {
            selectedOshiMemberID = nil
        }
    }

    func selectOshiMember(_ member: OshiMember?, applyMemberColor: Bool = true) {
        selectedOshiMemberID = member?.id
        if applyMemberColor, let color = member?.color {
            accentColorMode = .oshiColor
            oshiColor = color
        }
    }
}

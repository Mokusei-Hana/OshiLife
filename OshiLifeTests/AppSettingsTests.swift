import Foundation
import SwiftUI
import XCTest
@testable import OshiLife

final class AppSettingsTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "AppSettingsTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testDefaults() {
        let settings = AppSettings(defaults: defaults)

        XCTAssertEqual(settings.accentColorMode, .oshiLifeDefault)
        XCTAssertEqual(settings.appearance, .system)
        XCTAssertEqual(settings.customAccentColor, .oshiLifeDefault)
        XCTAssertEqual(settings.oshiColor, .purple)
        XCTAssertEqual(settings.homeDisplayStyle, .card)
        XCTAssertEqual(settings.language, .system)
    }

    func testPersistsSelections() {
        let settings = AppSettings(defaults: defaults)
        settings.accentColorMode = .oshiColor
        settings.appearance = .dark
        settings.customAccentColor = AccentColorValue(red: 0.1, green: 0.2, blue: 0.3)
        settings.oshiColor = .blue
        settings.homeDisplayStyle = .list
        settings.language = .simplifiedChinese

        let reloaded = AppSettings(defaults: defaults)

        XCTAssertEqual(reloaded.accentColorMode, .oshiColor)
        XCTAssertEqual(reloaded.appearance, .dark)
        XCTAssertEqual(
            reloaded.customAccentColor,
            AccentColorValue(red: 0.1, green: 0.2, blue: 0.3)
        )
        XCTAssertEqual(reloaded.oshiColor, .blue)
        XCTAssertEqual(reloaded.homeDisplayStyle, .list)
        XCTAssertEqual(reloaded.language, .simplifiedChinese)
    }

    func testUnknownRawValuesFallBackToDefaults() {
        defaults.set("unknown", forKey: "settings.accentColorMode")
        defaults.set("unknown", forKey: "settings.appearance")
        defaults.set("unknown", forKey: "settings.homeDisplayStyle")
        defaults.set("unknown", forKey: "settings.language")
        defaults.set("unknown", forKey: "settings.oshiColor")

        let settings = AppSettings(defaults: defaults)

        XCTAssertEqual(settings.accentColorMode, .oshiLifeDefault)
        XCTAssertEqual(settings.appearance, .system)
        XCTAssertEqual(settings.homeDisplayStyle, .card)
        XCTAssertEqual(settings.language, .system)
        XCTAssertEqual(settings.oshiColor, .purple)
    }

    func testInvalidCustomColorFallsBackToDefault() {
        defaults.set(Data("invalid".utf8), forKey: "settings.customAccentColor")

        let settings = AppSettings(defaults: defaults)

        XCTAssertEqual(settings.customAccentColor, .oshiLifeDefault)
    }

    func testMigratesLegacyHomeDisplayStyle() {
        defaults.set("list", forKey: "eventDisplayMode")

        let settings = AppSettings(defaults: defaults)

        XCTAssertEqual(settings.homeDisplayStyle, .list)
        XCTAssertEqual(defaults.string(forKey: "settings.homeDisplayStyle"), "list")
    }

    func testAppearanceColorSchemeMapping() {
        XCTAssertNil(AppAppearance.system.colorScheme)
        XCTAssertEqual(AppAppearance.light.colorScheme, ColorScheme.light)
        XCTAssertEqual(AppAppearance.dark.colorScheme, ColorScheme.dark)
    }

    func testLanguageLocaleMapping() {
        XCTAssertNil(AppLanguage.system.locale)
        XCTAssertEqual(AppLanguage.japanese.locale, Locale(identifier: "ja"))
        XCTAssertEqual(AppLanguage.simplifiedChinese.locale, Locale(identifier: "zh-Hans"))
    }

    func testOshiGroupPresetSelectionPersists() throws {
        let settings = AppSettings(defaults: defaults)
        XCTAssertNil(settings.selectedOshiGroup)

        let ilife = try XCTUnwrap(OshiGroup.heroinesPresets.first { $0.name == "iLiFE!" })
        settings.selectOshiGroup(ilife)

        let reloaded = AppSettings(defaults: defaults)
        XCTAssertEqual(reloaded.selectedOshiGroup, ilife)
    }

    func testCustomOshiGroupAddPersistAndDelete() {
        let settings = AppSettings(defaults: defaults)

        XCTAssertNil(settings.addCustomOshiGroup(name: "   "))

        let added = settings.addCustomOshiGroup(name: "  My Oshi Team  ", agency: "  Indie  ")
        XCTAssertEqual(added?.name, "My Oshi Team")
        XCTAssertEqual(added?.agency, "Indie")
        XCTAssertEqual(settings.selectedOshiGroup, added)

        let reloaded = AppSettings(defaults: defaults)
        XCTAssertEqual(reloaded.customOshiGroups, [added].compactMap { $0 })
        XCTAssertEqual(reloaded.selectedOshiGroup, added)

        if let id = added?.id {
            reloaded.deleteCustomOshiGroup(id: id)
        }
        XCTAssertTrue(reloaded.customOshiGroups.isEmpty)
        XCTAssertNil(reloaded.selectedOshiGroup)
    }

    func testUnknownSelectedOshiGroupFallsBackToNil() {
        defaults.set("nonexistent.group", forKey: "settings.selectedOshiGroupID")

        let settings = AppSettings(defaults: defaults)
        XCTAssertNil(settings.selectedOshiGroup)
        XCTAssertNil(settings.selectedOshiGroupID)
    }

    func testOshiMemberSelectionPersistsSyncsColorAndClearsOnGroupChange() throws {
        let settings = AppSettings(defaults: defaults)
        let ilife = try XCTUnwrap(OshiGroup.heroinesPresets.first { $0.id == "heroines.ilife" })
        let riri = try XCTUnwrap(ilife.members.first { $0.name == "心花りり" })

        settings.selectOshiGroup(ilife)
        settings.selectOshiMember(riri)

        XCTAssertEqual(settings.selectedOshiMember, riri)
        XCTAssertEqual(settings.accentColorMode, .oshiColor)
        XCTAssertEqual(settings.oshiColor, .red)

        let reloaded = AppSettings(defaults: defaults)
        XCTAssertEqual(reloaded.selectedOshiGroup, ilife)
        XCTAssertEqual(reloaded.selectedOshiMember, riri)

        let nonfic = try XCTUnwrap(OshiGroup.heroinesPresets.first { $0.id == "heroines.nonfic" })
        reloaded.selectOshiGroup(nonfic)
        XCTAssertNil(reloaded.selectedOshiMember)
        XCTAssertNil(reloaded.selectedOshiMemberID)
    }
}

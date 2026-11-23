import XCTest

@MainActor
final class OshiLifeUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testLaunchesAndOpensNewLiveEditor() {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)"]
        app.launch()

        XCTAssertTrue(app.navigationBars["OshiLife"].waitForExistence(timeout: 5))
        let addButton = app.buttons["addLiveButton"].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 3))
        addButton.tap()
        let createButton = app.buttons["ライブを手動で作成"].firstMatch
        XCTAssertTrue(createButton.waitForExistence(timeout: 3))
        createButton.tap()
        XCTAssertTrue(app.navigationBars["新しいライブ"].waitForExistence(timeout: 3))
    }

    func testOpensSettings() {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)"]
        app.launch()

        let settingsTab = app.tabBars.buttons["設定"].firstMatch
        XCTAssertTrue(settingsTab.waitForExistence(timeout: 5))
        settingsTab.tap()

        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout: 3))
    }

    func testOpensScheduleTab() {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)"]
        app.launch()

        let scheduleTab = app.tabBars.buttons["スケジュール"].firstMatch
        XCTAssertTrue(scheduleTab.waitForExistence(timeout: 5))
        scheduleTab.tap()

        XCTAssertTrue(app.navigationBars["スケジュール"].waitForExistence(timeout: 3))
    }
}

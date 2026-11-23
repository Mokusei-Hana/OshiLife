import Foundation
import XCTest
@testable import OshiLife

@MainActor
final class LiveListViewModelTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    func testUpcomingEventsKeepsFuturePlannedSortedAscending() {
        let later = LiveEvent(artistName: "A", title: "Later", eventDate: now.addingTimeInterval(172_800))
        let sooner = LiveEvent(artistName: "A", title: "Sooner", eventDate: now.addingTimeInterval(86_400))
        let past = LiveEvent(artistName: "A", title: "Past", eventDate: now.addingTimeInterval(-86_400))
        let attended = LiveEvent(
            artistName: "A",
            title: "Attended",
            eventDate: now.addingTimeInterval(86_400),
            status: .attended
        )
        let cancelled = LiveEvent(
            artistName: "A",
            title: "Cancelled",
            eventDate: now.addingTimeInterval(86_400),
            status: .cancelled
        )

        let upcoming = LiveListViewModel.upcomingEvents(
            in: [later, sooner, past, attended, cancelled],
            now: now
        )

        XCTAssertEqual(upcoming.map(\.title), ["Sooner", "Later"])
    }

    func testHistoricalEventsKeepsAttendedSortedDescending() {
        let older = LiveEvent(
            artistName: "A",
            title: "Older",
            eventDate: now.addingTimeInterval(-172_800),
            status: .attended
        )
        let newer = LiveEvent(
            artistName: "A",
            title: "Newer",
            eventDate: now.addingTimeInterval(-86_400),
            status: .attended
        )
        let planned = LiveEvent(artistName: "A", title: "Planned", eventDate: now.addingTimeInterval(86_400))

        let history = LiveListViewModel.historicalEvents(in: [older, planned, newer])

        XCTAssertEqual(history.map(\.title), ["Newer", "Older"])
    }

    func testCardStageTransitionsAcrossLifecycle() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now).addingTimeInterval(36_000) // 10:00 today
        let tomorrow = today.addingTimeInterval(86_400)
        let yesterday = today.addingTimeInterval(-86_400)

        let upcoming = LiveEvent(artistName: "A", title: "Upcoming", eventDate: tomorrow, status: .planned)
        let liveDay = LiveEvent(artistName: "A", title: "Today", eventDate: today, status: .planned)
        let overdue = LiveEvent(artistName: "A", title: "Overdue", eventDate: yesterday, status: .planned)
        let attended = LiveEvent(artistName: "A", title: "Attended", eventDate: today, status: .attended)
        let cancelled = LiveEvent(artistName: "A", title: "Cancelled", eventDate: tomorrow, status: .cancelled)

        XCTAssertEqual(upcoming.cardStage(now: today, calendar: calendar), .upcomingPoster)
        XCTAssertEqual(liveDay.cardStage(now: today, calendar: calendar), .liveDayTicket)
        XCTAssertEqual(overdue.cardStage(now: today, calendar: calendar), .liveDayTicket)
        XCTAssertEqual(attended.cardStage(now: today, calendar: calendar), .attendedKeepsake)
        XCTAssertEqual(cancelled.cardStage(now: today, calendar: calendar), .cancelled)
    }

    func testStageEventsPrioritizesLiveDayThenUpcomingAndKeepsRecentlyTorn() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now).addingTimeInterval(36_000)
        let liveDay = LiveEvent(artistName: "A", title: "Today", eventDate: today, status: .planned)
        let future = LiveEvent(artistName: "A", title: "Future", eventDate: today.addingTimeInterval(86_400), status: .planned)
        let torn = LiveEvent(artistName: "A", title: "Just Torn", eventDate: today, status: .attended)
        let oldAttended = LiveEvent(artistName: "A", title: "Old Attended", eventDate: today.addingTimeInterval(-86_400), status: .attended)

        let staged = LiveListViewModel.stageEvents(
            in: [future, oldAttended, torn, liveDay],
            now: today,
            recentlyTornIDs: [torn.id],
            calendar: calendar
        )

        XCTAssertEqual(staged.map(\.title), ["Today", "Future", "Just Torn"])
    }
}

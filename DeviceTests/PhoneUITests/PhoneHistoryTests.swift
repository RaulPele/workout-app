import XCTest

/// iPhone-side checks that a session finished on the watch, or on the iPhone itself, shows correctly in the
/// Sessions list.
///
/// Run parameters (set by the run script from the watch test's notes):
/// - `TEMPLATE` (required): the template the watch workout used.
/// - `WORKOUT_START`: when the watch test started it (ISO 8601). Narrows the match to that start time.
/// - `EXPECTED_SETS`: the set count the row and detail must show.
/// - `HEALTH_TILES=always`: the detail must show the average heart rate and active calories even without
///   Health data (they read "Not recorded" then, instead of going away).
/// - `EXPECT_ONCE=1`: only one session may have started then.
/// - `SYNC_TIMEOUT`: seconds to wait for the session (default 180).
final class PhoneHistoryTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testWatchSessionAppearsInHistory() throws {
        guard let template = RunParameter.value("TEMPLATE") else {
            throw DeviceTestFailure(message: "TEMPLATE wasn't passed in; run this through run-device-tests.sh")
        }
        let expectedSets = RunParameter.int("EXPECTED_SETS")
        let startTimes = RunParameter.date("WORKOUT_START").map(Self.rowStartTimes) ?? []
        let timeout = TimeInterval(RunParameter.int("SYNC_TIMEOUT") ?? Int(Timeout.sync))
        let phone = PhoneApp(test: self)

        try phone.openSessions()
        let started = Date()
        var row: XCUIElement?
        let found = waitUntil(timeout: timeout, pollEvery: 5) {
            phone.closeWorkoutComplete()
            row = phone.sessionRow(template: template, sets: expectedSets, startTimes: startTimes)
            if row == nil { phone.pullToRefresh() }
            return row != nil
        }
        guard found, let row else {
            let anyMatch = phone.sessionRow(template: template, sets: nil, startTimes: startTimes)
            let hint = anyMatch.map { " A row for that workout exists but reads: \($0.label)" } ?? ""
            throw failure("No session for \(template)\(expectedSets.map { " with \($0) sets" } ?? "") after \(Int(timeout)) s.\(hint)", app: phone.app)
        }
        let waited = Int(Date().timeIntervalSince(started))
        RunReport.note("session_row", "appeared \(waited) s after opening Sessions: \(row.label)")
        attachScreenshot("Sessions with the session")
        if RunParameter.value("EXPECT_ONCE") == "1" {
            let rows = phone.sessionRows(template: template, sets: nil, startTimes: startTimes).map(\.label)
            XCTAssertEqual(rows.count, 1, "The workout should be in Sessions once: \(rows)")
        }

        let stats = try phone.openDetail(of: row)
        RunReport.note("detail_stats", stats.map { "\($0.label) \($0.value)" }.joined(separator: " | "))
        if let expectedSets {
            // "2/9" while planned sets are missing, plain "2" when the workout was finished.
            let sets = stats.first { $0.label == "Sets" }?.value ?? "missing"
            XCTAssertEqual(sets.split(separator: "/").first.map(String.init), "\(expectedSets)", "The session should show \(expectedSets) sets, it reads: \(sets)")
        }
        if RunParameter.value("HEALTH_TILES") == "always" {
            let health = stats.filter { $0.label == "Avg heart rate" || $0.label == "Active calories" }
            XCTAssertEqual(health.count, 2, "The average heart rate and active calories should always show")
            RunReport.note("health_values", health.contains { $0.value == "Not recorded" } ? "not recorded (no Health data matched yet)" : "filled from Health")
        }
        phone.goBack()
    }

    /// A workout discarded on the watch must not reach Sessions. Watches the list for `OBSERVE_SECONDS`
    /// (default 60), longer than a session usually takes to arrive.
    @MainActor
    func testDiscardedWorkoutStaysOutOfSessions() throws {
        guard let template = RunParameter.value("TEMPLATE"), let start = RunParameter.date("WORKOUT_START") else {
            throw DeviceTestFailure(message: "TEMPLATE or WORKOUT_START wasn't passed in; run this through run-device-tests.sh")
        }
        let observeFor = TimeInterval(RunParameter.int("OBSERVE_SECONDS") ?? 60)
        let phone = PhoneApp(test: self)

        try phone.openSessions()
        var row: XCUIElement?
        let appeared = waitUntil(timeout: observeFor, pollEvery: 5) {
            row = phone.sessionRow(template: template, sets: nil, startTimes: Self.rowStartTimes(around: start))
            if row == nil { phone.pullToRefresh() }
            return row != nil
        }
        attachScreenshot("Sessions after discarding")
        RunReport.note("discarded_session_on_iphone", appeared ? "appeared: \(row?.label ?? "")" : "none after \(Int(observeFor)) s")
        XCTAssertFalse(appeared, "The discarded workout showed up in Sessions: \(row?.label ?? "")")
    }

    /// The row shows the start time in the short time style. The watch test notes when it tapped
    /// Start, and HealthKit's start is a little later, so allow the next couple of minutes too.
    private static func rowStartTimes(around start: Date) -> [String] {
        (-1...2).map { start.addingTimeInterval(TimeInterval($0 * 60)).formatted(date: .omitted, time: .shortened) }
    }
}

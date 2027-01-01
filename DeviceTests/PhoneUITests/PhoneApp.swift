import XCTest

// MARK: - iPhone app
/// Drives the iPhone app's Sessions list (Progress tab, All sessions) and a session's detail. Assumes the
/// iPhone app was set up and Health access was granted once; it never taps Authorize itself.
@MainActor
struct PhoneApp {
    let app = XCUIApplication(bundleIdentifier: AppUnderTest.phoneBundleID)
    let test: XCTestCase

    /// Brings the app forward without restarting it, so a save that a background launch started can
    /// finish, then opens Sessions.
    func openSessions() throws {
        app.activate()
        let progressTab = app.tabBars.buttons["Progress"]
        let ready = test.waitUntil(timeout: Timeout.ui) {
            progressTab.exists || app.buttons["Authorize"].exists || app.buttons["Get started"].exists
        }
        if app.buttons["Authorize"].exists || app.buttons["Get started"].exists {
            throw test.failure("The iPhone app is asking for Health access. Grant it once on the iPhone, then rerun.", app: app)
        }
        guard ready else {
            throw test.failure("The iPhone app's tab bar never appeared. Open the app once and check what it shows.", app: app)
        }

        // An earlier run can have left a session open in this tab; tapping its tab again goes back.
        let allSessions = app.buttons["All sessions"]
        let atRoot = test.waitUntil(timeout: Timeout.ui, pollEvery: 2) {
            closeWorkoutComplete()
            if allSessions.exists, allSessions.isHittable { return true }
            progressTab.tap()
            return false
        }
        guard atRoot else { throw test.failure("The Progress tab never showed All sessions", app: app) }
        allSessions.tap()
        try test.require(app.staticTexts["Sessions"], "the Sessions screen", in: app)
    }

    /// Closes Workout complete, which covers the app after a workout arrives from the watch. Returns
    /// whether it was there.
    @discardableResult
    func closeWorkoutComplete() -> Bool {
        guard app.buttons["See the full session"].exists else { return false }
        test.attachScreenshot("Workout complete")
        app.buttons["Done"].tap()
        return true
    }

    /// The row for a session: matches the template name, optionally the set count, and when start times
    /// are given, one of them. Rows are single buttons whose label joins all their text, e.g.
    /// "Monday 14 December, Push Day, 18:02 · 54 min · 18 sets".
    func sessionRow(template: String, sets: Int?, startTimes: [String]) -> XCUIElement? {
        sessionRows(template: template, sets: sets, startTimes: startTimes).first
    }

    /// Every row `sessionRow` could mean.
    func sessionRows(template: String, sets: Int?, startTimes: [String]) -> [XCUIElement] {
        // Always looks for a set count, because the workout filter above the rows has a button with just
        // the template's name. "(?<![0-9])" keeps "2 sets" from matching "12 sets".
        let count = sets.map(String.init) ?? "[0-9]+"
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "label CONTAINS %@", template),
            NSPredicate(format: "label MATCHES %@", "(?s).*(?<![0-9])\(count) sets?\\b.*")
        ])
        let rows = app.buttons.matching(predicate).allElementsBoundByIndex
        if startTimes.isEmpty { return rows }
        return rows.filter { row in startTimes.contains { row.label.contains($0) } }
    }

    func pullToRefresh() {
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        let bottom = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        top.press(forDuration: 0.05, thenDragTo: bottom)
    }

    /// Opens a session's detail screen and returns its stats, e.g. "2/9" for "Sets".
    func openDetail(of row: XCUIElement) throws -> [(label: String, value: String)] {
        row.tap()
        let labels = ["Duration", "Sets", "Volume", "Avg heart rate", "Active calories"]
        var stats: [(label: String, value: String)] = []
        let opened = test.waitUntil(timeout: Timeout.ui) {
            // It comes up just after the row does, so it can have swallowed the tap.
            if closeWorkoutComplete(), row.isHittable { row.tap() }
            let screen = app.screen(onScreenOnly: false)
            stats = labels.compactMap { label in
                screen.first { $0.label == label && !$0.value.isEmpty }.map { (label, $0.value) }
            }
            return stats.contains { $0.label == "Duration" }
        }
        guard opened else { throw test.failure("Tapping the session didn't open its detail screen", app: app) }
        test.attachScreenshot("Session detail")
        return stats
    }

    func goBack() {
        let back = app.navigationBars.buttons.firstMatch
        if back.exists { back.tap() }
    }
}

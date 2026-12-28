import XCTest

private typealias ID = PhoneWorkoutAccessibilityID

/// The alert when a rest ends without the app in front, and a rest that ends with the iPhone locked. Needs Do Not
/// Disturb off, and someone to lock and unlock the iPhone when the run script says so.
///
/// Run parameters:
/// - `WORKOUT_START`, `EXPECTED_SETS`: from the first step, for the second.
final class PhoneRestTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// The first rest ends in the background, and its banner leads back to the workout. The second one is left
    /// running, for locking the iPhone.
    @MainActor
    func testStep1AlertInTheBackground() throws {
        let driver = PhoneWorkoutDriver(test: self)
        let app = driver.app
        try driver.openHome()
        let start = Date()
        let template = try driver.startFromHome()
        RunReport.note("template", template)
        RunReport.note("workout_start", RunReport.iso8601(start))
        RunReport.startedWorkout(template: template, start: start)

        try driver.logSet(number: 1)
        let rest = try XCTUnwrap(driver.seconds(in: ID.restCountdown), "The first exercise needs a rest after set 1")
        XCUIDevice.shared.press(.home)
        // Any app's banner counts, so it goes by the text.
        let shown = waitUntil(timeout: rest + 15, pollEvery: 0.5) {
            driver.banner.exists && driver.banner.label.contains("Rest is over")
        }
        guard shown else {
            throw failure("No alert when the rest ended. Do Not Disturb has to be off, and notifications allowed.", app: app)
        }
        attachScreenshot("Rest alert")
        driver.banner.tap()
        try require(driver.element(ID.logSet), "the next set after tapping the alert", in: app)

        try driver.logSet(number: 2)
        let nextRest = try XCTUnwrap(driver.seconds(in: ID.restCountdown), "The first exercise needs 3 sets or more")
        RunReport.note("expected_sets", "2")
        RunReport.note("rest_end", "\(Int(Date().timeIntervalSince1970 + nextRest))")
    }

    /// After unlocking, the rest is over, and the clock counted the time the iPhone was locked. Then ends the
    /// workout, which is long enough by now to save without asking.
    @MainActor
    func testStep2AfterUnlocking() throws {
        let driver = PhoneWorkoutDriver(test: self)
        let app = driver.app
        let expectedSets = try XCTUnwrap(RunParameter.int("EXPECTED_SETS"))
        let start = try XCTUnwrap(RunParameter.date("WORKOUT_START"))
        let template = RunParameter.value("TEMPLATE") ?? "?"

        app.activate()
        try require(driver.element(ID.end), "the workout after unlocking", in: app)
        attachScreenshot("After unlocking")
        XCTAssertFalse(driver.element(ID.skipRest).exists, "The rest should be over")
        XCTAssertEqual(try driver.sets().logged, expectedSets)
        let clock = try XCTUnwrap(driver.seconds(in: ID.elapsedTime))
        XCTAssertEqual(clock, Date().timeIntervalSince(start), accuracy: 15, "The clock should count the locked time")

        try driver.tapBelowBanners(driver.element(ID.end))
        let save = driver.element(ID.saveWorkout)
        if save.waitForExistence(timeout: Timeout.short) { save.tap() } // only asked when it's short
        try driver.waitForWorkoutComplete()
        RunReport.savedWorkout(template: template, start: start, outcome: "\(expectedSets) sets saved")
    }
}

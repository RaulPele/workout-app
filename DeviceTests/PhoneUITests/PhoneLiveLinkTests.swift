import XCTest

private typealias ID = PhoneWorkoutAccessibilityID

/// iPhone-side checks of the `live-link` suite: what it shows of the workout that `LiveLinkWatchTests` left
/// running on the Watch. Nothing here starts, logs or ends a workout.
///
/// Run parameters, from the Watch step's notes:
/// - `WORKOUT_START`: when the Watch test started the workout (ISO 8601).
/// - `EXPECTED_SETS`: the sets logged so far.
/// - `CURRENT_SET`: the set it's on, such as "2/4".
/// - `REST_END`: when the rest ends, in seconds since 1970.
final class PhoneLiveLinkTests: XCTestCase {
    /// How far apart the two screens may be: reading the Watch's takes a round trip over Wi-Fi.
    private static let clockTolerance: TimeInterval = 6
    /// HealthKit takes a while to start a workout, and the clock only runs from then.
    private static let startTolerance: TimeInterval = 40

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// The bar is there by itself, over the tabs, and nothing offers to start another workout. Tapping it opens
    /// the workout, without anything to log or control.
    @MainActor
    func testFollowsTheSet() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openFromBar(driver)
        try checkOnlyShows(driver)
        try checkSets(driver)
        try checkClock(driver)
        noteMetrics(driver)
        attachScreenshot("The Watch's workout")
        try minimize(driver)
    }

    /// The same workout while it rests, with the same time left as on the Watch.
    @MainActor
    func testFollowsTheRest() throws {
        guard let restEnd = RunParameter.int("REST_END").map({ Date(timeIntervalSince1970: TimeInterval($0)) }) else {
            throw DeviceTestFailure(message: "REST_END wasn't passed in; run this through run-device-tests.sh")
        }
        let driver = PhoneWorkoutDriver(test: self)
        try openFromBar(driver)
        guard restEnd.timeIntervalSinceNow > Self.clockTolerance else {
            throw failure("The rest was over before the iPhone could be checked. Pick a template with a longer one with TEMPLATE=<name>.", app: driver.app)
        }
        try require(driver.element(ID.restCountdown), "the Watch's rest", in: driver.app)
        let remaining = driver.seconds(in: ID.restCountdown)
        let expected = restEnd.timeIntervalSinceNow
        guard let remaining else { throw failure("The rest's countdown can't be read", app: driver.app) }
        RunReport.note("rest_on_iphone", "\(Int(remaining)) s left, \(Int(expected)) s expected")
        XCTAssertEqual(remaining, expected, accuracy: Self.clockTolerance, "The rest should count down as on the Watch")
        try checkOnlyShows(driver)
        try checkSets(driver)
        noteMetrics(driver)
        attachScreenshot("The Watch's rest")
    }

    /// Paused on the Watch: the iPhone says so, and its clock stands still. The app was left open on the workout.
    @MainActor
    func testFollowsThePause() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try require(driver.element(ID.paused), "Paused on the iPhone", in: driver.app)
        let before = driver.seconds(in: ID.elapsedTime)
        idle(5)
        let after = driver.seconds(in: ID.elapsedTime)
        XCTAssertNotNil(before, "The workout's clock can't be read")
        XCTAssertEqual(before, after, "The clock should stand still while the workout is paused")
        attachScreenshot("Paused on the Watch")
    }

    /// The Watch resumed and logged another set.
    @MainActor
    func testFollowsTheNextSet() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try checkSets(driver)
        XCTAssertFalse(driver.element(ID.paused).exists, "The workout isn't paused any more")
        attachScreenshot("The next set")
    }

    /// The workout is over on the Watch: the iPhone stops showing it by itself, whether it was open or in the
    /// bar.
    @MainActor
    func testGoesAwayAtTheEnd() throws {
        let driver = PhoneWorkoutDriver(test: self)
        driver.app.activate()
        let isGone = waitUntil(timeout: Timeout.ui) {
            driver.phone.closeWorkoutComplete()
            return driver.app.tabBars.buttons["Home"].exists && !driver.element(ID.bar).exists
                && !driver.element(ID.onWatch).exists && !driver.element(ID.watchLost).exists
        }
        guard isGone else { throw failure("The iPhone still shows the Watch's workout after it ended", app: driver.app) }
    }

    // MARK: - Opening
    @MainActor
    private func openFromBar(_ driver: PhoneWorkoutDriver) throws {
        driver.app.activate()
        let bar = driver.element(ID.bar)
        let started = Date()
        let appeared = waitUntil(timeout: Timeout.ui, pollEvery: 0.5) {
            driver.phone.closeWorkoutComplete()
            return bar.exists && bar.isHittable
        }
        guard appeared else {
            throw failure("The bar with the Watch's workout never appeared", app: driver.app)
        }
        RunReport.note("bar_appeared", String(format: "%.1f s after opening the iPhone app", Date().timeIntervalSince(started)))
        XCTAssertFalse(driver.element(ID.onWatch).exists, "The Watch's workout shouldn't open by itself")
        driver.app.tabBars.buttons["Home"].tap()
        let offersWorkout = driver.element(ID.startOnHome).exists
        attachScreenshot("The bar")
        bar.tap()
        try requireConnected(driver) // first, because Home does offer one when the connection is lost
        XCTAssertFalse(offersWorkout, "Home shouldn't offer a workout while the Watch runs one")
    }

    /// The workout may still be open from the last step.
    @MainActor
    private func openWorkout(_ driver: PhoneWorkoutDriver) throws {
        driver.app.activate()
        let isThere = waitUntil(timeout: Timeout.ui) {
            if driver.element(ID.onWatch).exists || driver.element(ID.watchLost).exists { return true }
            let bar = driver.element(ID.bar)
            if bar.exists, bar.isHittable { bar.tap() }
            return false
        }
        guard isThere else { throw failure("The iPhone doesn't show the Watch's workout", app: driver.app) }
        try requireConnected(driver)
    }

    @MainActor
    private func requireConnected(_ driver: PhoneWorkoutDriver) throws {
        // Coming back after the app was asleep can take a moment.
        guard waitUntil(timeout: Timeout.ui, { driver.element(ID.onWatch).exists }) else {
            let isLost = driver.element(ID.watchLost).exists
            throw failure(isLost ? "The iPhone lost the connection to the Watch" : "The bar didn't open the workout", app: driver.app)
        }
    }

    @MainActor
    private func minimize(_ driver: PhoneWorkoutDriver) throws {
        try driver.tapBelowBanners(driver.element(ID.minimize))
        guard driver.element(ID.onWatch).waitForNonExistence(timeout: Timeout.ui) else {
            throw failure("The workout didn't minimise", app: driver.app)
        }
        try require(driver.element(ID.bar), "the bar after minimising", in: driver.app)
    }

    // MARK: - Checks
    @MainActor
    private func checkOnlyShows(_ driver: PhoneWorkoutDriver) throws {
        let screen = driver.app.screen()
        for id in [ID.logSet, ID.skipRest, ID.pause, ID.resume, ID.end] where screen.has(id: id) {
            XCTFail("The Watch's workout can't be controlled from the iPhone, but there's \(id)")
        }
    }

    /// Waits for the numbers: the Watch's last change can still be on its way.
    @MainActor
    private func checkSets(_ driver: PhoneWorkoutDriver) throws {
        let expectedSets = RunParameter.int("EXPECTED_SETS")
        let expectedSet = RunParameter.value("CURRENT_SET")?.split(separator: "/").compactMap { Int($0) }
        var logged: Int?
        var current: [Int] = []
        let isRight = waitUntil(timeout: Timeout.ui, pollEvery: 0.5) {
            let screen = driver.app.screen()
            logged = screen.first(id: ID.setsBar)?.numbers.first
            current = screen.first(id: ID.setTitle)?.numbers ?? []
            return (expectedSets == nil || logged == expectedSets) && (expectedSet == nil || current == expectedSet)
        }
        guard isRight else {
            let shown = "\(logged.map(String.init) ?? "no") sets and set \(current)"
            throw failure("The iPhone shows \(shown), the Watch \(expectedSets ?? 0) and \(expectedSet ?? [])", app: driver.app)
        }
    }

    @MainActor
    private func checkClock(_ driver: PhoneWorkoutDriver) throws {
        guard let start = RunParameter.date("WORKOUT_START") else { return }
        guard let elapsed = driver.seconds(in: ID.elapsedTime) else {
            throw failure("The workout's clock can't be read", app: driver.app)
        }
        let expected = Date().timeIntervalSince(start)
        RunReport.note("clock_on_iphone", "\(Int(elapsed)) s, \(Int(expected)) s after the tap on the Watch")
        XCTAssertLessThanOrEqual(elapsed, expected + Self.clockTolerance, "The clock is ahead of the workout")
        XCTAssertGreaterThan(elapsed, expected - Self.startTolerance, "The clock is behind the workout")
    }

    /// Only noted: a Watch that isn't worn has no heart rate.
    @MainActor
    private func noteMetrics(_ driver: PhoneWorkoutDriver) {
        let screen = driver.app.screen()
        let values = [ID.heartRate, ID.activeEnergy].map { screen.first(id: $0)?.value ?? "none" }
        RunReport.note("metrics_on_iphone", values.joined(separator: " | "))
    }
}

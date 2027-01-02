import XCTest

private typealias ID = PhoneWorkoutAccessibilityID

/// iPhone-side steps of the `live-link` suite: what it shows of the workout that `LiveLinkWatchTests` left running
/// on the Watch, and logging, controlling and ending that one from here. Also starting one on the Watch.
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
    /// the workout, with everything to log and control it.
    @MainActor
    func testFollowsTheSet() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openFromBar(driver)
        checkControls(driver, mainButton: ID.logSet)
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
        checkControls(driver, mainButton: ID.skipRest)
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
        try waitUntilGone(driver)
    }

    // MARK: - Controlling
    /// Logs the next set here, with another weight than the suggested one, and skips the rest after it. Notes what
    /// the Watch should show then. Also for a set that the Watch has its log sheet open for.
    @MainActor
    func testLogsASet() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try driver.skipRestIfNeeded()
        try require(driver.element(ID.logSet), "Log set", in: driver.app)
        let sets = try driver.sets()
        guard sets.logged + 2 <= sets.total else {
            throw failure("Logging this set would end the workout. Pick a template with 5+ sets with TEMPLATE=<name>.", app: driver.app)
        }

        driver.step(ID.weight, up: true)
        let weight = driver.value(of: ID.weight)
        let tapped = Date()
        try driver.logSet(number: sets.logged + 1)
        RunReport.note("logged_on_iphone", String(format: "%@, shown %.1f s after the tap", weight, Date().timeIntervalSince(tapped)))
        attachScreenshot("Logged on the iPhone")

        try driver.skipRestIfNeeded()
        try require(driver.element(ID.setTitle), "the next set", in: driver.app)
        XCTAssertEqual(try driver.sets().logged, sets.logged + 1, "One tap should log one set")
        try noteSet(driver)
        RunReport.note("expected_sets", "\(sets.logged + 1)")
    }

    /// Pauses and resumes from here. Both only show once the Watch has done it.
    @MainActor
    func testPausesAndResumes() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try driver.tapBelowBanners(require(driver.element(ID.pause), "Pause", in: driver.app))
        try require(driver.element(ID.paused), "Paused, after pausing here", in: driver.app)
        attachScreenshot("Paused from the iPhone")
        idle(1) // the button ignores taps right after it changed
        try require(driver.element(ID.resume), "Resume", in: driver.app).tap()
        guard driver.element(ID.paused).waitForNonExistence(timeout: Timeout.ui) else {
            throw failure("Resume didn't resume the workout", app: driver.app)
        }
    }

    /// Does another exercise first. The workout has to have no sets yet.
    @MainActor
    func testSwapsTheExercise() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try require(driver.element(ID.exercises), "Exercises", in: driver.app).tap()
        let pick = driver.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Do ' AND label ENDSWITH ' now'")).firstMatch
        guard pick.waitForExistence(timeout: Timeout.ui) else {
            throw failure("No exercise can be done first. Pick a template with 2+ exercises with TEMPLATE=<name>.", app: driver.app)
        }
        let name = String(pick.label.dropFirst("Do ".count).dropLast(" now".count))
        pick.tap()
        guard waitUntil(timeout: Timeout.ui, { driver.element(ID.exerciseName).label == name }) else {
            throw failure("The workout didn't go to \(name)", app: driver.app)
        }
        attachScreenshot("Swapped from the iPhone")
        try noteSet(driver)
    }

    /// Ends the workout from here. It closes once the Watch has ended it.
    @MainActor
    func testEndsTheWorkout() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try driver.tapBelowBanners(require(driver.element(ID.end), "End", in: driver.app))
        let save = driver.element(ID.saveWorkout)
        if save.waitForExistence(timeout: 3) { save.tap() } // under 2 minutes
        try waitUntilGone(driver)
    }

    /// Discards the workout from here, which has to be a short or empty one.
    @MainActor
    func testDiscardsTheWorkout() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try driver.tapBelowBanners(require(driver.element(ID.end), "End", in: driver.app))
        try require(driver.element(ID.discardWorkout), "Discard in the question End asks", in: driver.app).tap()
        try waitUntilGone(driver)
    }

    // MARK: - Starting
    /// Starts a workout from its detail screen. It opens on the Watch, and here once the Watch runs it.
    @MainActor
    func testStartsOnTheWatch() throws {
        let driver = PhoneWorkoutDriver(test: self, startsHere: false)
        try driver.openHome()
        let template = try RunParameter.value("TEMPLATE") ?? driver.upNextName()
        let start = Date()
        try driver.startFromDetail(of: template)
        try reportStart(driver, template: template, start: start)
        XCTAssertEqual(try driver.sets().logged, 0)
        try noteSet(driver)
    }

    /// Starts a workout with nothing planned, and adds its first exercise.
    @MainActor
    func testStartsFreestyleOnTheWatch() throws {
        let driver = PhoneWorkoutDriver(test: self, startsHere: false)
        try driver.openHome()
        let start = Date()
        try driver.startFreestyle()
        try reportStart(driver, template: "Freestyle", start: start)
        try require(driver.element(ID.addExercise), "Add exercise", in: driver.app).tap()
        try driver.pickExercises(1)
        try require(driver.element(ID.setTitle), "the exercise, once the Watch has added it", in: driver.app)
        attachScreenshot("The first exercise")
        try noteSet(driver, isFreestyle: true)
    }

    /// The Watch logged a set of the freestyle workout. Adds another exercise from here and goes to it.
    @MainActor
    func testMovesToAnotherExercise() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try openWorkout(driver)
        try checkSets(driver)
        try driver.openExercises()
        try require(driver.element(ID.addExerciseToList), "Add exercise in the list", in: driver.app).tap()
        try driver.pickExercises(1)
        let isAdded = waitUntil(timeout: Timeout.ui) { !driver.removableExercises().isEmpty }
        guard isAdded else { throw failure("The Watch didn't add the exercise", app: driver.app) }
        try driver.closeExercises()

        let name = driver.element(ID.exerciseName).label
        try driver.moveToNextExercise {
            let exercise = driver.element(ID.exerciseName)
            return exercise.exists && exercise.label != name
        }
        attachScreenshot("The next exercise")
        try noteSet(driver, isFreestyle: true)
    }

    @MainActor
    private func reportStart(_ driver: PhoneWorkoutDriver, template: String, start: Date) throws {
        guard driver.element(ID.onWatch).exists else {
            throw failure("The workout started on the iPhone, not on the Watch", app: driver.app)
        }
        RunReport.note("started_on_watch", String(format: "shown at most %.1f s after the tap", Date().timeIntervalSince(start)))
        RunReport.note("template", template)
        RunReport.note("workout_start", RunReport.iso8601(start))
        RunReport.note("expected_sets", "0")
        RunReport.startedWorkout(template: template, start: start)
        attachScreenshot("Started on the Watch")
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
        // The step before may have failed with the exercises open.
        let close = driver.app.buttons["Close"].firstMatch
        if close.exists { close.tap() }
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
    private func checkControls(_ driver: PhoneWorkoutDriver, mainButton: String) {
        for id in [mainButton, ID.pause, ID.end] {
            let button = driver.element(id)
            XCTAssertTrue(button.exists && button.isEnabled, "The Watch's workout should be controllable from the iPhone, but \(id) isn't there or is off")
        }
    }

    @MainActor
    private func waitUntilGone(_ driver: PhoneWorkoutDriver) throws {
        let isGone = waitUntil(timeout: Timeout.ui) {
            driver.phone.closeWorkoutComplete()
            return driver.app.tabBars.buttons["Home"].exists && !driver.element(ID.bar).exists
                && !driver.element(ID.onWatch).exists && !driver.element(ID.watchLost).exists
        }
        guard isGone else { throw failure("The iPhone still shows the Watch's workout after it ended", app: driver.app) }
    }

    /// "2/4" for "Set 2 of 4", or "2" when nothing is planned, for the Watch's next step.
    @MainActor
    private func noteSet(_ driver: PhoneWorkoutDriver, isFreestyle: Bool = false) throws {
        let numbers = (driver.app.screen().first(id: ID.setTitle)?.numbers ?? []).prefix(isFreestyle ? 1 : 2)
        guard numbers.count == (isFreestyle ? 1 : 2) else {
            throw failure("The iPhone doesn't say which set it's on", app: driver.app)
        }
        RunReport.note("current_set", numbers.map(String.init).joined(separator: "/"))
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

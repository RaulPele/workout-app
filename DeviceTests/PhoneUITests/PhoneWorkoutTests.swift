import XCTest

private typealias ID = PhoneWorkoutAccessibilityID

/// Workouts started and logged on the iPhone.
///
/// Run parameters:
/// - `TEMPLATE`: the workout for the whole-workout test. Without it, Home's "Up next".
/// - `WORKOUT_START`, `EXPECTED_SETS`: from the first crash step, for the second. That one is for freestyle
///   workouts too.
final class PhoneWorkoutTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// A short workout asks before it ends. Closing the question goes back to the workout, and Discard saves
    /// nothing.
    @MainActor
    func testDiscardingAShortWorkoutSavesNothing() throws {
        let driver = PhoneWorkoutDriver(test: self)
        let app = driver.app
        try driver.openHome()
        let start = Date()
        let template = try driver.startFromHome()
        RunReport.note("template", template)
        RunReport.note("workout_start", RunReport.iso8601(start))
        RunReport.startedWorkout(template: template, start: start)

        try driver.logSet(number: 1)

        try driver.tapBelowBanners(driver.element(ID.end))
        try require(driver.element(ID.discardWorkout), "Discard", in: app)
        attachScreenshot("Save workout?")
        app.buttons["Close"].firstMatch.tap()
        XCTAssertTrue(driver.element(ID.discardWorkout).waitForNonExistence(timeout: Timeout.ui))
        XCTAssertEqual(try driver.sets().logged, 1, "Closing the question should go back to the workout")

        try driver.tapBelowBanners(driver.element(ID.end))
        try require(driver.element(ID.discardWorkout), "Discard", in: app).tap()
        XCTAssertTrue(driver.element(ID.end).waitForNonExistence(timeout: Timeout.ui), "Discard should close the workout")
        try require(driver.element(ID.startOnHome), "Start on Home after discarding", in: app)
        XCTAssertFalse(driver.element(ID.bar).exists, "The bar should go away with the workout")
        RunReport.savedWorkout(template: template, start: start, outcome: "discarded, not in Health")
    }

    /// Logs every set of a workout started from its detail screen, with a weight typed and one stepped, a pause,
    /// and a visit to another tab on the way. The last set ends it, and Workout complete comes up.
    @MainActor
    func testLoggingAWholeWorkout() throws {
        let driver = PhoneWorkoutDriver(test: self)
        let app = driver.app
        try driver.openHome()
        let template = try RunParameter.value("TEMPLATE") ?? driver.upNextName()
        let start = Date()
        try driver.startFromDetail(of: template)
        RunReport.note("template", template)
        RunReport.note("workout_start", RunReport.iso8601(start))
        RunReport.startedWorkout(template: template, start: start)
        let total = try driver.sets().total
        RunReport.note("expected_sets", "\(total)")
        attachScreenshot("First set")

        // − and + are 2.5 kg and 1 rep.
        let reps = driver.value(of: ID.reps)
        driver.step(ID.reps, up: true)
        XCTAssertNotEqual(driver.value(of: ID.reps), reps, "+ should add a rep")
        driver.step(ID.reps, up: false)
        XCTAssertEqual(driver.value(of: ID.reps), reps, "− should take it off again")

        // A tap on the number brings up the number pad. It types the weight that's already there, so a test
        // workout can't set a record.
        let weight = driver.value(of: ID.weight).split(separator: " ").first.map(String.init) ?? "0"
        driver.element(ID.weight).tap()
        try require(app.keyboards.firstMatch, "the number pad", in: app)
        app.typeText(weight)
        attachScreenshot("Typing the weight")
        driver.step(ID.weight, up: true)
        driver.step(ID.weight, up: false)
        try driver.logSet(number: 1)
        attachScreenshot("Rest")

        // Minimised, the workout carries on in the bar over every tab.
        try driver.tapBelowBanners(driver.element(ID.minimize))
        let bar = try require(driver.element(ID.bar), "the bar above the tabs", in: app)
        app.tabBars.buttons["Progress"].tap()
        XCTAssertTrue(bar.exists, "The bar should stay when the tab changes")
        attachScreenshot("Bar above the tabs")
        bar.tap()
        try require(driver.element(ID.end), "the workout after tapping the bar", in: app)
        XCTAssertEqual(try driver.sets().logged, 1)

        try driver.tapBelowBanners(driver.element(ID.pause))
        let resume = try require(driver.element(ID.resume), "Resume", in: app)
        let clock = driver.value(of: ID.elapsedTime)
        idle(3)
        XCTAssertEqual(driver.value(of: ID.elapsedTime), clock, "The clock should stop while paused")
        attachScreenshot("Paused")
        resume.tap()
        XCTAssertTrue(resume.waitForNonExistence(timeout: Timeout.ui), "Resume should carry on")

        for number in 2...max(2, total) {
            try driver.skipRestIfNeeded()
            if number == total { attachScreenshot("Last set") }
            try driver.logSet(number: number)
        }

        try driver.waitForWorkoutComplete()
        RunReport.savedWorkout(template: template, start: start, outcome: "\(total) sets saved")
        XCTAssertFalse(driver.element(ID.bar).waitForExistence(timeout: 2), "The bar should go away with the workout")
    }

    /// Logs 2 sets and leaves the workout running. The run script then kills the app.
    @MainActor
    func testCrashStep1LogSetsAndLeaveRunning() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try driver.openHome()
        let start = Date()
        let template = try driver.startFromHome()
        RunReport.note("template", template)
        RunReport.note("workout_start", RunReport.iso8601(start))
        RunReport.note("expected_sets", "2")
        RunReport.startedWorkout(template: template, start: start)

        try driver.logSet(number: 1)
        try driver.skipRestIfNeeded()
        try driver.logSet(number: 2)
    }

    /// The workout is still there after the crash, with its sets, and can be ended and saved.
    @MainActor
    func testCrashStep2KeepsLoggedSets() throws {
        let driver = PhoneWorkoutDriver(test: self)
        let expectedSets = try XCTUnwrap(RunParameter.int("EXPECTED_SETS"))
        let start = try XCTUnwrap(RunParameter.date("WORKOUT_START"))
        let template = RunParameter.value("TEMPLATE") ?? "?"

        let outcome = try driver.returnAfterCrash()
        RunReport.note("after_crash", outcome)
        attachScreenshot("After the crash")
        XCTAssertEqual(try driver.loggedSets(), expectedSets, "The logged sets should survive the crash")

        try driver.tapBelowBanners(driver.element(ID.end))
        let save = driver.element(ID.saveWorkout)
        if save.waitForExistence(timeout: Timeout.short) { save.tap() } // only asked when it's short
        try driver.waitForWorkoutComplete()
        RunReport.savedWorkout(template: template, start: start, outcome: "\(expectedSets) sets saved after a crash")
        XCTAssertFalse(driver.element(ID.bar).waitForExistence(timeout: 2), "The bar should go away with the workout")
    }
}

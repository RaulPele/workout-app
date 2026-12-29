import XCTest

private typealias ID = PhoneWorkoutAccessibilityID

/// Freestyle workouts on the iPhone: nothing planned, with exercises added along the way. The Exercises library
/// needs 3 exercises.
final class PhoneFreestyleTests: XCTestCase {
    private let template = "Freestyle"

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Adds 3 exercises, logs sets of two, goes back to the first for more, removes the third, and ends. Also
    /// changes the rest time on the way, and puts back the one it found: the app keeps it for the next workout.
    @MainActor
    func testFreestyleWithThreeExercises() throws {
        let driver = PhoneWorkoutDriver(test: self)
        let app = driver.app
        try driver.openHome()
        let start = Date()
        try driver.startFreestyle()
        note(start: start, expectedSets: 5)
        attachScreenshot("No exercises yet")

        driver.element(ID.addExercise).tap()
        try driver.pickExercises(3)
        try driver.openExercises()
        let names = driver.removableExercises()
        XCTAssertEqual(names.count, 3, "All of them can be removed before the first set: \(names)")
        attachScreenshot("Three exercises")
        try driver.closeExercises()

        try driver.logSet(number: 1)
        attachScreenshot("Rest")

        let usualRest = try driver.restTime()
        let newRest: TimeInterval = usualRest == 75 ? 90 : 75
        try driver.pickRestTime(newRest)
        attachScreenshot("Changing the rest time")
        try driver.confirmRestTime()
        XCTAssertEqual(try driver.restTime(), newRest)
        let left = try XCTUnwrap(driver.seconds(in: ID.restCountdown), "The rest should carry on with the new time")
        XCTAssertTrue((1...newRest).contains(left), "\(left) s left of a rest of \(newRest) s")
        try driver.skipRestIfNeeded()
        attachScreenshot("Second set")
        try driver.logSet(number: 2)

        // Next exercise skips what's left of the rest.
        try driver.moveToNextExercise { app.staticTexts[names[1]].exists }
        XCTAssertFalse(driver.element(ID.skipRest).exists, "The next exercise should start without a rest")
        try driver.logSet(number: 3)
        XCTAssertEqual(try driver.restTime(), newRest, "An exercise without sets should get the new rest time")

        try driver.openExercises()
        XCTAssertEqual(driver.removableExercises(), [names[2]], "Exercises with sets can't be removed")
        app.buttons["Remove \(names[2])"].tap()
        XCTAssertTrue(app.buttons["Remove \(names[2])"].waitForNonExistence(timeout: Timeout.ui))
        attachScreenshot("After removing one")
        try require(app.buttons["Do \(names[0]) now"], "Do now on the first exercise", in: app).tap()

        // Back on the first exercise, its sets carry on.
        try require(app.staticTexts.containing("Set 3").firstMatch, "set 3 of the first exercise", in: app)
        try driver.logSet(number: 4)

        // Shorter than what was rested: Done ends the rest.
        idle(17)
        try driver.pickRestTime(15)
        attachScreenshot("Rest time shorter than the rest so far")
        try driver.confirmRestTime()
        XCTAssertTrue(driver.element(ID.skipRest).waitForNonExistence(timeout: Timeout.ui), "The rest should be over")
        try driver.logSet(number: 5)
        try driver.pickRestTime(usualRest)
        try driver.confirmRestTime()
        try driver.moveToNextExercise { driver.element(ID.betweenTitle).exists }
        attachScreenshot("Between exercises")

        driver.element(ID.addExercise).tap()
        try require(app.navigationBars["Add Exercises"], "the picker", in: app)
        try require(app.staticTexts.containing("In workout").firstMatch, "an exercise that's in the workout already", in: app)
        attachScreenshot("Exercises that are in the workout")
        app.navigationBars["Add Exercises"].buttons["Close"].tap()

        try require(driver.element(ID.endWorkout), "End workout", in: app).tap()
        let save = driver.element(ID.saveWorkout)
        if save.waitForExistence(timeout: Timeout.short) { save.tap() } // only asked when it's short
        try driver.waitForWorkoutComplete()
        RunReport.savedWorkout(template: template, start: start, outcome: "5 sets saved")
        XCTAssertFalse(driver.element(ID.bar).waitForExistence(timeout: 2), "The bar should go away with the workout")
    }

    /// Logs 3 sets of two exercises, and leaves the workout running. The run script then kills the app, and
    /// `PhoneWorkoutTests/testCrashStep2KeepsLoggedSets` goes back to it.
    @MainActor
    func testCrashStep1LogSetsAndLeaveRunning() throws {
        let driver = PhoneWorkoutDriver(test: self)
        try driver.openHome()
        let start = Date()
        try driver.startFreestyle(fromWorkoutsTab: true)
        note(start: start, expectedSets: 3)

        driver.element(ID.addExercise).tap()
        try driver.pickExercises(2)
        try driver.logSet(number: 1)
        try driver.skipRestIfNeeded()
        try driver.logSet(number: 2)
        // Only the second exercise's first set has no logged sets.
        try driver.moveToNextExercise { !driver.element(ID.skipRest).exists && driver.app.staticTexts.containing("Set 1").firstMatch.exists }
        try driver.logSet(number: 3)
    }

    @MainActor
    private func note(start: Date, expectedSets: Int) {
        RunReport.note("template", template)
        RunReport.note("workout_start", RunReport.iso8601(start))
        RunReport.note("expected_sets", "\(expectedSets)")
        RunReport.startedWorkout(template: template, start: start)
    }
}

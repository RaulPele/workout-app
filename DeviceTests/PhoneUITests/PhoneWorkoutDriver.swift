import XCTest

private typealias ID = PhoneWorkoutAccessibilityID

// MARK: - PhoneWorkoutDriver
/// Drives a workout on the iPhone: starting it, logging, the bar above the tabs, and ending. Assumes the
/// iPhone is signed in and Health access was granted once.
///
/// With a paired Watch the app starts workouts there. `startsHere` has it start them on the iPhone, with a launch
/// argument that only debug builds know.
@MainActor
struct PhoneWorkoutDriver {
    let phone: PhoneApp
    let test: XCTestCase

    var app: XCUIApplication { phone.app }

    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    /// A notification that comes down from the top of the screen, from any app.
    var banner: XCUIElement {
        springboard.descendants(matching: .any)["NotificationShortLookView"].firstMatch
    }

    init(test: XCTestCase, startsHere: Bool = true) {
        self.phone = PhoneApp(test: test)
        self.test = test
        phone.app.launchArguments = startsHere ? ["-startsOnThisIPhone", "YES"] : []
        // The first workout ever brings up the system's alert that workout apps can read Health data while the
        // iPhone is locked. Left to itself, the test runner answers it with Settings, which leaves the app.
        _ = test.addUIInterruptionMonitor(withDescription: "Health and Fitness Data") { alert in
            guard alert.buttons["OK"].exists else { return false }
            alert.buttons["OK"].tap()
            return true
        }
    }

    // MARK: - Starting
    /// Opens the app on Home, with nothing over it. Fails if a workout is already running, because it could be a
    /// real one. Without one the app starts again, for its launch arguments.
    func openHome() throws {
        app.activate()
        try waitForHome()
        app.launch()
        try waitForHome()
        app.tabBars.buttons["Home"].tap()
    }

    private func waitForHome() throws {
        let homeTab = app.tabBars.buttons["Home"]
        let ready = test.waitUntil(timeout: Timeout.ui) {
            phone.closeWorkoutComplete()
            return homeTab.exists && homeTab.isHittable || app.buttons["Authorize"].exists || isOpen
        }
        guard ready, !app.buttons["Authorize"].exists else {
            throw test.failure("The tabs never appeared. Check that the app is signed in and has Health access.", app: app)
        }
        guard !isOpen, !element(ID.bar).exists else {
            throw test.failure("A workout is already running on the iPhone. End it first, then rerun.", app: app)
        }
    }

    /// Starts Home's "Up next" and returns its name.
    func startFromHome() throws -> String {
        let start = try test.require(element(ID.startOnHome), "Start on Home", in: app)
        let name = String(start.label.dropFirst("Start ".count))
        start.tap()
        try waitForStart()
        return name
    }

    /// Home's "Up next", without starting it.
    func upNextName() throws -> String {
        let start = try test.require(element(ID.startOnHome), "Start on Home", in: app)
        return String(start.label.dropFirst("Start ".count))
    }

    /// Opens the workout from the Workouts tab and starts it there.
    func startFromDetail(of template: String) throws {
        let workoutsTab = app.tabBars.buttons["Workouts"]
        workoutsTab.tap()
        let start = element(ID.startOnDetail)
        if start.waitForExistence(timeout: 2) { workoutsTab.tap() } // a detail was left open

        // Up to the comma after the name: a workout called "A" isn't the Account button.
        let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(template), ")).firstMatch
        try test.require(row, "\(template) in Workouts", in: app).tap()
        try test.require(start, "Start Workout on \(template)", in: app).tap()
        try waitForStart()
    }

    /// Starts a workout with nothing planned, from Home or from the Workouts tab.
    func startFreestyle(fromWorkoutsTab: Bool = false) throws {
        if fromWorkoutsTab {
            app.tabBars.buttons["Workouts"].tap()
            try test.require(element(ID.startFreestyleOnWorkouts), "Start Freestyle in Workouts", in: app).tap()
        } else {
            // Before the first workout ever it's a button under the egg, without the identifier.
            let start = app.buttons.matching(
                NSPredicate(format: "identifier == %@ OR label == 'Start Freestyle'", ID.startFreestyleOnHome)
            ).firstMatch
            try test.require(start, "Start Freestyle on Home", in: app).tap()
        }
        try waitForStart()
        try test.require(element(ID.addExercise), "Add exercise in a new freestyle workout", in: app)
    }

    private func waitForStart() throws {
        let problem = element(ID.watchStartProblem)
        let hasOpened = test.waitUntil(timeout: Timeout.healthKit, pollEvery: 0.5) { isOpen || problem.exists }
        guard !problem.exists else {
            throw test.failure("The workout didn't start on the Watch: \(problem.label)", app: app)
        }
        guard hasOpened else {
            throw test.failure("The workout screen never opened", app: app)
        }
        // A failed start opens the same screen, then says so.
        test.idle(3)
        // Taps by position don't set off the handler above, they just miss.
        let alert = springboard.alerts["Health and Fitness Data"]
        if alert.exists { alert.buttons["OK"].tap() }
        guard !element(ID.failedAction).exists else {
            throw test.failure("The workout couldn't start", app: app)
        }
    }

    // MARK: - After a crash
    /// Brings the app forward after it crashed during a workout, and gets back into it: it either carries on by
    /// itself, or is offered as unfinished. Returns which.
    func returnAfterCrash() throws -> String {
        app.activate()
        let resume = element(ID.resumeUnfinished)
        guard test.waitUntil(timeout: Timeout.healthKit, { isOpen || resume.exists }) else {
            throw test.failure("The workout wasn't there after the crash", app: app)
        }
        if isOpen { return "carried on by itself" }
        test.attachScreenshot("Unfinished workout")
        resume.tap()
        try waitForStart()
        return "offered as unfinished"
    }

    // MARK: - Workout
    /// Seconds in the workout's clock ("2 minutes, 43 seconds") or the rest's countdown ("43 seconds left of
    /// 1 minute, 30 seconds").
    func seconds(in id: String) -> TimeInterval? {
        let units: [(name: String, seconds: Int)] = [("hour", 3600), ("minute", 60), ("second", 1)]
        let parts = value(of: id).prefix(upTo: " left of").split(separator: ",").compactMap { part -> Int? in
            guard let number = part.split(whereSeparator: { !$0.isNumber }).first.flatMap({ Int($0) }),
                  let unit = units.first(where: { part.contains($0.name) }) else { return nil }
            return number * unit.seconds
        }
        return parts.isEmpty ? nil : TimeInterval(parts.reduce(0, +))
    }

    /// Whether the workout is up, full screen.
    var isOpen: Bool {
        element(ID.end).exists
    }

    /// "3 of 17 sets" as 3 and 17.
    func sets() throws -> (logged: Int, total: Int) {
        let numbers = app.screen().first(id: ID.setsBar)?.numbers ?? []
        guard numbers.count == 2 else { throw test.failure("The workout doesn't show how many sets are logged", app: app) }
        return (numbers[0], numbers[1])
    }

    /// The sets logged so far. Unlike `sets()`, it also works in a freestyle workout, which has no total.
    func loggedSets() throws -> Int {
        guard let logged = app.screen().first(id: ID.setsBar)?.numbers.first else {
            throw test.failure("The workout doesn't show how many sets are logged", app: app)
        }
        return logged
    }

    func value(of id: String) -> String {
        element(id).value as? String ?? ""
    }

    /// Taps − or + of the weight or the reps. Unfocused, each is one element, so it goes by position.
    func step(_ id: String, up: Bool) {
        element(id)
            .coordinate(withNormalizedOffset: CGVector(dx: up ? 0.86 : 0.14, dy: 0.5))
            .withOffset(CGVector(dx: 0, dy: 18))
            .tap()
    }

    /// Logs the set, by the number it has in the whole workout, and waits until it counts.
    func logSet(number: Int) throws {
        // The button ignores taps for half a second after it changes, so a tap can need repeating.
        let logged = test.waitUntil(timeout: Timeout.ui, pollEvery: 0.7) {
            if let count = app.screen().first(id: ID.setsBar)?.numbers.first, count >= number { return true }
            if !isOpen { return true } // the last set ends the workout
            let button = element(ID.logSet)
            if button.exists, button.isHittable { button.tap() }
            return false
        }
        guard logged else { throw test.failure("Set \(number) wasn't logged", app: app) }
        if number == 1 { allowNotifications() }
    }

    /// The first rest ever asks whether the app may send notifications, for the rest alert.
    private func allowNotifications() {
        let allow = springboard.alerts.buttons["Allow"]
        if allow.waitForExistence(timeout: 3) { allow.tap() }
    }

    // MARK: - Freestyle
    /// Picks the first exercises in the open picker that aren't in the workout yet, and adds them.
    func pickExercises(_ count: Int) throws {
        let rows = app.buttons.matching(identifier: ID.pickerRow)
        try test.require(rows.element(boundBy: count - 1), "\(count) exercises to pick", in: app)
        for index in 0..<count { rows.element(boundBy: index).tap() }
        test.attachScreenshot("Picked exercises")
        let add = app.buttons["Add \(count) \(count == 1 ? "Exercise" : "Exercises")"]
        try test.require(add, "the Add button of the picker", in: app).tap()
        guard add.waitForNonExistence(timeout: Timeout.ui) else {
            throw test.failure("Adding the exercises should close the picker", app: app)
        }
    }

    /// The exercises that can be removed, in order. The exercise list has to be open.
    func removableExercises() -> [String] {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Remove '")).allElementsBoundByIndex
            .map { String($0.label.dropFirst("Remove ".count)) }
    }

    func openExercises() throws {
        try test.require(element(ID.exercises), "Exercises", in: app).tap()
        try test.require(element(ID.addExerciseToList), "the exercise list", in: app)
    }

    func closeExercises() throws {
        app.buttons["Close"].firstMatch.tap()
        guard element(ID.addExerciseToList).waitForNonExistence(timeout: Timeout.ui) else {
            throw test.failure("Close didn't close the exercise list", app: app)
        }
    }

    /// Next exercise, until `isDone`: the button ignores taps for half a second after the step changes.
    func moveToNextExercise(until isDone: () -> Bool) throws {
        let moved = test.waitUntil(timeout: Timeout.ui, pollEvery: 0.7) {
            if isDone() { return true }
            let next = element(ID.nextExercise)
            if next.exists, next.isHittable { next.tap() }
            return isDone()
        }
        guard moved else { throw test.failure("Next exercise didn't move on", app: app) }
    }

    /// The rest time of the exercise, on the rest screen of a freestyle workout.
    func restTime() throws -> TimeInterval {
        try test.require(element(ID.changeRestTime), "the button for the rest time", in: app)
        guard let seconds = seconds(in: ID.changeRestTime) else {
            throw test.failure("The rest time can't be read", app: app)
        }
        return seconds
    }

    /// Opens the rest time during a rest and picks `seconds`, which has to be a multiple of 15. Done isn't tapped.
    func pickRestTime(_ seconds: TimeInterval) throws {
        try test.require(element(ID.changeRestTime), "the button for the rest time", in: app).tap()
        try test.require(element(ID.restTime), "the rest time's − and +", in: app)
        let picked = test.waitUntil(timeout: Timeout.ui * 2, pollEvery: 0.3) {
            guard let current = self.seconds(in: ID.restTime) else { return false }
            if current != seconds {
                // By the distance from the edge: the card is as wide as the iPhone, also a sideways one. Below
                // the icon, because the whole circle has to take taps.
                let isUp = current < seconds
                element(ID.restTime)
                    .coordinate(withNormalizedOffset: CGVector(dx: isUp ? 1 : 0, dy: 0.5))
                    .withOffset(CGVector(dx: isUp ? -48 : 48, dy: 18))
                    .tap()
            }
            return current == seconds
        }
        guard picked else { throw test.failure("− and + didn't get to a rest of \(Int(seconds)) s", app: app) }
    }

    func confirmRestTime() throws {
        element(ID.restTimeDone).tap()
        guard element(ID.restTimeDone).waitForNonExistence(timeout: Timeout.ui) else {
            throw test.failure("Done didn't close the rest time", app: app)
        }
    }

    func skipRestIfNeeded() throws {
        let skip = element(ID.skipRest)
        guard skip.exists else { return }
        let skipped = test.waitUntil(timeout: Timeout.ui, pollEvery: 0.7) {
            guard skip.exists else { return true }
            skip.tap()
            return false
        }
        guard skipped else { throw test.failure("Skip didn't end the rest", app: app) }
    }

    /// Waits for Workout complete, which only shows once the session is saved.
    func waitForWorkoutComplete() throws {
        guard test.waitUntil(timeout: Timeout.healthKit, { phone.closeWorkoutComplete() }) else {
            throw test.failure("Workout complete never showed up after the workout", app: app)
        }
    }

    /// Taps something in the top part of the screen, once no notification is in the way: a tap that lands on
    /// one opens the app it came from. One can still arrive in between, so Do Not Disturb should be on too.
    func tapBelowBanners(_ element: XCUIElement) throws {
        guard banner.waitForNonExistence(timeout: Timeout.ui) else {
            throw test.failure("A notification covers the app. Turn on Do Not Disturb, then rerun.", app: app)
        }
        element.tap()
    }

    func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }
}

private extension String {
    /// Everything before `text`, or all of it when it isn't there.
    func prefix(upTo text: String) -> Substring {
        self[..<(range(of: text)?.lowerBound ?? endIndex)]
    }
}

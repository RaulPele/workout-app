//
//  WorkoutManager.swift
//  WorkoutApp
//
//  Created by Raul Pele on 11.05.2023.
//

import Foundation
import HealthKit

@MainActor @Observable
class WorkoutManager: NSObject {

    // MARK: - Properties
    @ObservationIgnored let healthStore = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    @ObservationIgnored private var builder: HKLiveWorkoutBuilder?
    @ObservationIgnored private let hapticPlayer: any WorkoutHapticPlaying
    @ObservationIgnored private let sessionDelivery: any WorkoutSessionDelivering
    @ObservationIgnored private let restAlert: (any RestAlertScheduling)?
    @ObservationIgnored private let progressStore: any WorkoutProgressStoring
    @ObservationIgnored private let endOrder: WorkoutEndOrder
    @ObservationIgnored private let mirror: (any WorkoutMirroring)?
    /// What the iPhone asked of a workout that runs on the Watch.
    @ObservationIgnored private var requestLog = LiveWorkoutRequestLog()
    /// The iPhone's start that the workout came from. `nil` for one that was started here.
    @ObservationIgnored private var startID: WorkoutStartRequest.ID?
    /// What `sessionDelivery` is keeping safe while Apple Health saves. `nil` when it doesn't do that.
    @ObservationIgnored private var heldSession: WorkoutSession?
    /// Marks the workout being saved. `nil` once nothing waits for it, so a late answer from Apple Health can't
    /// touch the workout after it.
    @ObservationIgnored private var savingID: UUID?
    @ObservationIgnored private var saveTimeLimitTask: Task<Void, Never>?
    @ObservationIgnored private var restTask: Task<Void, Never>?
    @ObservationIgnored private var isFinalizing = false
    @ObservationIgnored private var recoveryTask: Task<Void, Never>?
    /// How long Apple Health gets to save, with `.saveFirst`, before the workout is over without it.
    private static let saveTimeLimit: Duration = .seconds(20)
    private static let saveFailureMessage = "This workout couldn't be saved to Apple Health."
    private static let startFailureMessage = "Check that Health access is allowed for this app, then try again."
    @ObservationIgnored let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: "WorkoutManager"
    )

    private(set) var lifecycle: WorkoutLifecycle = .idle {
        didSet {
            if oldValue.isInProgress, !lifecycle.isInProgress {
                mirror?.stop()
            }
        }
    }
    private(set) var running = false
    /// Paused by the user or the system. Not the same as not `running`, which is also so before the start.
    private(set) var isPaused = false {
        didSet {
            if isPaused != oldValue {
                mirror?.stateDidChange()
            }
        }
    }

    // MARK: - Workout exercises
    /// Progress of the active workout. Owned here, not by a view, so every end path
    /// can save the logged exercises. Persisted on every change for crash recovery.
    private(set) var progress: WorkoutProgress? {
        didSet {
            guard progress != oldValue else { return }
            if let progress {
                progressStore.save(progress)
            } else {
                progressStore.clear()
            }
            mirror?.stateDidChange()
        }
    }
    /// Saved progress whose HealthKit session couldn't be recovered (e.g. the app was
    /// force-quit). The user can resume it in a new session or discard it.
    private(set) var interruptedProgress: WorkoutProgress?
    /// Exercises captured when the workout ended; these are what get delivered.
    private(set) var exercisesToSave: [PerformedExercise] = []

    // MARK: - Workout metrics
    private(set) var workout: HKWorkout?
    private(set) var heartRate: Double = 0 {
        didSet {
            if currentHeartRate != oldValue.wholeReading {
                mirror?.stateDidChange()
            }
        }
    }
    private(set) var activeEnergyBurned: Double = 0 {
        didSet {
            if currentActiveEnergy != oldValue.wholeReading {
                mirror?.stateDidChange()
            }
        }
    }
    private(set) var averageHeartRate: Double = 0

    // MARK: - Initializers
    init(
        hapticPlayer: any WorkoutHapticPlaying,
        sessionDelivery: any WorkoutSessionDelivering,
        restAlert: (any RestAlertScheduling)? = nil,
        progressStore: any WorkoutProgressStoring = FileWorkoutProgressStore(),
        endOrder: WorkoutEndOrder = .sessionFirst,
        mirror: (any WorkoutMirroring)? = nil
    ) {
        self.hapticPlayer = hapticPlayer
        self.sessionDelivery = sessionDelivery
        self.restAlert = restAlert
        self.progressStore = progressStore
        self.endOrder = endOrder
        self.mirror = mirror
        super.init()
    }

    // MARK: - Computed Properties
    var isShowingSummary: Bool {
        lifecycle.isShowingSummary
    }

    /// Beats per minute. `nil` without a reading.
    var currentHeartRate: Int? {
        heartRate.wholeReading
    }

    /// Kilocalories. `nil` without a reading.
    var currentActiveEnergy: Int? {
        activeEnergyBurned.wholeReading
    }

    var workoutStartDate: Date? {
        builder?.startDate
    }

    func elapsedTime(at date: Date) -> TimeInterval {
        builder?.elapsedTime(at: date) ?? 0
    }

    // MARK: - Public Methods
    func requestAuthorization() async {
        let typesToShare: Set = [
            HKQuantityType.workoutType()
        ]

        let typesToRead: Set<HKObjectType> = [
            HKQuantityType(.heartRate),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.basalEnergyBurned),
            HKObjectType.activitySummaryType()
        ]

        do {
            try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)
        } catch {
            logger.error("Error while requesting authorization: \(error.localizedDescription)")
        }
    }

    func updateMetrics(for statistics: HKStatistics?) {
        guard let statistics else { return }

        switch statistics.quantityType {
        case HKQuantityType(.heartRate):
            let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
            heartRate = statistics.mostRecentQuantity()?.doubleValue(for: heartRateUnit) ?? 0
            averageHeartRate = statistics.averageQuantity()?.doubleValue(for: heartRateUnit) ?? 0

        case HKQuantityType(.activeEnergyBurned):
            activeEnergyBurned = statistics.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
        default:
            return
        }
    }

    func togglePauseWorkout() {
        running ? pauseWorkout() : resumeWorkout()
    }

    func pauseWorkout() {
        guard let session else { return }
        session.pause()
        hapticPlayer.play(.stop)
    }

    func resumeWorkout() {
        guard let session else { return }
        session.resume()
        hapticPlayer.play(.start)
    }

    /// The single end path, used by Controls and the final set. Captures the logged
    /// exercises and shows the summary right away; saving finishes in `finalize`.
    func endWorkout() {
        guard lifecycle.isInProgress else { return }
        beginSaving()

        if let session, session.state != .ended {
            if endOrder == .saveFirst, session.state == .running || session.state == .paused {
                session.stopActivity(with: .now) // finalize runs when the session reports .stopped, then ends it
            } else {
                session.end() // finalize runs when the session reports .ended
            }
        } else {
            Task { await finalize(endDate: .now) }
        }
    }

    /// Ends the running workout without saving it: nothing goes to Apple Health or is delivered, and the
    /// logged sets are deleted. Skips the summary.
    func discardActiveWorkout() {
        guard lifecycle.isInProgress else { return }
        let discardedSession = session
        let discardedBuilder = builder

        // Detaches the session first, so its `.ended` callback can't reach `finalize`, which saves.
        resetWorkout()
        discardedBuilder?.discardWorkout()
        discardedSession?.end()
    }

    /// Closes the summary once saving has finished or failed, and resets for the next workout.
    func dismissSummary() {
        switch lifecycle {
        case .finished, .saveFailed:
            resetWorkout()
        case .idle, .starting, .failedToStart, .active, .saving:
            return
        }
    }

    /// Abandons a workout that failed to start, returning to the workout list.
    func discardWorkout() {
        guard case .failedToStart = lifecycle else { return }
        resetWorkout()
    }

    /// Like `discardWorkout()`, for a resumed workout: its logged sets are kept, and offered again through
    /// `interruptedProgress`.
    func putBackInterruptedWorkout() {
        guard case .failedToStart = lifecycle, let unfinished = progress else { return }
        resetWorkout()
        progressStore.save(unfinished)
        interruptedProgress = unfinished
    }

    /// Stops showing the last heart rate, when newer ones may not be readable. The next reading shows again.
    func forgetHeartRate() {
        heartRate = 0
    }

    // MARK: - Exercise Tracking
    /// Logs a set for the current exercise and ends the workout after its final set.
    /// - Parameter set: The one that was on screen. Nothing is logged if it isn't the current set any more, such
    ///   as when it was logged on the other device meanwhile.
    /// - Returns: Whether it was logged.
    @discardableResult
    func logSet(_ set: WorkoutSetID, reps: Int, weight: Double) -> Bool {
        guard lifecycle.isInProgress, progress?.currentSetID == set,
              let outcome = progress?.logSet(reps: reps, weight: weight, at: .now) else { return false }

        switch outcome {
        case .resting:
            if session?.state == .paused {
                progress?.pauseRest(at: .now)
            }
            scheduleRestEnd()
        case .nextExercise:
            break
        case .workoutComplete:
            endWorkout()
        }
        return true
    }

    /// Skips what's left of the rest, and signals the next set.
    func finishRest() {
        guard lifecycle.isInProgress, progress?.isResting == true else { return }
        restAlert?.cancel()
        endRest()
    }

    func swapCurrentExercise(with exercise: Exercise) {
        guard lifecycle.isInProgress else { return }
        progress?.swapCurrentExercise(with: exercise)
    }

    // MARK: - Freestyle
    func addExercises(_ exercises: [Exercise]) {
        guard lifecycle.isInProgress else { return }
        progress?.addExercises(exercises)
    }

    /// Goes to the next exercise that's lined up, or to none. Skips what's left of the rest.
    func moveToNextExercise() {
        guard lifecycle.isInProgress, progress?.canMoveOn == true else { return }
        cancelRest()
        progress?.moveToNextExercise(at: .now)
    }

    /// Goes to any added exercise, also one with logged sets. Skips what's left of the rest.
    func switchExercise(to exercise: Exercise) {
        guard lifecycle.isInProgress, let progress, progress.isFreestyle,
              progress.currentExercise?.id != exercise.id else { return }
        cancelRest()
        self.progress?.switchExercise(to: exercise, at: .now)
    }

    /// Takes out an exercise that has no logged sets.
    func removeExercise(_ exercise: Exercise) {
        guard lifecycle.isInProgress else { return }
        progress?.removeExercise(exercise)
    }

    /// Sets the rest of the current exercise and of those without sets. A rest that's running gets it too, with
    /// its alert, and ends if it has lasted that long already.
    func setRestTime(_ restTime: TimeInterval) {
        guard lifecycle.isInProgress, progress?.isFreestyle == true else { return }
        progress?.setRestTime(restTime)
        guard let progress, progress.isResting, !progress.isRestPaused else { return }
        if progress.restRemaining(at: .now) > 0 {
            scheduleRestEnd()
        } else {
            finishRest()
        }
    }

    // MARK: - Starting
    /// Starts a HealthKit session for `template`, keeping any progress already logged
    /// (e.g. when retrying). Safe to call repeatedly, such as when the view's `.task`
    /// re-runs: it does nothing unless idle or retrying after a failed start.
    /// - Parameter isFreestyle: Exercises are added along the way, and only End ends the workout.
    func startWorkout(template: Workout, isFreestyle: Bool = false) async {
        // Let a launch-time recovery finish first; it may restore this or another workout.
        await recoveryTask?.value

        switch lifecycle {
        case .idle:
            break
        case .failedToStart:
            startID = nil // retried by hand, after the iPhone was told that it can't start
        case .starting, .active, .saving, .finished, .saveFailed:
            return
        }
        guard session == nil else { return }
        if let progress, progress.template.id != template.id { return }

        lifecycle = .starting
        let startDate = Date.now
        if progress == nil {
            progress = WorkoutProgress(template: template, startDate: startDate, isFreestyle: isFreestyle)
        }

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor

        let newSession: HKWorkoutSession
        do {
            newSession = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
        } catch {
            logger.error("Error while creating session: \(error.localizedDescription)")
            lifecycle = .failedToStart(message: Self.startFailureMessage)
            hapticPlayer.play(.failure)
            return
        }

        let newBuilder = newSession.associatedWorkoutBuilder()
        newBuilder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
        attach(session: newSession, builder: newBuilder)
        newSession.startActivity(with: startDate)

        do {
            try await newBuilder.beginCollection(at: startDate)
            guard lifecycle == .starting, session === newSession else { return } // discarded while starting
            lifecycle = .active
            hapticPlayer.play(.start)
            startMirroring()
        } catch {
            logger.error("Error in builder's beginCollection method: \(error.localizedDescription)")
            // Ended or discarded while starting; that path owns it.
            guard lifecycle == .starting, session === newSession else { return }
            detachSession()
            newSession.end()
            lifecycle = .failedToStart(message: Self.startFailureMessage)
            hapticPlayer.play(.failure)
        }
    }

    // MARK: - Private Methods
    private func attach(session: HKWorkoutSession, builder: HKLiveWorkoutBuilder) {
        session.delegate = self
        builder.delegate = self
        self.session = session
        self.builder = builder
    }

    private func startMirroring() {
        guard let mirror, let session, let progress else { return }
        mirror.start(session, startDate: progress.startDate) { [weak self] in
            self?.makeLiveUpdate()
        }
    }

    private func makeLiveUpdate() -> LiveWorkoutUpdate? {
        guard lifecycle.isInProgress, let progress else { return nil }
        let now = Date.now
        return LiveWorkoutUpdate(
            sentAt: now,
            progress: progress.withoutExerciseDetails,
            isPaused: isPaused,
            elapsedTime: elapsedTime(at: now),
            heartRate: currentHeartRate,
            activeEnergy: currentActiveEnergy,
            declinedRequestIDs: requestLog.declinedIDs,
            startID: startID
        )
    }

    private func detachSession() {
        session?.delegate = nil
        builder?.delegate = nil
        session = nil
        builder = nil
    }

    /// Ends the rest on time from a task rather than a view's timeline, so it fires with
    /// the screen off (the active workout session keeps the app running).
    private func scheduleRestEnd() {
        cancelRestTimer()
        guard let progress, progress.isResting, !progress.isRestPaused else { return }
        restAlert?.schedule(for: progress)

        let remaining = progress.restRemaining(at: .now)
        restTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(remaining))
            } catch {
                return // cancelled: rest skipped, workout paused or ended
            }
            self?.endRest() // leaves the alert alone: it's due at this very moment
        }
    }

    private func endRest() {
        guard lifecycle.isInProgress, progress?.isResting == true else { return }
        cancelRestTimer()
        progress?.finishRest(at: .now)
        hapticPlayer.play(.start)
    }

    private func cancelRestTimer() {
        restTask?.cancel()
        restTask = nil
    }

    /// The rest won't run out by itself: it's paused, or the workout is over.
    private func cancelRest() {
        cancelRestTimer()
        restAlert?.cancel()
    }

    private func resetWorkout() {
        cancelRest()
        cancelSaveTimeLimit()
        detachSession()
        savingID = nil
        workout = nil
        progress = nil
        exercisesToSave = []
        heldSession = nil
        requestLog = LiveWorkoutRequestLog()
        startID = nil
        isFinalizing = false
        lifecycle = .idle
        running = false
        isPaused = false

        activeEnergyBurned = 0
        averageHeartRate = 0
        heartRate = 0
    }

    private func beginSaving() {
        cancelRest()
        exercisesToSave = progress?.exercisesToSave ?? []
        lifecycle = .saving
        savingID = UUID()
        holdLoggedSets()
        if endOrder == .saveFirst {
            startSaveTimeLimit()
        }
    }

    /// Has the logged sets kept safe before Apple Health is asked to save, which can take a while or never
    /// finish on a locked iPhone. Does nothing where the delivery doesn't hold sessions (the Watch).
    private func holdLoggedSets() {
        guard let progress, !exercisesToSave.isEmpty else { return }
        let endDate = Date.now
        let session = makeSession(
            id: UUID(),
            progress: progress,
            exercises: exercisesToSave,
            workout: nil,
            endDate: endDate,
            unsavedDuration: builder?.elapsedTime(at: endDate)
        )
        guard sessionDelivery.hold(session) else { return }
        heldSession = session
        progressStore.clear() // the held session has the sets now; recovering them too would save them twice
    }

    private func startSaveTimeLimit() {
        saveTimeLimitTask = Task { [weak self] in
            do {
                try await Task.sleep(for: Self.saveTimeLimit)
            } catch {
                return // cancelled: Apple Health answered
            }
            self?.stopWaitingForSave()
        }
    }

    private func cancelSaveTimeLimit() {
        saveTimeLimitTask?.cancel()
        saveTimeLimitTask = nil
    }

    /// Apple Health isn't answering: delivers the held sets as they are, and lets the workout be closed. Health
    /// can still finish afterwards, and then the session is delivered again with its numbers.
    private func stopWaitingForSave() {
        guard lifecycle == .saving else { return }
        logger.error("Apple Health hasn't answered; finishing the workout without it")
        let endedWorkout = makeEndedWorkout()
        let endDate = heldSession?.endDate ?? .now
        let isAlreadySaving = isFinalizing

        if let heldSession {
            sessionDelivery.deliver(heldSession)
        }
        isFinalizing = true
        savingID = nil
        lifecycle = .saveFailed(message: Self.saveFailureMessage)
        hapticPlayer.play(.failure)

        if !isAlreadySaving {
            Task { await save(endedWorkout, endDate: endDate) } // the session never reported that it stopped
        }
    }

    /// Saves the workout to HealthKit and delivers the logged exercises.
    /// Always leaves the summary in `.finished` or `.saveFailed` so it can be dismissed.
    private func finalize(endDate: Date) async {
        guard lifecycle == .saving, !isFinalizing else { return }
        isFinalizing = true
        await save(makeEndedWorkout(), endDate: endDate)
    }

    private func makeEndedWorkout() -> EndedWorkout {
        EndedWorkout(
            savingID: savingID,
            session: session,
            builder: builder,
            progress: progress,
            exercises: exercisesToSave,
            heldSession: heldSession
        )
    }

    /// Works on a copy, because the manager can have moved on to another workout by the time Apple Health
    /// answers.
    private func save(_ endedWorkout: EndedWorkout, endDate: Date) async {
        var savedWorkout: HKWorkout?
        var didSave = false
        if let builder = endedWorkout.builder {
            do {
                try await builder.endCollection(at: endDate)
                savedWorkout = try await builder.finishWorkout()
                didSave = true
            } catch {
                logger.error("Error finalizing workout: \(error.localizedDescription)")
            }
        } else {
            logger.error("Cannot save workout: no workout builder")
        }

        let isAwaited = savingID != nil && savingID == endedWorkout.savingID
        if isAwaited || savedWorkout != nil {
            deliverWorkoutSession(of: endedWorkout, workout: savedWorkout, endDate: endDate)
        }
        if endOrder == .saveFirst, let session = endedWorkout.session, session.state != .ended {
            session.end()
        }
        guard isAwaited else { return }

        cancelSaveTimeLimit()
        workout = savedWorkout
        progressStore.clear() // delivered (or nothing to deliver); don't offer it for recovery
        lifecycle = didSave ? .finished : .saveFailed(message: Self.saveFailureMessage)
        hapticPlayer.play(didSave ? .success : .failure)
    }

    /// Delivers the session even if the HealthKit save failed, so logged sets aren't lost.
    private func deliverWorkoutSession(of endedWorkout: EndedWorkout, workout: HKWorkout?, endDate: Date) {
        guard let progress = endedWorkout.progress else { return }
        guard workout != nil || !endedWorkout.exercises.isEmpty else {
            logger.info("No workout saved and no sets logged; nothing to deliver")
            return
        }

        let workoutSession = makeSession(
            id: endedWorkout.heldSession?.id ?? workout?.uuid ?? UUID(),
            progress: progress,
            exercises: endedWorkout.exercises,
            workout: workout,
            endDate: endDate,
            unsavedDuration: endedWorkout.heldSession?.duration
        )

        logger.info("Delivering workout session with id: \(workoutSession.id) and \(endedWorkout.exercises.count) exercises")
        sessionDelivery.deliver(workoutSession)
    }

    /// - Parameter unsavedDuration: The duration when there's no `workout` to take it from. Without it,
    ///   it's the whole time from start to end.
    private func makeSession(
        id: UUID,
        progress: WorkoutProgress,
        exercises: [PerformedExercise],
        workout: HKWorkout?,
        endDate: Date,
        unsavedDuration: TimeInterval?
    ) -> WorkoutSession {
        let startDate = workout?.startDate ?? progress.startDate
        var workoutSession = WorkoutSession(
            id: id,
            workoutTemplate: progress.planToSave,
            performedExercises: exercises
        )
        workoutSession.title = startDate.toMMMdd()
        workoutSession.startDate = startDate
        workoutSession.endDate = endDate
        workoutSession.duration = workout?.duration ?? unsavedDuration ?? endDate.timeIntervalSince(startDate)
        workoutSession.activeCalories = workout?.activeEnergyBurned
        workoutSession.averageHeartRate = workout?.averageHeartRate
        workoutSession.totalCalories = workout?.totalCalories
        return workoutSession
    }
}

// MARK: - Readings
private extension Double {
    /// Rounded, or `nil` for 0, which means there's no reading.
    var wholeReading: Int? {
        self > 0 ? Int(rounded()) : nil
    }
}

// MARK: - EndedWorkout
extension WorkoutManager {
    /// What saving a workout needs, taken when it ended.
    private struct EndedWorkout {
        let savingID: UUID?
        let session: HKWorkoutSession?
        let builder: HKLiveWorkoutBuilder?
        let progress: WorkoutProgress?
        let exercises: [PerformedExercise]
        let heldSession: WorkoutSession?
    }
}

// MARK: - Previews
#if DEBUG
extension WorkoutManager {
    /// A manager with an in-progress workout and no HealthKit session, for previews.
    static func preview(progress: WorkoutProgress?) -> WorkoutManager {
        let workoutManager = WorkoutManager(
            hapticPlayer: MockedWorkoutHapticPlayer(),
            sessionDelivery: MockedWorkoutSessionDelivery(),
            progressStore: InMemoryWorkoutProgressStore()
        )
        workoutManager.progress = progress
        workoutManager.lifecycle = progress == nil ? .idle : .active
        return workoutManager
    }
}
#endif

// MARK: - Recovery
extension WorkoutManager {

    /// Called at launch: tries to recover a session only if progress was saved.
    func recoverActiveWorkoutIfNeeded() async {
        guard progressStore.load() != nil else { return }
        await recoverActiveWorkout()
    }

    /// Re-attaches to a workout session that survived an app crash and restores the
    /// logged progress. If no session is left (e.g. after a force-quit) but progress
    /// was saved, it is offered through `interruptedProgress` instead.
    func recoverActiveWorkout() async {
        if recoveryTask != nil {
            await waitForRecovery()
            return
        }
        guard lifecycle == .idle, session == nil else { return }

        let task = Task { await performRecovery() }
        recoveryTask = task
        await task.value
        recoveryTask = nil
    }

    /// Returns once it's known whether there was a workout to recover.
    func waitForRecovery() async {
        await recoveryTask?.value
    }

    private func performRecovery() async {
        let savedProgress = progressStore.load()
        let recoveredSession: HKWorkoutSession?
        do {
            let session = try await healthStore.recoverActiveWorkoutSession()
            // On the iPhone this can be the Watch's workout, which it only shows. Saving and ending that one here
            // would end it on the Watch.
            recoveredSession = session?.type == .mirrored ? nil : session
        } catch {
            logger.error("Error recovering workout session: \(error.localizedDescription)")
            recoveredSession = nil
        }

        guard let recoveredSession else {
            if let savedProgress, savedProgress.loggedSetCount > 0 {
                interruptedProgress = savedProgress
            } else {
                progressStore.clear() // nothing worth offering
            }
            return
        }

        logger.info("Recovered workout session in state \(recoveredSession.state.rawValue)")
        if savedProgress == nil, endOrder == .saveFirst {
            Task { await saveLeftoverSession(recoveredSession) }
            return
        }

        let recoveredBuilder = recoveredSession.associatedWorkoutBuilder()
        recoveredBuilder.dataSource = HKLiveWorkoutDataSource(
            healthStore: healthStore,
            workoutConfiguration: recoveredSession.workoutConfiguration
        )
        attach(session: recoveredSession, builder: recoveredBuilder)
        interruptedProgress = nil
        progress = savedProgress
        running = recoveredSession.state == .running
        isPaused = recoveredSession.state == .paused
        lifecycle = .active

        switch recoveredSession.state {
        case .running where savedProgress != nil:
            scheduleRestEnd() // a rest that ran out while the app was down ends now
            startMirroring()
        case .paused where savedProgress != nil:
            progress?.pauseRest(at: .now)
            startMirroring()
        default:
            endWorkout() // nothing to continue; save what HealthKit recorded
        }
    }

    /// With `.saveFirst`, a session without saved progress is one that ended just before the app closed: its
    /// sets were handed to `sessionDelivery`, but Apple Health hadn't saved it. That's finished here, out of
    /// sight, so another workout can start meanwhile.
    private func saveLeftoverSession(_ leftoverSession: HKWorkoutSession) async {
        let leftoverBuilder = leftoverSession.associatedWorkoutBuilder()
        do {
            try await leftoverBuilder.endCollection(at: leftoverSession.endDate ?? .now)
            _ = try await leftoverBuilder.finishWorkout()
        } catch {
            logger.error("Error saving a leftover workout session: \(error.localizedDescription)")
        }
        if leftoverSession.state != .ended {
            leftoverSession.end()
        }
    }

    /// Continues an interrupted workout. `WorkoutsFlowCoordinator` then shows
    /// `ActiveWorkoutView`, whose `.task` starts a new session with this progress.
    func resumeInterruptedWorkout(_ interrupted: WorkoutProgress) {
        guard lifecycle == .idle, session == nil else { return }
        interruptedProgress = nil
        progress = interrupted
    }

    func discardInterruptedWorkout() {
        restAlert?.cancel() // set before the app closed
        interruptedProgress = nil
        progressStore.clear()
    }

    /// Hides the prompt but keeps the saved progress, so it is offered again next launch.
    func dismissInterruptedWorkoutPrompt() {
        interruptedProgress = nil
    }
}

// MARK: - Session State
extension WorkoutManager {

    fileprivate func handleStateChange(of workoutSession: HKWorkoutSession, to state: HKWorkoutSessionState, date: Date) async {
        guard workoutSession === session else { return }
        running = state == .running
        isPaused = state == .paused

        switch state {
        case .paused:
            cancelRest()
            progress?.pauseRest(at: date)
        case .running:
            progress?.resumeRest(at: date)
            scheduleRestEnd()
        case .ended:
            if lifecycle.isInProgress {
                beginSaving() // the system ended the session, not the user
            }
            await finalize(endDate: date)
        case .stopped where endOrder == .saveFirst:
            await finalize(endDate: date) // does nothing unless `endWorkout` stopped it
        default:
            break
        }
    }

    /// With `.saveFirst`, a session that fails may never report `.stopped` or `.ended`: save what there is
    /// rather than wait for it. Without End, that's only for a failure that ended the session, such as another
    /// app starting a workout. Others leave it running.
    fileprivate func handleFailure(of workoutSession: HKWorkoutSession, error: any Error) async {
        guard endOrder == .saveFirst, workoutSession === session else { return }
        if lifecycle == .active {
            let isOver = workoutSession.state == .ended || workoutSession.state == .stopped
            guard isOver || (error as? HKError)?.code == .errorAnotherWorkoutSessionStarted else { return }
            beginSaving()
        }
        await finalize(endDate: .now)
    }
}

// MARK: - Started from the iPhone
extension WorkoutManager {

    /// Starts the iPhone's workout. Does nothing when there's another, also an unfinished one, whose sets this
    /// would overwrite.
    func startWorkout(from request: WorkoutStartRequest) async {
        guard lifecycle == .idle, session == nil, progress == nil, interruptedProgress == nil else { return }
        startID = request.id
        await startWorkout(template: request.workout, isFreestyle: request.isFreestyle)
    }

    /// Whether the running workout came from one of these starts, and nothing was logged in it.
    func isUnused(from startIDs: [WorkoutStartRequest.ID]) -> Bool {
        guard let startID, startIDs.contains(startID) else { return false }
        return progress?.loggedSetCount == 0
    }

    func showOnPhone() {
        mirror?.showNow()
    }
}

// MARK: - Requests from the iPhone
extension WorkoutManager {

    /// The iPhone gets the state after each one, which is how it knows what became of it.
    fileprivate func receive(_ data: [Data]) {
        for item in data {
            do {
                if case .request(let request) = try WatchPayload.decode(LiveWorkoutMessage.self, from: item) {
                    handle(request)
                }
            } catch {
                logger.error("Couldn't read what the iPhone asked: \(error.localizedDescription)")
            }
        }
        mirror?.updateWasRequested()
    }

    /// Does nothing when it's for another workout, came too late, or was here before.
    func handle(_ request: LiveWorkoutRequest, at date: Date = .now) {
        guard lifecycle.isInProgress, let progress, progress.startDate == request.workoutStartDate,
              !requestLog.contains(request) else { return }
        guard !request.isExpired(at: date) else {
            logger.error("Ignored a request from the iPhone that's \(date.timeIntervalSince(request.sentAt)) s old")
            return
        }
        let isDone = perform(request.action, on: progress)
        if lifecycle.isInProgress { // discarding has reset everything
            requestLog.add(request, isDone: isDone)
        }
    }

    /// - Returns: `false` when the workout has changed since the iPhone asked, so nothing was done.
    private func perform(_ action: LiveWorkoutRequest.Action, on progress: WorkoutProgress) -> Bool {
        switch action {
        case .logSet(let set, let reps, let weight):
            return logSet(set, reps: reps, weight: weight)
        case .skipRest(let set):
            guard progress.isResting, progress.currentSetID == set else { return false }
            finishRest()
        case .swapExercise(let set, let exerciseID):
            guard progress.canSwap, progress.currentSetID == set,
                  let exercise = progress.remainingExercises.first(where: { $0.id == exerciseID }) else { return false }
            swapCurrentExercise(with: exercise)
        case .pause:
            guard !isPaused else { return false }
            pauseWorkout()
        case .resume:
            guard isPaused else { return false }
            resumeWorkout()
        case .end:
            endWorkout()
        case .discard(let loggedSetCount):
            guard progress.loggedSetCount == loggedSetCount else { return false }
            discardActiveWorkout()
        case .addExercises(let exercises):
            guard progress.isFreestyle else { return false }
            addExercises(exercises)
        case .moveToNextExercise(let exerciseID):
            guard progress.canMoveOn, progress.currentExerciseID == exerciseID else { return false }
            moveToNextExercise()
        case .switchExercise(let exerciseID):
            guard progress.isFreestyle,
                  let exercise = progress.exerciseQueue.first(where: { $0.id == exerciseID }) else { return false }
            switchExercise(to: exercise)
        case .removeExercise(let exerciseID):
            guard progress.isFreestyle, let exercise = progress.exerciseQueue.first(where: { $0.id == exerciseID }),
                  progress.loggedSets(of: exercise).isEmpty else { return false }
            removeExercise(exercise)
        case .setRestTime(let restTime, let exerciseID):
            guard progress.isFreestyle, progress.currentExercise?.id == exerciseID else { return false }
            setRestTime(restTime)
        }
        return true
    }
}

// MARK: - HKWorkoutSessionDelegate
extension WorkoutManager: HKWorkoutSessionDelegate {

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        Task { @MainActor in
            await self.handleStateChange(of: workoutSession, to: toState, date: date)
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        logger.error("Workout session failed with error: \(error.localizedDescription)")
        Task { @MainActor in
            await self.handleFailure(of: workoutSession, error: error)
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        Task { @MainActor in
            guard workoutSession === self.session else { return }
            self.receive(data)
        }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: (any Error)?) {
        if let error {
            logger.error("Disconnected from the iPhone: \(error.localizedDescription)")
        }
        Task { @MainActor in
            self.mirror?.sessionDidDisconnect(workoutSession)
        }
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate
extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
    }

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType else {
                continue
            }

            let statistics = workoutBuilder.statistics(for: quantityType)
            Task { @MainActor in
                updateMetrics(for: statistics)
            }
        }
    }
}

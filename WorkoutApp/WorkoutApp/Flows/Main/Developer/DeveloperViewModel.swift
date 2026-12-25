//
//  DeveloperViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 08.12.2026.
//

#if DEBUG
import Combine
import Foundation
import Observation

// MARK: - DeveloperViewModel
/// The DEBUG developer screen: puts realistic sample data on the device, finishes a workout the
/// way the watch does, sets up any streak, removes only what it added, and reads out the stats engine's numbers.
///
/// Everything it creates is recorded by ID in `SampleDataStore`; it never deletes anything else.
/// It never reads from or writes to Apple Health.
@MainActor
@Observable
final class DeveloperViewModel {

    // MARK: - Properties
    var historyLength: SampleHistoryLength = .oneYear
    /// "Set up a streak": its length, and how many days ago its latest workout was.
    var streakLength = 12
    var streakLastWorkoutDaysAgo = 0
    var selectedTemplateID: UUID?
    var finishesWithPR = true
    var isConfirmingRemoval = false
    var selectedMoment: DeveloperMoment = .hatch
    /// The moment that's playing, full screen.
    var replay: WorkoutCompleteViewModel?
    private(set) var isWorking = false
    private(set) var statusMessage: String?
    private(set) var sessions: [WorkoutSession] = []
    private(set) var templates: [Workout] = []
    private(set) var libraryDefinitions: [ExerciseDefinition] = []
    private(set) var record = SampleDataRecord()
    private(set) var stats: WorkoutStats?

    @ObservationIgnored private let sessionRepository: any WorkoutSessionRepository
    @ObservationIgnored private let templateRepository: any WorkoutRepository
    @ObservationIgnored private let libraryRepository: any UserExerciseLibraryRepositoryProtocol
    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
    @ObservationIgnored private let sampleStore: SampleDataStore
    @ObservationIgnored private let sessionInbox: WorkoutSessionInbox
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Initializers
    /// `sessionInbox` defaults to one over `sessionRepository` in the inbox folder the watch's
    /// sessions go through, so a finished workout takes the same store → drain → save path.
    init(
        sessionRepository: any WorkoutSessionRepository,
        templateRepository: any WorkoutRepository,
        libraryRepository: any UserExerciseLibraryRepositoryProtocol,
        statsService: any WorkoutStatsServiceProtocol,
        dragonRepository: any DragonStateRepositoryProtocol,
        sampleStore: SampleDataStore = .shared,
        sessionInbox: WorkoutSessionInbox? = nil
    ) {
        self.sessionRepository = sessionRepository
        self.templateRepository = templateRepository
        self.libraryRepository = libraryRepository
        self.statsService = statsService
        self.sampleStore = sampleStore
        self.sessionInbox = sessionInbox ?? WorkoutSessionInbox(
            repository: sessionRepository,
            dragonRepository: dragonRepository
        )
        subscribe()
    }

    /// A year of training for the moments to come from. Only ever in memory.
    @ObservationIgnored private lazy var momentHistory = SampleHistory(weeks: 52)

    // MARK: - Computed Properties
    var hasSampleData: Bool {
        !record.isEmpty
    }

    /// The workout "Finish a workout now" uses: the chosen one, or the first.
    var selectedTemplate: Workout? {
        templates.first { $0.id == selectedTemplateID } ?? templates.first
    }

    /// Sessions these tools didn't add.
    var realSessionCount: Int {
        sessions.count { !record.sessionIDs.contains($0.id) }
    }

    /// Real and sample counts of sessions, workouts and library exercises on this device.
    var dataCounts: [StatItem] {
        let sampleSessions = sessions.count - realSessionCount
        let sampleTemplates = templates.count { record.templateIDs.contains($0.id) }
        let sampleExercises = libraryDefinitions.count { record.exerciseDefinitionIDs.contains($0.id) }
        return [
            StatItem(label: "Real sessions", value: realSessionCount.formatted()),
            StatItem(label: "Real workouts", value: (templates.count - sampleTemplates).formatted()),
            StatItem(label: "Real exercises", value: (libraryDefinitions.count - sampleExercises).formatted()),
            StatItem(label: "Sample sessions", value: sampleSessions.formatted()),
            StatItem(label: "Sample workouts", value: sampleTemplates.formatted()),
            StatItem(label: "Sample exercises", value: sampleExercises.formatted())
        ]
    }

    /// What "Remove sample data" will delete, for its confirmation.
    var removalSummary: String {
        let sessionCount = sessions.count { record.sessionIDs.contains($0.id) }
        let templateCount = templates.count { record.templateIDs.contains($0.id) }
        let exerciseCount = libraryDefinitions.count { record.exerciseDefinitionIDs.contains($0.id) }
        return "Deletes the \(sessionCount) sessions, \(templateCount) workouts and \(exerciseCount) exercises "
            + "these tools added. Your own sessions, workouts and exercises stay."
    }

    /// The stats engine's numbers, to check against History before any stats screen exists.
    var readOut: [DeveloperReadOutItem] {
        guard let stats else { return [] }
        let comparison = stats.weekComparison()
        let firstDay = comparison.week.start.formatted(.dateTime.weekday(.abbreviated))
        let today = stats.now.formatted(.dateTime.weekday(.abbreviated))
        let lastWeekDays = firstDay == today ? firstDay : "\(firstDay)–\(today)"
        let streak = stats.trainingStreak()
        let heat = stats.streakHeat()
        let achievements = stats.achievements()

        return [
            DeveloperReadOutItem(title: "Current streak", value: Self.streakText(for: streak.current)),
            DeveloperReadOutItem(title: "Longest streak", value: Self.streakText(for: streak.longest)),
            DeveloperReadOutItem(title: "Last day to train", value: Self.lastDayText(for: streak)),
            DeveloperReadOutItem(title: "Heat", value: "\(heat.value) · \(heat.band.title)"),
            DeveloperReadOutItem(title: "Dragon stage", value: Self.stageText(for: stats)),
            DeveloperReadOutItem(
                title: "Achievements, \(achievements.count(where: \.isUnlocked)) of \(achievements.count) unlocked",
                value: achievements.map { Self.text(for: $0, in: stats) }.joined(separator: "\n")
            ),
            DeveloperReadOutItem(title: "This week so far", value: Self.text(for: comparison.thisWeek)),
            DeveloperReadOutItem(title: "Last week, \(lastWeekDays)", value: Self.text(for: comparison.lastWeek)),
            DeveloperReadOutItem(title: "Change vs last week", value: Self.changeText(for: comparison)),
            DeveloperReadOutItem(title: "Volume per day this week", value: Self.dailyVolumeText(for: comparison)),
            DeveloperReadOutItem(title: "Fastest-improving lift, 8 weeks", value: Self.liftText(for: stats.fastestImprovingLift(for: .eightWeeks))),
            DeveloperReadOutItem(title: "Last session", value: Self.lastSessionText(in: stats)),
            DeveloperReadOutItem(title: "Most recent lift", value: Self.recentLiftText(in: stats)),
            DeveloperReadOutItem(title: "Sets by muscle group, 4 weeks", value: Self.muscleGroupText(for: stats.setsByMuscleGroup(for: .fourWeeks))),
            DeveloperReadOutItem(title: "Workouts last done", value: Self.lastDoneText(for: templates, in: stats)),
            DeveloperReadOutItem(title: "All time", value: Self.text(for: stats.allTimeTotals))
        ]
    }

    // MARK: - Loading
    func load() async {
        record = await sampleStore.record()
        do {
            try await sessionRepository.loadData()
            try await templateRepository.loadData()
            try await libraryRepository.loadData()
        } catch {
            statusMessage = "Loading failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Actions
    /// Adds Push, Pull and Leg Day, and the catalog exercises they use to the library.
    func addSampleWorkouts() async {
        await perform {
            let added = try await insertSampleTemplates()
            guard !added.isEmpty else {
                return "The sample workouts are already here."
            }
            return "Added \(Self.names(of: added)). They sync to your Apple Watch like any workout."
        }
    }

    /// Replaces earlier sample sessions with `historyLength` of new ones, from the workouts on this
    /// device, or the sample workouts (added first) when there are none.
    func addSampleHistory() async {
        await perform {
            let source = try await sourceTemplates()
            let newSessions = SampleHistory.sessions(from: source.templates, weeks: historyLength.weeks)
            try await replaceSampleSessions(with: newSessions)

            return "Added \(newSessions.count) sessions over \(historyLength.title) from "
                + "\(Self.names(of: source.templates)).\(source.note)"
        }
    }

    /// Replaces earlier sample sessions with ones that make a streak of `streakLength` days whose
    /// latest workout was `streakLastWorkoutDaysAgo` days ago.
    func setUpStreak() async {
        await perform {
            let source = try await sourceTemplates()
            let newSessions = SampleHistory.streakSessions(
                from: source.templates,
                length: streakLength,
                lastWorkoutDaysAgo: streakLastWorkoutDaysAgo
            )
            try await replaceSampleSessions(with: newSessions)

            let sessions = "\(newSessions.count) \(newSessions.count == 1 ? "session" : "sessions")"
            let lastWorkout = Self.daysAgoText(streakLastWorkoutDaysAgo).lowercased()
            return "Added \(sessions): \(streakLength) \(streakLength == 1 ? "day" : "days") from first to last, "
                + "the last one \(lastWorkout).\(source.note)"
        }
    }

    /// Saves a session of the selected workout ending now, through the inbox a watch session
    /// takes: written to disk, then drained into the repository.
    func finishWorkoutNow() async {
        guard let template = selectedTemplate else { return }
        let withPR = finishesWithPR

        await perform {
            try await sessionRepository.loadData()
            let currentStats = WorkoutStats(sessions: await latest(sessionRepository.entitiesPublisher) ?? [])
            let finished = SampleHistory.finishedSession(of: template, stats: currentStats, withPR: withPR)

            record = try await sampleStore.insert(sessionIDs: [finished.session.id])
            try sessionInbox.store(finished.session)
            await sessionInbox.drain()

            let saved = (await latest(sessionRepository.entitiesPublisher) ?? []).contains { $0.id == finished.session.id }
            guard saved else {
                return "\(template.name) is in the inbox but didn't save yet; the next drain will retry it."
            }

            let time = Date.now.formatted(date: .omitted, time: .shortened)
            switch (withPR, finished.prExercise) {
            case (true, let exercise?):
                return "Finished \(template.name) at \(time), with a PR on \(exercise.name)."
            case (true, nil):
                return "Finished \(template.name) at \(time). No PR: none of its exercises has an earlier est. 1RM to beat."
            case (false, _):
                return "Finished \(template.name) at \(time), with no PR."
            }
        }
    }

    /// Deletes the sessions, workouts and library exercises these tools recorded, and nothing else.
    func removeSampleData() async {
        await perform {
            let record = await sampleStore.record()

            try await sessionRepository.loadData()
            let sessionCount = (await latest(sessionRepository.entitiesPublisher) ?? []).count { record.sessionIDs.contains($0.id) }
            try await sessionRepository.delete(ids: record.sessionIDs)

            try await templateRepository.loadData()
            let sampleTemplates = (await latest(templateRepository.entitiesPublisher) ?? []).filter { record.templateIDs.contains($0.id) }
            for template in sampleTemplates {
                try await templateRepository.delete(entity: template)
            }

            try await libraryRepository.loadData()
            let sampleDefinitions = (await latest(libraryRepository.entitiesPublisher) ?? []).filter { record.exerciseDefinitionIDs.contains($0.id) }
            for definition in sampleDefinitions {
                try await libraryRepository.delete(entity: definition)
            }

            self.record = try await sampleStore.remove(
                sessionIDs: record.sessionIDs,
                templateIDs: record.templateIDs,
                exerciseDefinitionIDs: record.exerciseDefinitionIDs
            )
            return "Removed \(sessionCount) sample sessions, \(sampleTemplates.count) workouts and \(sampleDefinitions.count) exercises."
        }
    }

    // MARK: - Replaying a Moment
    /// Shows the chosen moment. "See the full session" only closes it: there's no such session.
    func replaySelectedMoment() {
        guard let content = selectedMoment.content(in: momentHistory) else {
            statusMessage = "The made-up year has no \"\(selectedMoment.title)\"."
            return
        }
        let close: () -> Void = { [weak self] in self?.replay = nil }
        replay = WorkoutCompleteViewModel(content: content, onDone: close, onOpenSession: close)
    }

    // MARK: - Private Methods
    private func subscribe() {
        sessionRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] sessions in self?.sessions = sessions }
            .store(in: &cancellables)

        templateRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] templates in self?.templates = templates }
            .store(in: &cancellables)

        libraryRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] definitions in self?.libraryDefinitions = definitions }
            .store(in: &cancellables)

        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in self?.stats = stats }
            .store(in: &cancellables)
    }

    /// Runs one action at a time and shows its result, or its error, as the status.
    private func perform(_ work: () async throws -> String) async {
        guard !isWorking else { return }
        isWorking = true
        statusMessage = nil
        defer { isWorking = false }

        do {
            statusMessage = try await work()
        } catch {
            statusMessage = "Failed: \(error.localizedDescription)"
        }
    }

    /// The workouts on this device to make sessions from, or the sample ones, added first when there
    /// are none. `note` says so for the status line.
    private func sourceTemplates() async throws -> (templates: [Workout], note: String) {
        try await templateRepository.loadData()
        let templates = (await latest(templateRepository.entitiesPublisher) ?? []).filter { !$0.exercises.isEmpty }
        guard templates.isEmpty else { return (templates, "") }

        let added = try await insertSampleTemplates()
        return (
            added.isEmpty ? SampleHistory.templates() : added,
            " Added the sample workouts first, since there were none."
        )
    }

    /// Sample sessions don't stack: the earlier ones go first.
    private func replaceSampleSessions(with newSessions: [WorkoutSession]) async throws {
        let earlier = await sampleStore.record().sessionIDs
        if !earlier.isEmpty {
            try await sessionRepository.delete(ids: earlier)
            record = try await sampleStore.remove(sessionIDs: earlier)
        }

        // Record first, so anything saved can be removed even if the save fails part-way.
        record = try await sampleStore.insert(sessionIDs: newSessions.map(\.id))
        try await sessionRepository.save(entities: newSessions)
    }

    /// Saves the sample workouts and their exercises, skipping anything already there that these
    /// tools didn't create, so nothing of the user's is overwritten. Returns the workouts saved.
    private func insertSampleTemplates() async throws -> [Workout] {
        try await templateRepository.loadData()
        try await libraryRepository.loadData()
        let existingTemplateIDs = Set((await latest(templateRepository.entitiesPublisher) ?? []).map(\.id))
        let existingDefinitionIDs = Set((await latest(libraryRepository.entitiesPublisher) ?? []).map(\.id))
        let owned = await sampleStore.record()

        let templatesToSave = SampleHistory.templates().filter { template in
            !existingTemplateIDs.contains(template.id) || owned.templateIDs.contains(template.id)
        }
        let definitionsToAdd = SampleHistory.exerciseDefinitions.filter { !existingDefinitionIDs.contains($0.id) }

        // Record first, so anything saved can be removed even if a save fails part-way.
        record = try await sampleStore.insert(
            templateIDs: templatesToSave.map(\.id),
            exerciseDefinitionIDs: definitionsToAdd.map(\.id)
        )
        for definition in definitionsToAdd {
            try await libraryRepository.save(entity: definition)
        }
        for template in templatesToSave {
            try await templateRepository.save(entity: template)
        }
        return templatesToSave
    }

    /// The publisher's current value: the repositories' subjects replay it on subscription.
    private func latest<Value>(_ publisher: AnyPublisher<Value, Never>) async -> Value? {
        for await value in publisher.values {
            return value
        }
        return nil
    }

    // MARK: - Formatting
    /// "Today", "Yesterday", "3 days ago".
    static func daysAgoText(_ days: Int) -> String {
        switch days {
        case 0: "Today"
        case 1: "Yesterday"
        default: "\(days) days ago"
        }
    }

    /// "12 days, 11 Dec – 22 Dec"
    private static func streakText(for run: TrainingStreak.Run?) -> String {
        guard let run else { return "None" }
        let days = "\(run.length) \(run.length == 1 ? "day" : "days")"
        let format = Date.FormatStyle.dateTime.day().month(.abbreviated)
        guard run.length > 1 else { return "\(days), \(run.firstDay.formatted(format))" }
        return "\(days), \(run.firstDay.formatted(format)) – \(run.lastDay.formatted(format))"
    }

    /// "Thu 24 Dec, last trained 2 days ago"
    private static func lastDayText(for streak: TrainingStreak) -> String {
        guard let daysSinceTraining = streak.daysSinceTraining else { return "No workouts yet" }
        let lastTrained = "last trained \(daysAgoText(daysSinceTraining).lowercased())"
        guard let lastDay = streak.lastDayToTrain else { return "Ended, \(lastTrained)" }
        return "\(lastDay.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))), \(lastTrained)"
    }

    /// "Hatchling, 86 workouts"
    private static func stageText(for stats: WorkoutStats) -> String {
        let count = stats.loggedWorkoutCount
        return "\(stats.dragonStage.title), \(count) \(count == 1 ? "workout" : "workouts")"
    }

    /// "Regular: 22 Sep 2026, Push Day", the day and workout that unlocked it, or "Old Hand: 86 of 150".
    private static func text(for progress: AchievementProgress, in stats: WorkoutStats) -> String {
        guard let unlock = progress.unlock else {
            return "\(progress.achievement.title): \(progress.progressText)"
        }
        let date = unlock.date.formatted(.dateTime.day().month(.abbreviated).year())
        let session = stats.sessions.first { $0.id == unlock.sessionID }
        return "\(progress.achievement.title): \(date), \(session?.workoutTemplate.name ?? "unknown workout")"
    }

    /// "3 workouts · 2h 41m · 14,320 kg"
    private static func text(for totals: TrainingTotals) -> String {
        let workouts = "\(totals.sessionCount) \(totals.sessionCount == 1 ? "workout" : "workouts")"
        return "\(workouts) · \(totals.duration.durationCompactFormatted) · \(totals.volume.volumeFormatted)"
    }

    /// "+1 workouts · +19m · +6% volume"
    private static func changeText(for comparison: WeekComparison) -> String {
        let sessions = comparison.sessionCountChange.formatted(.number.sign(strategy: .always()))
        let durationSign = comparison.durationChange < 0 ? "−" : "+"
        let duration = "\(durationSign)\(abs(comparison.durationChange).durationCompactFormatted)"
        let volume = comparison.volumeChangeRatio.map {
            "\($0.formatted(.percent.precision(.fractionLength(0)).sign(strategy: .always()))) volume"
        } ?? "no volume last week"
        return "\(sessions) workouts · \(duration) · \(volume)"
    }

    /// "M 6.2 t · T – · W 4.8 t · …", today marked with an asterisk.
    private static func dailyVolumeText(for comparison: WeekComparison) -> String {
        let today = Calendar.current.startOfDay(for: .now)
        return comparison.days.map { day in
            let name = day.interval.start.formatted(.dateTime.weekday(.narrow))
            let marker = day.interval.start == today ? "*" : ""
            let volume = day.totals.volume > 0 ? day.totals.volume.volumeCompactFormatted : "–"
            return "\(name)\(marker) \(volume)"
        }
        .joined(separator: " · ")
    }

    /// "Barbell Squat: +8.8 kg est. 1RM (119 → 128 kg, 9 sessions)": best before the range → best in it.
    private static func liftText(for improvement: LiftImprovement?) -> String {
        guard let improvement else { return "None yet: no lift with 3+ sessions improved" }
        let gain = improvement.gain.formatted(.number.precision(.fractionLength(0...1)))
        return "\(improvement.definition.name): +\(gain) kg est. 1RM "
            + "(\(improvement.baselineEstimatedOneRepMax.oneRepMaxFormatted) → \(improvement.bestEstimatedOneRepMax.oneRepMaxFormatted), "
            + "\(improvement.sessionCount) sessions)"
    }

    /// "Push Day, today 18:40: 1 PR set (Barbell Bench Press 85 × 5)"
    private static func lastSessionText(in stats: WorkoutStats) -> String {
        guard let session = stats.latestSession else { return "No sessions yet" }
        let date = session.sortDate.formatted(.relative(presentation: .named))
        let prSetIDs = stats.prSetIDs(inSessionWithID: session.id)
        guard !prSetIDs.isEmpty else {
            return "\(session.workoutTemplate.name), \(date): no PRs"
        }

        let prSets = session.performedExercises.flatMap { performed in
            performed.sets
                .filter { prSetIDs.contains($0.id) }
                .map { "\(performed.exercise.name) \($0.weightAndRepsText)" }
        }
        let count = "\(prSets.count) PR \(prSets.count == 1 ? "set" : "sets")"
        return "\(session.workoutTemplate.name), \(date): \(count) (\(prSets.joined(separator: ", ")))"
    }

    /// "Barbell Squat: est. 1RM 128 kg, best set 110 × 5, 36 sessions, last 2 days ago"
    private static func recentLiftText(in stats: WorkoutStats) -> String {
        guard let history = stats.exerciseHistories.first(where: { $0.bestEstimatedOneRepMax != nil }),
              let best = history.bestEstimatedOneRepMax else {
            return "No weighted sets yet"
        }
        let bestSet = history.bestSet?.weightAndRepsText ?? "–"
        let lastDone = history.lastDone.formatted(.relative(presentation: .named))
        return "\(history.definition.name): est. 1RM \(best.oneRepMaxFormatted), best set \(bestSet), "
            + "\(history.sessionCount) sessions, last \(lastDone)"
    }

    /// "Legs 52 · Back 40 · Chest 36 · …"
    private static func muscleGroupText(for counts: [MuscleGroupSetCount]) -> String {
        counts.map { "\($0.category.title) \($0.setCount)" }.joined(separator: " · ")
    }

    /// "Push Day today · Pull Day 2 days ago · Leg Day never"
    private static func lastDoneText(for templates: [Workout], in stats: WorkoutStats) -> String {
        guard !templates.isEmpty else { return "No workouts yet" }
        return templates.map { template in
            let lastDone = stats.lastDone(templateID: template.id)?.formatted(.relative(presentation: .named)) ?? "never"
            return "\(template.name) \(lastDone)"
        }
        .joined(separator: " · ")
    }

    /// "Push Day, Pull Day and Leg Day"
    private static func names(of templates: [Workout]) -> String {
        templates.map(\.name).formatted(.list(type: .and))
    }
}
#endif

//
//  ExerciseDetailViewModel.swift
//  WorkoutApp
//
//  Created by Raul Pele on 09.12.2026.
//

import Combine
import Foundation
import Observation

// MARK: - ExerciseDetailViewModel
/// One exercise's progress, live from the stats engine: its best numbers, a point per session
/// over the last 12 weeks, and its latest sessions with their PRs. Bodyweight exercises (no set
/// ever had weight) get no est. 1RM, so they show reps instead.
@MainActor
@Observable
final class ExerciseDetailViewModel {

    // MARK: - Properties
    /// How far back the chart goes.
    static let chartWeeks = 12
    /// How many sessions "Recent sessions" lists.
    static let recentSessionLimit = 5

    var isEditorPresented = false
    var errorMessage: String?
    /// The exercise as the library has it now, so a rename shows straight away; until the
    /// library has it, as it was pushed.
    private(set) var definition: ExerciseDefinition
    /// `nil` when the exercise has never been done.
    private(set) var history: ExerciseHistory?
    /// `false` until the first stats arrive.
    private(set) var hasLoaded = false
    /// Whether the exercise is in the user's library, which is what Edit changes. Exercises that
    /// only live in old sessions (deleted or pre-catalog ones) can't be edited from here.
    private(set) var isInLibrary = false
    private(set) var now: Date = .now
    private(set) var calendar: Calendar = .current

    @ObservationIgnored private let statsService: any WorkoutStatsServiceProtocol
    @ObservationIgnored private let libraryRepository: any UserExerciseLibraryRepositoryProtocol
    @ObservationIgnored private var stats: WorkoutStats?
    @ObservationIgnored private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var title: String {
        definition.name
    }

    /// Its muscles, then its equipment, e.g. "Chest", "Barbell".
    var tags: [String] {
        definition.primaryMuscles.map(\.displayName) + [definition.equipment?.displayName].compactMap(\.self)
    }

    /// Reps instead of est. 1RMs. Before any session, bodyweight equipment decides.
    var isBodyweight: Bool {
        history?.isBodyweight ?? (definition.equipment == .bodyOnly)
    }

    /// Est. 1RM, Best set and Sessions; Best reps, Best session and Sessions for bodyweight.
    /// Dashes when it's never been done.
    ///
    /// Est. 1RM is the best of any session, not the latest, so it pairs with Best set (whose
    /// est. 1RM it is) and doesn't drop after a lighter week. The chart shows the latest.
    var tiles: [StatItem] {
        let sessions = StatItem(label: "Sessions", value: history.map { $0.sessionCount.formatted() })
        if isBodyweight {
            return [
                StatItem(label: "Best reps", value: history?.bestSet.map { $0.reps.formatted() }),
                StatItem(label: "Best session", value: bestSessionReps.map(Self.repsText)),
                sessions
            ]
        }
        return [
            StatItem(label: "Est. 1RM", value: history?.bestEstimatedOneRepMax?.oneRepMaxFormatted),
            StatItem(label: "Best set", value: history?.bestSet?.weightAndRepsText),
            sessions
        ]
    }

    var chartSubtitle: String {
        "Last \(Self.chartWeeks) weeks"
    }

    /// The start of the chart's window: 12 weeks before now.
    var chartStart: Date {
        calendar.date(byAdding: .weekOfYear, value: -Self.chartWeeks, to: now) ?? now
    }

    /// A point per session in the last 12 weeks that has a value: an est. 1RM (sessions of only
    /// 13+ rep sets have none), or best reps for bodyweight.
    var chart: ExerciseProgressChart {
        let records = history?.records(since: chartStart) ?? []
        let points: [ExerciseChartPoint] = records.compactMap { record in
            let value = isBodyweight ? record.bestSet.map { Double($0.reps) } : record.estimatedOneRepMax
            return value.map { ExerciseChartPoint(id: record.sessionID, date: record.date, value: $0) }
        }
        return ExerciseProgressChart(
            metric: isBodyweight ? .bestReps : .estimatedOneRepMax,
            points: points,
            window: chartStart...max(chartStart, now)
        )
    }

    /// Shown in the chart's place when it has no points but the exercise has been done.
    var chartMessage: String? {
        guard let history, chart.points.isEmpty else { return nil }
        guard !history.records(since: chartStart).isEmpty else {
            let lastDone = history.lastDone.formatted(.dateTime.day().month(.abbreviated).year())
            return "Not done in the last \(Self.chartWeeks) weeks. Last done \(lastDone)."
        }
        return "No sets of \(OneRepMax.repRange.upperBound) reps or fewer in the last \(Self.chartWeeks) weeks, so there's no estimate to chart."
    }

    /// The last column of "Recent sessions".
    var recentValueTitle: String {
        isBodyweight ? "Total reps" : "Est. 1RM"
    }

    /// The latest sessions, newest first.
    var recentSessions: [ExerciseRecentSessionRow] {
        guard let history else { return [] }
        return history.records.suffix(Self.recentSessionLimit).reversed().map { recentSessionRow(for: $0) }
    }

    // MARK: - Initializers
    init(
        definition: ExerciseDefinition,
        statsService: any WorkoutStatsServiceProtocol,
        libraryRepository: any UserExerciseLibraryRepositoryProtocol
    ) {
        self.definition = definition
        self.statsService = statsService
        self.libraryRepository = libraryRepository
        subscribeToStats()
        subscribeToLibrary()
    }

    // MARK: - Public Methods
    /// Loads what other tabs may not have loaded yet: the sessions (a local read, nothing is
    /// synced) and the library. Both publish to the subscriptions above.
    func load() async {
        if !isInLibrary {
            try? await libraryRepository.loadData()
        }
        guard !hasLoaded else { return }
        do {
            try await statsService.loadData()
        } catch {
            errorMessage = "Your sessions couldn't be loaded. Go back and try again."
            hasLoaded = true
        }
    }

    func handleEditTapped() {
        isEditorPresented = true
    }

    /// The editor saved: show the new name, muscles and equipment before the library republishes.
    func handleSaved(_ saved: ExerciseDefinition) {
        guard saved.id == definition.id else { return }
        definition = saved
        updateHistory()
    }

    // MARK: - Private Methods
    private func subscribeToStats() {
        statsService.statsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] stats in
                self?.apply(stats)
            }
            .store(in: &cancellables)
    }

    private func subscribeToLibrary() {
        libraryRepository.entitiesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] definitions in
                self?.apply(libraryDefinitions: definitions)
            }
            .store(in: &cancellables)
    }

    private func apply(_ stats: WorkoutStats) {
        self.stats = stats
        now = stats.now
        if calendar != stats.calendar {
            calendar = stats.calendar
        }
        updateHistory()
        hasLoaded = true
    }

    private func apply(libraryDefinitions: [ExerciseDefinition]) {
        let match = libraryDefinitions.first { $0.id == definition.id }
        if isInLibrary != (match != nil) {
            isInLibrary = match != nil
        }
        guard let match, match != definition else { return }
        definition = match
        updateHistory()
    }

    /// Exercises are matched the stats engine's way (`ExerciseKey`): by id, or by name for
    /// exercises with nothing but a name.
    private func updateHistory() {
        guard let stats else { return }
        let updated = stats.history(for: definition)
        if updated != history {
            history = updated
        }
    }

    /// The most reps done in one session, for a bodyweight exercise's "Best session" tile.
    private var bestSessionReps: Int? {
        history?.records.map { record in record.sets.reduce(0) { $0 + $1.reps } }.max()
    }

    private func recentSessionRow(for record: ExerciseSessionRecord) -> ExerciseRecentSessionRow {
        let dateText = calendar.isDate(record.date, equalTo: now, toGranularity: .year)
            ? record.date.formatted(.dateTime.day().month(.abbreviated))
            : record.date.formatted(.dateTime.day().month(.abbreviated).year())
        let topSetText = record.bestSet.map(Self.topSetText(for:)) ?? "–"
        let valueText: String
        let valueName: String
        if isBodyweight {
            valueText = record.sets.reduce(0) { $0 + $1.reps }.formatted()
            valueName = "total reps"
        } else {
            valueText = record.estimatedOneRepMax?.oneRepMaxFormatted ?? "–"
            valueName = "estimated one-rep max"
        }

        let prText = record.isPR ? ", personal record" : ""
        let spokenValue = valueText == "–" ? "none" : valueText
        return ExerciseRecentSessionRow(
            id: record.sessionID,
            dateText: dateText,
            topSetText: topSetText,
            isPR: record.isPR,
            valueText: valueText,
            accessibilityLabel: "\(dateText): top set \(topSetText)\(prText), \(valueName) \(spokenValue)"
        )
    }

    /// "82.5 kg × 5", or "12 reps" for a bodyweight set.
    private static func topSetText(for performedSet: PerformedSet) -> String {
        guard performedSet.weight > 0 else { return repsText(performedSet.reps) }
        return "\(performedSet.weight.kilogramsFormatted) × \(performedSet.reps)"
    }

    private static func repsText(_ reps: Int) -> String {
        "\(reps.formatted()) \(reps == 1 ? "rep" : "reps")"
    }
}

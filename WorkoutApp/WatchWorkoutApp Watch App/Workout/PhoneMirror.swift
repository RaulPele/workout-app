//
//  PhoneMirror.swift
//  WatchWorkoutApp Watch App
//
//  Created by Raul Pele on 01.01.2027.
//

import Foundation
import HealthKit

// MARK: - PhoneMirror
/// Shows the running workout on the iPhone: connects, sends the whole state after every change, and connects
/// again when the link was lost.
///
/// A locked iPhone suspends its app about 10 seconds after this wakes it, and gets everything once it runs
/// again. So no answer doesn't mean the link is gone; HealthKit says when it is.
@MainActor
final class PhoneMirror: WorkoutMirroring {

    // MARK: - Properties
    private var session: HKWorkoutSession?
    private var startDate: Date?
    private var makeUpdate: (() -> LiveWorkoutUpdate?)?
    private var isConnected = false
    private var failedSendCount = 0
    private var lastSentAt: ContinuousClock.Instant?
    private var connectTask: Task<Void, Never>?
    private var sendTask: Task<Void, Never>?
    private let onEnd: (_ startDate: Date) -> Void
    private let logger = CustomLogger(
        subsystem: Bundle.main.bundleIdentifier ?? Constants.appName,
        category: String(describing: PhoneMirror.self)
    )

    /// Changes closer together than this go out as one. Apple allows 100 KB in 10 seconds, and the largest
    /// workouts take about 6 KB each time.
    private static let sendInterval: Duration = .seconds(1)
    private static let sendRetryDelay: Duration = .seconds(2)
    /// This many in a row, and the link counts as lost even if HealthKit hasn't said so.
    private static let maxFailedSends = 3

    // MARK: - Initializers
    /// - Parameter onEnd: Tells the iPhone that the workout is over in a way that also gets there when the link
    ///   was lost by then.
    init(onEnd: @escaping (_ startDate: Date) -> Void) {
        self.onEnd = onEnd
    }

    // MARK: - WorkoutMirroring
    func start(_ session: HKWorkoutSession, startDate: Date, makeUpdate: @escaping () -> LiveWorkoutUpdate?) {
        guard self.session !== session else { return }
        reset()
        self.session = session
        self.startDate = startDate
        self.makeUpdate = makeUpdate
        connect()
    }

    func stateDidChange() {
        guard isConnected, sendTask == nil else { return } // one that's waiting sends the newest state
        let sinceLast = lastSentAt?.duration(to: .now) ?? Self.sendInterval
        scheduleSend(after: max(.zero, Self.sendInterval - sinceLast))
    }

    func updateWasRequested() {
        guard session != nil else { return }
        isConnected = true // it just got through to us
        sendTask?.cancel()
        scheduleSend(after: .zero)
    }

    func showNow() {
        guard session != nil else { return }
        if isConnected {
            updateWasRequested()
        } else {
            connect()
        }
    }

    func sessionDidDisconnect(_ session: HKWorkoutSession) {
        guard session === self.session else { return }
        connectAgain()
    }

    func stop() {
        guard let startDate else { return }
        reset()
        onEnd(startDate)
    }

    // MARK: - Connecting
    private func connectAgain() {
        logger.info("Lost the iPhone, will connect again")
        isConnected = false
        sendTask?.cancel()
        sendTask = nil
        connect(after: .seconds(5))
    }

    /// Keeps trying for as long as the workout runs: the iPhone may be in a locker until the end.
    private func connect(after delay: Duration = .zero) {
        connectTask?.cancel()
        connectTask = Task { [weak self] in
            var attempt = 0
            var wait = delay
            while let self {
                do {
                    try await Task.sleep(for: wait)
                } catch {
                    return // the workout is over, or another attempt took this one's place
                }
                guard let session, !isConnected else { return }
                attempt += 1
                if await startMirroring(session) {
                    guard !Task.isCancelled, session === self.session else { return }
                    isConnected = true
                    failedSendCount = 0
                    stateDidChange()
                    return
                }
                // Often at first, then less, to spare the battery.
                wait = attempt < 12 ? .seconds(10) : .seconds(30)
            }
        }
    }

    private func startMirroring(_ session: HKWorkoutSession) async -> Bool {
        do {
            try await session.startMirroringToCompanionDevice()
            logger.info("Mirroring to the iPhone")
            return true
        } catch {
            logger.error("Couldn't mirror to the iPhone: \(error.localizedDescription)")
        }
        // A recovered session may be mirrored already, and then it can't be started again.
        guard session === self.session, let data = makeData() else { return false }
        return await send(data, over: session)
    }

    // MARK: - Sending
    private func scheduleSend(after delay: Duration) {
        sendTask = Task { [weak self] in
            do {
                try await Task.sleep(for: delay)
            } catch {
                return
            }
            await self?.sendState()
        }
    }

    private func sendState() async {
        sendTask = nil // from here on, changes need another send
        guard isConnected, let session, let data = makeData() else { return }
        lastSentAt = .now
        let isSent = await send(data, over: session)
        guard isConnected, session === self.session else { return }

        if isSent {
            failedSendCount = 0
            return
        }
        failedSendCount += 1
        if failedSendCount >= Self.maxFailedSends {
            connectAgain()
        } else if sendTask == nil {
            scheduleSend(after: Self.sendRetryDelay)
        }
    }

    private func send(_ data: Data, over session: HKWorkoutSession) async -> Bool {
        do {
            try await session.sendToRemoteWorkoutSession(data: data)
            return true
        } catch {
            logger.error("Couldn't send the workout to the iPhone: \(error.localizedDescription)")
            return false
        }
    }

    private func makeData() -> Data? {
        guard let update = makeUpdate?() else { return nil }
        do {
            return try WatchPayload.encode(update)
        } catch {
            logger.error("Couldn't encode the workout for the iPhone: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Private Methods
    private func reset() {
        connectTask?.cancel()
        sendTask?.cancel()
        connectTask = nil
        sendTask = nil
        session = nil
        startDate = nil
        makeUpdate = nil
        isConnected = false
        failedSendCount = 0
        lastSentAt = nil
    }
}

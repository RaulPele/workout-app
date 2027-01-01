//
//  WatchMessage.swift
//  WorkoutApp
//
//  Created by Raul Pele on 24.05.2023.
//

import Foundation

enum WatchMessageError: Error {
    case invalidMessageType
    case decodingFailed(Error)
    case encodingFailed(Error)
}

enum WatchMessage {

    case requestTemplates
    case workoutTemplates([Workout])
    case workoutSession(WorkoutSession)
    /// The workout on the Watch that started then is over, saved or discarded.
    case workoutEnded(startDate: Date)
    /// The Watch can't start the workout that the iPhone asked for.
    case startRefused(WorkoutStartRefusal)

    // MARK: - Keys

    private enum Keys {
        static let messageType = "messageType"
        static let payload = "payload"
    }

    private enum MessageType: String {
        case requestTemplates
        case workoutTemplates
        case workoutSession
        case workoutEnded
        case startRefused
    }

    // MARK: - Data Conversion (for sendMessageData)

    func toData() throws -> Data {
        let envelope = Envelope(messageType: messageType, payload: payloadData())
        return try JSONEncoder().encode(envelope)
    }

    static func fromData(_ data: Data) throws -> WatchMessage {
        let envelope: Envelope
        do {
            envelope = try JSONDecoder().decode(Envelope.self, from: data)
        } catch {
            throw WatchMessageError.decodingFailed(error)
        }

        guard let type = MessageType(rawValue: envelope.messageType) else {
            throw WatchMessageError.invalidMessageType
        }

        switch type {
        case .requestTemplates:
            return .requestTemplates
        case .workoutTemplates:
            guard let payload = envelope.payload else { throw WatchMessageError.invalidMessageType }
            let workouts = try WatchPayload.decode([Workout].self, from: payload)
            return .workoutTemplates(workouts)
        case .workoutSession:
            guard let payload = envelope.payload else { throw WatchMessageError.invalidMessageType }
            let session = try WatchPayload.decode(WorkoutSession.self, from: payload)
            return .workoutSession(session)
        case .workoutEnded:
            guard let payload = envelope.payload else { throw WatchMessageError.invalidMessageType }
            return .workoutEnded(startDate: try WatchPayload.decode(Date.self, from: payload))
        case .startRefused:
            guard let payload = envelope.payload else { throw WatchMessageError.invalidMessageType }
            return .startRefused(try WatchPayload.decode(WorkoutStartRefusal.self, from: payload))
        }
    }

    // MARK: - Dictionary Conversion (for transferUserInfo / updateApplicationContext)

    func toDictionary() throws -> [String: Any] {
        switch self {
        case .requestTemplates:
            return [Keys.messageType: MessageType.requestTemplates.rawValue]

        case .workoutTemplates(let workouts):
            let data = try WatchPayload.encode(workouts)
            return [
                Keys.messageType: MessageType.workoutTemplates.rawValue,
                Keys.payload: data
            ]

        case .workoutSession(let session):
            let data = try WatchPayload.encode(session)
            return [
                Keys.messageType: MessageType.workoutSession.rawValue,
                Keys.payload: data
            ]

        case .workoutEnded(let startDate):
            return [
                Keys.messageType: MessageType.workoutEnded.rawValue,
                Keys.payload: try WatchPayload.encode(startDate)
            ]

        case .startRefused(let refusal):
            return [
                Keys.messageType: MessageType.startRefused.rawValue,
                Keys.payload: try WatchPayload.encode(refusal)
            ]
        }
    }

    static func fromDictionary(_ dictionary: [String: Any]) throws -> WatchMessage {
        guard let typeString = dictionary[Keys.messageType] as? String,
              let type = MessageType(rawValue: typeString)
        else {
            throw WatchMessageError.invalidMessageType
        }

        switch type {
        case .requestTemplates:
            return .requestTemplates

        case .workoutTemplates:
            guard let data = dictionary[Keys.payload] as? Data else {
                throw WatchMessageError.invalidMessageType
            }
            do {
                let workouts = try WatchPayload.decode([Workout].self, from: data)
                return .workoutTemplates(workouts)
            } catch {
                throw WatchMessageError.decodingFailed(error)
            }

        case .workoutSession:
            guard let data = dictionary[Keys.payload] as? Data else {
                throw WatchMessageError.invalidMessageType
            }
            do {
                let session = try WatchPayload.decode(WorkoutSession.self, from: data)
                return .workoutSession(session)
            } catch {
                throw WatchMessageError.decodingFailed(error)
            }

        case .workoutEnded:
            guard let data = dictionary[Keys.payload] as? Data else {
                throw WatchMessageError.invalidMessageType
            }
            do {
                return .workoutEnded(startDate: try WatchPayload.decode(Date.self, from: data))
            } catch {
                throw WatchMessageError.decodingFailed(error)
            }

        case .startRefused:
            guard let data = dictionary[Keys.payload] as? Data else {
                throw WatchMessageError.invalidMessageType
            }
            do {
                return .startRefused(try WatchPayload.decode(WorkoutStartRefusal.self, from: data))
            } catch {
                throw WatchMessageError.decodingFailed(error)
            }
        }
    }

    // MARK: - Private Helpers

    private var messageType: String {
        switch self {
        case .requestTemplates: MessageType.requestTemplates.rawValue
        case .workoutTemplates: MessageType.workoutTemplates.rawValue
        case .workoutSession: MessageType.workoutSession.rawValue
        case .workoutEnded: MessageType.workoutEnded.rawValue
        case .startRefused: MessageType.startRefused.rawValue
        }
    }

    private func payloadData() -> Data? {
        switch self {
        case .requestTemplates:
            return nil
        case .workoutTemplates(let workouts):
            return try? WatchPayload.encode(workouts)
        case .workoutSession(let session):
            return try? WatchPayload.encode(session)
        case .workoutEnded(let startDate):
            return try? WatchPayload.encode(startDate)
        case .startRefused(let refusal):
            return try? WatchPayload.encode(refusal)
        }
    }

    private struct Envelope: Codable {
        let messageType: String
        let payload: Data?
    }
}

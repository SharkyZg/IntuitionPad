import Foundation

struct TutorSessionStateMachine {
    private(set) var state: TutorState = .idle

    mutating func startListening() {
        state = .listening
    }

    mutating func beginAnalysis() {
        state = .analyzing
    }

    mutating func beginSpeaking() {
        state = .speaking
    }

    mutating func beginWriting() {
        state = .writing
    }

    mutating func finishTurn() {
        state = .listening
    }

    mutating func stop() {
        state = .idle
    }

    mutating func failUnavailable() {
        state = .unavailable
    }
}

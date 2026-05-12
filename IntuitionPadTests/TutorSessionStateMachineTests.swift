import XCTest
@testable import IntuitionPad

final class TutorSessionStateMachineTests: XCTestCase {
    func testTutorTurnStateTransitions() {
        var machine = TutorSessionStateMachine()

        XCTAssertEqual(machine.state, .idle)
        machine.startListening()
        XCTAssertEqual(machine.state, .listening)
        machine.beginAnalysis()
        XCTAssertEqual(machine.state, .analyzing)
        machine.beginSpeaking()
        XCTAssertEqual(machine.state, .speaking)
        machine.beginWriting()
        XCTAssertEqual(machine.state, .writing)
        machine.finishTurn()
        XCTAssertEqual(machine.state, .listening)
        machine.stop()
        XCTAssertEqual(machine.state, .idle)
    }
}

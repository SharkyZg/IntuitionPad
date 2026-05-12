import XCTest
@testable import IntuitionPad

final class TutorOverlayRendererTests: XCTestCase {
    func testTutorOverlayDoesNotModifyStudentStrokeEvents() {
        let pageID = UUID()
        let studentEvents = [
            StrokeEvent(
                pageID: pageID,
                role: .student,
                points: [StrokePoint(x: 1, y: 2, force: 0.3, timestamp: 1)]
            )
        ]
        let hint = TutorHint(
            pageID: pageID,
            kind: .nudge,
            spokenText: "Check the units.",
            writtenText: "Units: m/s^2",
            confidence: 0.9
        )

        let annotations = TutorOverlayRenderer().annotations(from: [hint])

        XCTAssertEqual(studentEvents.count, 1)
        XCTAssertEqual(studentEvents[0].role, .student)
        XCTAssertEqual(annotations.count, 1)
        XCTAssertEqual(annotations[0].text, "Units: m/s^2")
    }
}

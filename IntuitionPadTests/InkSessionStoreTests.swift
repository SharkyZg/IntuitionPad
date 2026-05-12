import XCTest
@testable import IntuitionPad

final class InkSessionStoreTests: XCTestCase {
    func testStrokeEventsRoundTripThroughJSON() throws {
        let pageID = UUID()
        let createdAt = Date(timeIntervalSince1970: 1_775_000_000)
        let events = [
            StrokeEvent(
                pageID: pageID,
                role: .student,
                points: [
                    StrokePoint(x: 12, y: 18, force: 0.4, timestamp: 1),
                    StrokePoint(x: 14, y: 20, force: 0.5, timestamp: 2)
                ],
                createdAt: createdAt
            ),
            StrokeEvent(
                pageID: pageID,
                role: .tutor,
                points: [
                    StrokePoint(x: 100, y: 120, force: 0.2, timestamp: 3)
                ],
                createdAt: createdAt
            )
        ]

        let store = InkSessionStore()
        let data = try store.encode(events)
        let decoded = try store.decode(data)

        XCTAssertEqual(decoded, events)
        XCTAssertEqual(store.events(for: pageID, role: .student, in: decoded).count, 1)
    }
}

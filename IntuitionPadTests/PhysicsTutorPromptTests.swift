import XCTest
@testable import IntuitionPad

final class PhysicsTutorPromptTests: XCTestCase {
    func testPromptPreservesHintsFirstPolicy() {
        let prompt = PhysicsTutorPrompt.systemPrompt.lowercased()

        XCTAssertTrue(prompt.contains("short hint first"))
        XCTAssertTrue(prompt.contains("avoid revealing the full solution"))
        XCTAssertTrue(prompt.contains("physics"))
        XCTAssertTrue(prompt.contains("units"))
        XCTAssertTrue(prompt.contains("never alter or overwrite"))
    }
}

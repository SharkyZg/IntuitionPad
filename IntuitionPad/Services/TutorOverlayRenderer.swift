import Foundation
import CoreGraphics

struct TutorAnnotation: Identifiable, Equatable {
    var id: UUID
    var text: String
    var origin: CGPoint
    var kind: TutorHint.Kind
}

struct TutorOverlayRenderer {
    func annotations(from hints: [TutorHint]) -> [TutorAnnotation] {
        hints.map { hint in
            TutorAnnotation(
                id: hint.id,
                text: hint.writtenText,
                origin: CGPoint(x: hint.anchorX, y: hint.anchorY),
                kind: hint.kind
            )
        }
    }
}

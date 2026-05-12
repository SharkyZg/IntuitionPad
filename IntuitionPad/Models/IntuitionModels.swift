import Foundation

enum InkRole: String, Codable, Equatable {
    case student
    case tutor
}

struct StrokePoint: Codable, Equatable {
    var x: Double
    var y: Double
    var force: Double
    var timestamp: TimeInterval
}

struct StrokeEvent: Codable, Identifiable, Equatable {
    var id: UUID
    var pageID: UUID
    var role: InkRole
    var points: [StrokePoint]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        pageID: UUID,
        role: InkRole,
        points: [StrokePoint],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.pageID = pageID
        self.role = role
        self.points = points
        self.createdAt = createdAt
    }
}

struct Notebook: Codable, Identifiable, Equatable {
    var id: UUID
    var title: String
    var createdAt: Date
    var updatedAt: Date
    var pages: [NotebookPage]

    init(
        id: UUID = UUID(),
        title: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        pages: [NotebookPage] = []
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.pages = pages
    }
}

struct NotebookPage: Codable, Identifiable, Equatable {
    var id: UUID
    var notebookID: UUID
    var title: String
    var problemStatement: String
    var studentDrawingData: Data?
    var updatedAt: Date
    var strokes: [StrokeEvent]
    var tutorHints: [TutorHint]

    init(
        id: UUID = UUID(),
        notebookID: UUID,
        title: String,
        problemStatement: String = "",
        studentDrawingData: Data? = nil,
        updatedAt: Date = Date(),
        strokes: [StrokeEvent] = [],
        tutorHints: [TutorHint] = []
    ) {
        self.id = id
        self.notebookID = notebookID
        self.title = title
        self.problemStatement = problemStatement
        self.studentDrawingData = studentDrawingData
        self.updatedAt = updatedAt
        self.strokes = strokes
        self.tutorHints = tutorHints
    }
}

struct TutorHint: Codable, Identifiable, Equatable {
    enum Kind: String, Codable {
        case nudge
        case correction
        case example
        case confirmation
    }

    var id: UUID
    var pageID: UUID
    var kind: Kind
    var spokenText: String
    var writtenText: String
    var confidence: Double
    var anchorX: Double
    var anchorY: Double
    var createdAt: Date

    init(
        id: UUID = UUID(),
        pageID: UUID,
        kind: Kind,
        spokenText: String,
        writtenText: String,
        confidence: Double,
        anchorX: Double = 560,
        anchorY: Double = 180,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.pageID = pageID
        self.kind = kind
        self.spokenText = spokenText
        self.writtenText = writtenText
        self.confidence = confidence
        self.anchorX = anchorX
        self.anchorY = anchorY
        self.createdAt = createdAt
    }
}

enum TutorState: String, Codable, Equatable {
    case idle
    case listening
    case analyzing
    case speaking
    case writing
    case unavailable
}

struct WorkAnalysisRequest: Codable, Equatable {
    var pageID: UUID
    var problemStatement: String
    var recentStrokes: [StrokeEvent]
    var learnerUtterance: String?
}

struct WorkAnalysisResponse: Codable, Equatable {
    var interpretation: String
    var confidence: Double
    var detectedMistake: String?
    var nextHint: TutorHintPayload
}

struct TutorHintPayload: Codable, Equatable {
    var kind: TutorHint.Kind
    var spokenText: String
    var writtenText: String
}

struct RealtimeSessionResponse: Codable, Equatable {
    struct ClientSecret: Codable, Equatable {
        var value: String
        var expiresAt: Int?

        enum CodingKeys: String, CodingKey {
            case value
            case expiresAt = "expires_at"
        }
    }

    var model: String
    var clientSecret: ClientSecret?

    enum CodingKeys: String, CodingKey {
        case model
        case clientSecret = "client_secret"
    }
}

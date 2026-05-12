import Foundation

struct InkSessionStore {
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init() {
        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    func encode(_ events: [StrokeEvent]) throws -> Data {
        try encoder.encode(events)
    }

    func decode(_ data: Data) throws -> [StrokeEvent] {
        try decoder.decode([StrokeEvent].self, from: data)
    }

    func append(_ event: StrokeEvent, to events: [StrokeEvent]) -> [StrokeEvent] {
        events + [event]
    }

    func events(for pageID: UUID, role: InkRole, in events: [StrokeEvent]) -> [StrokeEvent] {
        events.filter { $0.pageID == pageID && $0.role == role }
    }
}

import Foundation

@MainActor
final class NotebookStore: ObservableObject {
    @Published private(set) var notebooks: [Notebook] = []
    @Published private(set) var syncQueue: [StrokeEvent] = []

    private let fileURL: URL
    private let syncQueueURL: URL
    private let inkStore = InkSessionStore()

    init(directory: URL? = nil) {
        let baseDirectory = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: baseDirectory, withIntermediateDirectories: true)
        fileURL = baseDirectory.appendingPathComponent("notebooks.json")
        syncQueueURL = baseDirectory.appendingPathComponent("sync-queue.json")
    }

    func load() async {
        do {
            notebooks = try decode([Notebook].self, from: fileURL)
            syncQueue = try decode([StrokeEvent].self, from: syncQueueURL)
        } catch {
            let notebook = Notebook(title: "Physics Equations")
            let page = NotebookPage(
                notebookID: notebook.id,
                title: "Forces and energy",
                problemStatement: "A block slides down an incline. Find acceleration using forces and units."
            )
            notebooks = [Notebook(id: notebook.id, title: notebook.title, createdAt: notebook.createdAt, updatedAt: notebook.updatedAt, pages: [page])]
            syncQueue = []
            save()
        }
    }

    func createNotebook(title: String) {
        var notebook = Notebook(title: title)
        notebook.pages = [NotebookPage(notebookID: notebook.id, title: "New physics page")]
        notebooks.insert(notebook, at: 0)
        save()
    }

    func updateProblem(pageID: UUID, problemStatement: String) {
        mutatePage(pageID: pageID) { page in
            page.problemStatement = problemStatement
            page.updatedAt = Date()
        }
    }

    func updateStudentDrawing(pageID: UUID, data: Data) {
        mutatePage(pageID: pageID) { page in
            page.studentDrawingData = data
            page.updatedAt = Date()
        }
    }

    func appendStudentStroke(pageID: UUID, points: [StrokePoint]) {
        appendStroke(StrokeEvent(pageID: pageID, role: .student, points: points))
    }

    func appendTutorHint(_ hint: TutorHint) {
        mutatePage(pageID: hint.pageID) { page in
            page.tutorHints.append(hint)
            page.updatedAt = Date()
        }
    }

    func appendStroke(_ event: StrokeEvent) {
        mutatePage(pageID: event.pageID) { page in
            page.strokes = inkStore.append(event, to: page.strokes)
            page.updatedAt = Date()
        }
        syncQueue.append(event)
        save()
    }

    func page(for pageID: UUID) -> NotebookPage? {
        notebooks.lazy.flatMap(\.pages).first { $0.id == pageID }
    }

    func markSynced(eventIDs: Set<UUID>) {
        syncQueue.removeAll { eventIDs.contains($0.id) }
        save()
    }

    private func mutatePage(pageID: UUID, _ mutation: (inout NotebookPage) -> Void) {
        guard let notebookIndex = notebooks.firstIndex(where: { notebook in
            notebook.pages.contains { $0.id == pageID }
        }), let pageIndex = notebooks[notebookIndex].pages.firstIndex(where: { $0.id == pageID }) else {
            return
        }

        mutation(&notebooks[notebookIndex].pages[pageIndex])
        notebooks[notebookIndex].updatedAt = Date()
        save()
    }

    private func save() {
        do {
            try encode(notebooks, to: fileURL)
            try encode(syncQueue, to: syncQueueURL)
        } catch {
            assertionFailure("Failed to save notebooks: \(error)")
        }
    }

    private func encode<T: Encodable>(_ value: T, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(value)
        try data.write(to: url, options: .atomic)
    }

    private func decode<T: Decodable>(_ type: T.Type, from url: URL) throws -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let data = try Data(contentsOf: url)
        return try decoder.decode(type, from: data)
    }
}

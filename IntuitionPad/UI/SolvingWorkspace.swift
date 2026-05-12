import SwiftUI

struct SolvingWorkspace: View {
    @EnvironmentObject private var notebookStore: NotebookStore
    @EnvironmentObject private var tutorClient: OpenAIRealtimeTutorClient
    @State private var problemText: String

    private let overlayRenderer = TutorOverlayRenderer()
    private var page: NotebookPage

    init(page: NotebookPage) {
        self.page = page
        _problemText = State(initialValue: page.problemStatement)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack(alignment: .topLeading) {
                RuledPaperBackground()
                PencilSolvingCanvas(pageID: page.id, drawingData: page.studentDrawingData) { data in
                    notebookStore.updateStudentDrawing(pageID: page.id, data: data)
                }
                TutorOverlayView(annotations: overlayRenderer.annotations(from: page.tutorHints))
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .padding(12)
        }
        .background(Color(.systemGroupedBackground))
    }

    private var header: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                TextField("Physics problem", text: $problemText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...3)
                    .onSubmit {
                        notebookStore.updateProblem(pageID: page.id, problemStatement: problemText)
                    }

                Button {
                    notebookStore.updateProblem(pageID: page.id, problemStatement: problemText)
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(.bordered)
            }

            HStack(spacing: 12) {
                TutorStatusPill(state: tutorClient.state, isDemoMode: tutorClient.isDemoMode)

                Text(tutorClient.latestSpokenText)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    Task {
                        if tutorClient.state == .idle || tutorClient.state == .unavailable {
                            await tutorClient.startSession()
                        } else {
                            tutorClient.stopSession()
                        }
                    }
                } label: {
                    Label(tutorClient.state == .idle ? "Talk" : "Pause", systemImage: tutorClient.state == .idle ? "mic" : "pause.fill")
                }
                .buttonStyle(.borderedProminent)

                Button {
                    Task {
                        notebookStore.updateProblem(pageID: page.id, problemStatement: problemText)
                        guard let currentPage = notebookStore.page(for: page.id) else { return }
                        let hint = await tutorClient.analyze(page: currentPage, learnerUtterance: nil)
                        notebookStore.appendTutorHint(hint)
                    }
                } label: {
                    Label("Hint", systemImage: "lightbulb")
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
    }
}

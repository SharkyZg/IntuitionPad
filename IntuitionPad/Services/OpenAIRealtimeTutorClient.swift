import Foundation

@MainActor
final class OpenAIRealtimeTutorClient: ObservableObject {
    @Published private(set) var state: TutorState = .idle
    @Published private(set) var latestSpokenText = "Tutor ready"
    @Published private(set) var isDemoMode = false

    private let configuration: AppConfiguration
    private let session: URLSession
    private var stateMachine = TutorSessionStateMachine()

    init(configuration: AppConfiguration = .current, session: URLSession = .shared) {
        self.configuration = configuration
        self.session = session
        isDemoMode = !configuration.isBackendConfigured
    }

    func startSession() async {
        stateMachine.startListening()
        state = stateMachine.state

        guard configuration.isBackendConfigured else {
            isDemoMode = true
            latestSpokenText = "Demo tutor is listening. Configure Supabase to connect live realtime voice."
            return
        }

        do {
            _ = try await createRealtimeSession()
            latestSpokenText = "Realtime tutor connected."
        } catch {
            stateMachine.failUnavailable()
            state = stateMachine.state
            latestSpokenText = "Realtime tutor unavailable: \(error.localizedDescription)"
        }
    }

    func stopSession() {
        stateMachine.stop()
        state = stateMachine.state
        latestSpokenText = "Tutor paused"
    }

    func analyze(page: NotebookPage, learnerUtterance: String?) async -> TutorHint {
        stateMachine.beginAnalysis()
        state = stateMachine.state

        let response: WorkAnalysisResponse
        if configuration.isBackendConfigured {
            response = (try? await requestWorkAnalysis(page: page, learnerUtterance: learnerUtterance)) ?? Self.demoAnalysis(pageID: page.id)
        } else {
            response = Self.demoAnalysis(pageID: page.id)
        }

        stateMachine.beginSpeaking()
        state = stateMachine.state
        latestSpokenText = response.nextHint.spokenText

        stateMachine.beginWriting()
        state = stateMachine.state

        let hint = TutorHint(
            pageID: page.id,
            kind: response.nextHint.kind,
            spokenText: response.nextHint.spokenText,
            writtenText: response.nextHint.writtenText,
            confidence: response.confidence
        )

        stateMachine.finishTurn()
        state = stateMachine.state
        return hint
    }

    private func createRealtimeSession() async throws -> RealtimeSessionResponse {
        guard let url = configuration.supabaseURL?.appendingPathComponent("functions/v1/realtime-session") else {
            throw TutorClientError.missingBackendConfiguration
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(configuration.supabaseAnonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(configuration.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(["prompt": PhysicsTutorPrompt.systemPrompt])

        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)
        return try JSONDecoder().decode(RealtimeSessionResponse.self, from: data)
    }

    private func requestWorkAnalysis(page: NotebookPage, learnerUtterance: String?) async throws -> WorkAnalysisResponse {
        guard let url = configuration.supabaseURL?.appendingPathComponent("functions/v1/analyze-work") else {
            throw TutorClientError.missingBackendConfiguration
        }

        let payload = WorkAnalysisRequest(
            pageID: page.id,
            problemStatement: page.problemStatement,
            recentStrokes: Array(page.strokes.suffix(20)),
            learnerUtterance: learnerUtterance
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(configuration.supabaseAnonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(configuration.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)
        return try JSONDecoder().decode(WorkAnalysisResponse.self, from: data)
    }

    private func validate(response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            let message = String(data: data, encoding: .utf8) ?? "Unexpected backend response"
            throw TutorClientError.backend(message)
        }
    }

    private static func demoAnalysis(pageID: UUID) -> WorkAnalysisResponse {
        WorkAnalysisResponse(
            interpretation: "The learner is setting up an equation-based physics solution.",
            confidence: 0.82,
            detectedMistake: nil,
            nextHint: TutorHintPayload(
                kind: .nudge,
                spokenText: "Start by naming the forces and checking the direction of acceleration before substituting numbers.",
                writtenText: "1) Draw axes\n2) Sum forces along motion\n3) Check units"
            )
        )
    }
}

enum TutorClientError: LocalizedError {
    case missingBackendConfiguration
    case backend(String)

    var errorDescription: String? {
        switch self {
        case .missingBackendConfiguration:
            return "Missing Supabase URL or anon key."
        case .backend(let message):
            return message
        }
    }
}

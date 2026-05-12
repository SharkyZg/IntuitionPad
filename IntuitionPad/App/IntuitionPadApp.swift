import SwiftUI

@main
struct IntuitionPadApp: App {
    @StateObject private var notebookStore = NotebookStore()
    @StateObject private var tutorClient = OpenAIRealtimeTutorClient()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notebookStore)
                .environmentObject(tutorClient)
                .task {
                    await notebookStore.load()
                }
        }
    }
}

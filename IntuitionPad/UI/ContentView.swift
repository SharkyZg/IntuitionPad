import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var notebookStore: NotebookStore
    @EnvironmentObject private var tutorClient: OpenAIRealtimeTutorClient
    @State private var selectedPageID: UUID?

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedPageID) {
                ForEach(notebookStore.notebooks) { notebook in
                    Section(notebook.title) {
                        ForEach(notebook.pages) { page in
                            Text(page.title)
                                .tag(page.id)
                        }
                    }
                }
            }
            .navigationTitle("IntuitionPad")
            .toolbar {
                Button {
                    notebookStore.createNotebook(title: "Physics Equations")
                    selectedPageID = notebookStore.notebooks.first?.pages.first?.id
                } label: {
                    Label("New", systemImage: "plus")
                }
            }
        } detail: {
            if let page = selectedPage {
                SolvingWorkspace(page: page)
                    .id(page.id)
            } else {
                ContentUnavailableView("Choose a page", systemImage: "pencil.and.scribble")
            }
        }
        .onChange(of: notebookStore.notebooks) { _, notebooks in
            if selectedPageID == nil {
                selectedPageID = notebooks.first?.pages.first?.id
            }
        }
    }

    private var selectedPage: NotebookPage? {
        if let selectedPageID, let page = notebookStore.page(for: selectedPageID) {
            return page
        }
        return notebookStore.notebooks.first?.pages.first
    }
}

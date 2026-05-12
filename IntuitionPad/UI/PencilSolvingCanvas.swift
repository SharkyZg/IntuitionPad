import PencilKit
import SwiftUI

struct PencilSolvingCanvas: UIViewRepresentable {
    var pageID: UUID
    var drawingData: Data?
    var onDrawingChanged: (Data) -> Void

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.drawingPolicy = .anyInput
        canvas.tool = PKInkingTool(.pen, color: .label, width: 2.5)
        canvas.delegate = context.coordinator
        context.coordinator.applyDrawingData(drawingData, to: canvas)
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        context.coordinator.pageID = pageID
        context.coordinator.onDrawingChanged = onDrawingChanged
        context.coordinator.applyDrawingData(drawingData, to: uiView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(pageID: pageID, onDrawingChanged: onDrawingChanged)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var pageID: UUID
        var onDrawingChanged: (Data) -> Void
        private var lastAppliedData: Data?

        init(pageID: UUID, onDrawingChanged: @escaping (Data) -> Void) {
            self.pageID = pageID
            self.onDrawingChanged = onDrawingChanged
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            let data = canvasView.drawing.dataRepresentation()
            lastAppliedData = data
            onDrawingChanged(data)
        }

        func applyDrawingData(_ data: Data?, to canvas: PKCanvasView) {
            guard data != lastAppliedData else { return }

            if let data, let drawing = try? PKDrawing(data: data) {
                canvas.drawing = drawing
                lastAppliedData = data
            } else if data == nil && !canvas.drawing.strokes.isEmpty {
                canvas.drawing = PKDrawing()
                lastAppliedData = nil
            }
        }
    }
}

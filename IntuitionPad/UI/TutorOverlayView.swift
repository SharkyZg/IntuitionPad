import SwiftUI

struct TutorOverlayView: View {
    var annotations: [TutorAnnotation]

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                ForEach(annotations) { annotation in
                    annotationView(annotation)
                        .position(clamped(annotation.origin, in: proxy.size))
                        .allowsHitTesting(false)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func annotationView(_ annotation: TutorAnnotation) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(annotation.text)
                .font(.system(.title3, design: .rounded))
                .italic()
                .foregroundStyle(color(for: annotation.kind).opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 260, alignment: .leading)

            Canvas { context, size in
                var path = Path()
                path.move(to: CGPoint(x: 0, y: size.height * 0.6))
                path.addQuadCurve(
                    to: CGPoint(x: size.width, y: size.height * 0.45),
                    control: CGPoint(x: size.width * 0.45, y: size.height)
                )
                context.stroke(path, with: .color(color(for: annotation.kind).opacity(0.45)), lineWidth: 2)
            }
            .frame(width: 180, height: 22)
        }
        .padding(10)
        .background(.clear)
    }

    private func color(for kind: TutorHint.Kind) -> Color {
        switch kind {
        case .nudge:
            return .blue
        case .correction:
            return .red
        case .example:
            return .green
        case .confirmation:
            return .orange
        }
    }

    private func clamped(_ point: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(
            x: min(max(point.x, 160), max(size.width - 180, 160)),
            y: min(max(point.y, 80), max(size.height - 120, 80))
        )
    }
}

import SwiftUI

struct RuledPaperBackground: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(.systemBackground)))

            var horizontal = Path()
            stride(from: 56.0, through: size.height, by: 34.0).forEach { y in
                horizontal.move(to: CGPoint(x: 0, y: y))
                horizontal.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(horizontal, with: .color(.gray.opacity(0.18)), lineWidth: 1)

            var margin = Path()
            margin.move(to: CGPoint(x: 96, y: 0))
            margin.addLine(to: CGPoint(x: 96, y: size.height))
            context.stroke(margin, with: .color(.red.opacity(0.18)), lineWidth: 1)
        }
    }
}

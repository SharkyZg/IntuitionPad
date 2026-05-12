import SwiftUI

struct TutorStatusPill: View {
    var state: TutorState
    var isDemoMode: Bool

    var body: some View {
        Label(title, systemImage: icon)
            .font(.callout.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .foregroundStyle(foreground)
            .background(background, in: Capsule())
    }

    private var title: String {
        if isDemoMode && state != .idle {
            return "Demo \(state.rawValue.capitalized)"
        }
        return state.rawValue.capitalized
    }

    private var icon: String {
        switch state {
        case .idle:
            return "moon"
        case .listening:
            return "waveform"
        case .analyzing:
            return "function"
        case .speaking:
            return "speaker.wave.2"
        case .writing:
            return "pencil.tip"
        case .unavailable:
            return "exclamationmark.triangle"
        }
    }

    private var foreground: Color {
        state == .unavailable ? .red : .primary
    }

    private var background: Color {
        switch state {
        case .idle:
            return Color(.secondarySystemBackground)
        case .unavailable:
            return .red.opacity(0.12)
        default:
            return .blue.opacity(0.12)
        }
    }
}

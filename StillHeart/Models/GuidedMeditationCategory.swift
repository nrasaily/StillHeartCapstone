import Foundation

enum GuidedMeditationCategory: String, CaseIterable, Identifiable {

    case grounding = "Grounding & Breathing"
    case bodyAwareness = "Body Awareness"
    case compassion = "Love & Compassion"
    case movement = "Mindful Movement"
    case emotionalAwareness = "Emotional Awareness"
    case general = "General Meditation"

    var id: String {
        rawValue
    }

    var icon: String {
        switch self {
        case .grounding:
            return "wind"
        case .bodyAwareness:
            return "figure.stand"
        case .compassion:
            return "heart.fill"
        case .movement:
            return "figure.walk"
        case .emotionalAwareness:
            return "brain.head.profile"
        case .general:
            return "leaf.fill"
        }
    }
}

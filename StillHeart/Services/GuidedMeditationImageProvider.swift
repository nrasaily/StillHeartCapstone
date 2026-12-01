import Foundation

struct GuidedMeditationImageProvider {

    static func imageName(
        for meditation: GuidedMeditation
    ) -> String {

        if let imageName = meditation.imageName,
           !imageName.isEmpty {
            return imageName
        }

        switch meditation.category {

        case "Grounding & Breathing":
            return "nature_24909771.jpg"

        case "Body Awareness":
            return "mountains_183011.jpg"

        case "Love & Compassion":
            return "flowers_47733037.jpg"

        case "Mindful Movement":
            return "waterfalls_58200730.jpg"

        case "Emotional Awareness":
            return "ocean_32872832.jpg"

        case "General Meditation":
            return "meditation_52040904.jpg"

        default:
            return "nature_133487394.jpg"
        }
    }
}


import SwiftUI

@MainActor
enum FeatureRouter {

    static let availableFeatures: Set<String> = [
        "stillness",
        "healing-audio",
        "affirmation",
        "forgiveness",
        "metta",
        "manifestation",
        "mindfulness-exercises", "guided-meditation"
    ]

    @ViewBuilder
    static func destination(
        for feature: StillHeartFeature
    ) -> some View {

        switch feature.id {

        case "stillness":
            StillnessExercisesListView()

        case "healing-audio":
            StillnessAudioView()

        case "affirmation":
            AffirmationView()

        case "forgiveness":
            ForgivenessView()

        case "metta":
            MettaView()

        case "manifestation":
            ManifestationView()

        case "guided-meditation":
            HumanGuidedMeditationView()

        case "mindfulness-exercises":
            if let repository = try? LocalGuidedMeditationRepository.bundled() {
                GuidedMeditationView(repository: repository)
            } else {
                ContentUnavailableView(
                    "Catalog Unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text("Unable to load guided practices.")
                )
            }

        default:
            FeatureComingSoonView(feature: feature)
        }
    }
}

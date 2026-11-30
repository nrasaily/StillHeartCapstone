
import SwiftUI

@MainActor
enum FeatureRouter {

    static let availableFeatures: Set<String> = [
        "stillness",
        "healing-audio",
        "affirmation",
        "forgiveness",
        "metta",
        "manifestation"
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

        default:
            FeatureComingSoonView(feature: feature)
        }
    }
}

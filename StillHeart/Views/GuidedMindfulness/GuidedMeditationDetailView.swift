import SwiftUI

struct GuidedMeditationDetailView: View {

    let meditation: GuidedMeditation

    @State private var narration = GuidedNarrationViewModel(
        service: GuidedNarrationService()
    )

    var body: some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                GuidedMeditationImage(
                    imageName: GuidedMeditationImageProvider.imageName(
                        for: meditation
                    ),
                    height: 240
                )

                Text(meditation.title)
                    .font(.largeTitle.bold())

                Text(meditation.category)
                    .font(.subheadline)
                    .foregroundStyle(.teal)

                Divider()

                Text("About This Practice")
                    .font(.title2.bold())

                Text(
                    meditation.description
                    ?? "Description coming soon."
                )
                .foregroundStyle(.secondary)

                if meditation.isPublished,
                   meditation.licenseVerified,
                   meditation.playbackType == "text",
                   let instructions = meditation.description,
                   !instructions.isEmpty {

                    GuidedNarrationControls(
                        viewModel: narration,
                        text: instructions,
                        language: meditation.language == "en"
                            ? "en-US"
                            : meditation.language
                    )
                }

                if let instructor = meditation.instructor {
                    Label(instructor, systemImage: "person.fill")
                }

                Label(
                    meditation.source,
                    systemImage: "building.columns"
                )

                Label(
                    meditation.language.uppercased(),
                    systemImage: "globe"
                )

                if meditation.isPublished &&
                    meditation.licenseVerified {

                    if let url = meditation.playbackURL,
                       url.scheme == "https" {

                        Link(destination: url) {
                            Label(
                                "Begin Practice",
                                systemImage: "play.circle.fill"
                            )
                            .frame(maxWidth: .infinity)
                            .padding()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.teal)
                    }

                } else {

                    Label(
                        "Practice not yet available",
                        systemImage: "lock.fill"
                    )
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            narration.stop()
        }
    }
}

import SwiftUI

struct MindfulnessCategoryView: View {

    let title: String
    let practices: [GuidedMeditation]

    @State private var searchText = ""

    private var filteredPractices: [GuidedMeditation] {

        guard !searchText.isEmpty else {
            return practices
        }

        return practices.filter {
            $0.title.localizedCaseInsensitiveContains(
                searchText
            )
        }
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 16) {

                Text(title)
                    .font(.largeTitle.bold())

                Text("Choose a mindfulness exercise.")
                    .foregroundStyle(.secondary)

                if filteredPractices.isEmpty {

                    ContentUnavailableView(
                        "No Practices",
                        systemImage: "leaf",
                        description: Text(
                            "No matching exercises available."
                        )
                    )
                }

                ForEach(filteredPractices) { practice in

                    NavigationLink {

                        GuidedMeditationDetailView(
                            meditation: practice
                        )

                    } label: {

                        HStack(spacing: 14) {

                            GuidedMeditationImage(
                                imageName:
                                    GuidedMeditationImageProvider
                                        .imageName(for: practice),
                                height: 85
                            )
                            .frame(width: 95)

                            VStack(
                                alignment: .leading,
                                spacing: 6
                            ) {

                                Text(practice.title)
                                    .font(.headline)

                                Text("Mindfulness Exercise")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(
                            .thinMaterial,
                            in: RoundedRectangle(
                                cornerRadius: 18
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .searchable(text: $searchText)
        .navigationBarTitleDisplayMode(.inline)
    }
}

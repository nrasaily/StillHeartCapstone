import SwiftUI

struct GuidedMeditationView: View {

    @State private var viewModel: GuidedMeditationViewModel

    init(repository: any GuidedMeditationRepositoryProtocol) {
        _viewModel = State(
            initialValue: GuidedMeditationViewModel(
                repository: repository
            )
        )
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                Text("Mindfulness Exercises")
                    .font(.largeTitle.bold())

                Text("Choose a category and explore practices for everyday awareness.")
                    .foregroundStyle(.secondary)

                if viewModel.isLoading {
                    ProgressView()
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                }

                LazyVGrid(
                    columns: [
                        GridItem(.adaptive(minimum: 145))
                    ],
                    spacing: 16
                ) {

                    ForEach(
                        GuidedMeditationCategory.allCases,
                        id: \.rawValue
                    ) { category in

                        let practices = viewModel.meditations.filter {
                            $0.category == category.rawValue &&
                            $0.isPublished &&
                            $0.licenseVerified
                        }

                        NavigationLink {

                            MindfulnessCategoryView(
                                title: category.rawValue,
                                practices: practices
                            )

                        } label: {

                            VStack(spacing: 14) {

                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 30))
                                    .foregroundStyle(.teal)

                                Text(category.rawValue)
                                    .font(.headline)
                                    .multilineTextAlignment(.center)

                                Text(
                                    practices.count == 1
                                    ? "1 practice"
                                    : "\(practices.count) practices"
                                )
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 140)
                            .background(
                                .thinMaterial,
                                in: RoundedRectangle(
                                    cornerRadius: 20
                                )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadMeditations()
        }
    }
}

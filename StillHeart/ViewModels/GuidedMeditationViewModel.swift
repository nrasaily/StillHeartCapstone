import Foundation
import Observation

@MainActor
@Observable
final class GuidedMeditationViewModel {

    private let repository: any GuidedMeditationRepositoryProtocol

    private(set) var meditations: [GuidedMeditation] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    var searchText = ""
    var selectedCategory = "All"

    init(repository: any GuidedMeditationRepositoryProtocol) {
        self.repository = repository
    }

    var categories: [String] {
        ["All"] + Set(meditations.map(\.category)).sorted()
    }

    var filteredMeditations: [GuidedMeditation] {

        meditations.filter { meditation in

            let matchesCategory =
                selectedCategory == "All"
                || meditation.category == selectedCategory

            let matchesSearch =
                searchText.isEmpty
                || meditation.title.localizedCaseInsensitiveContains(
                    searchText
                )

            return matchesCategory && matchesSearch
        }
    }

    func loadMeditations() async {

        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            meditations = try await repository.fetchMeditations()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

import Foundation

struct LocalGuidedMeditationRepository:
    GuidedMeditationRepositoryProtocol {

    private let fileURL: URL

    static func bundled() throws -> LocalGuidedMeditationRepository {
        guard let url = Bundle.main.url(
            forResource: "guided_meditations",
            withExtension: "json"
        ) else {
            throw CatalogError.resourceNotFound
        }

        return LocalGuidedMeditationRepository(
            fileURL: url
        )
    }

    enum CatalogError: LocalizedError {
        case resourceNotFound

        var errorDescription: String? {
            "Guided meditation catalog could not be found."
        }
    }


    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    func fetchMeditations() async throws -> [GuidedMeditation] {

        let data = try Data(contentsOf: fileURL)

        let meditations = try JSONDecoder().decode(
            [GuidedMeditation].self,
            from: data
        )

        return meditations
    }

    func fetchMeditations(
        category: String
    ) async throws -> [GuidedMeditation] {

        let meditations = try await fetchMeditations()

        return meditations.filter {
            $0.category == category
        }
    }

    func searchMeditations(
        query: String
    ) async throws -> [GuidedMeditation] {

        let meditations = try await fetchMeditations()

        let keyword = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !keyword.isEmpty else {
            return meditations
        }

        return meditations.filter {
            $0.title.localizedCaseInsensitiveContains(keyword)
            || $0.category.localizedCaseInsensitiveContains(keyword)
        }
    }

    func fetchMeditation(
        id: String
    ) async throws -> GuidedMeditation? {

        let meditations = try await fetchMeditations()

        return meditations.first {
            $0.id == id
        }
    }
}

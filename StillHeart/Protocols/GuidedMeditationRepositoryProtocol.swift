import Foundation

protocol GuidedMeditationRepositoryProtocol: Sendable {

    func fetchMeditations() async throws -> [GuidedMeditation]

    func fetchMeditations(
        category: String
    ) async throws -> [GuidedMeditation]

    func searchMeditations(
        query: String
    ) async throws -> [GuidedMeditation]

    func fetchMeditation(
        id: String
    ) async throws -> GuidedMeditation?
}

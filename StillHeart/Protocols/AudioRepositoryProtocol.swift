import Foundation

protocol AudioRepositoryProtocol {

    func fetchTracks() async throws -> [AudioTrack]

    func fetchTrack(id: String) async throws -> AudioTrack?

    func fetchTracks(
        category: AudioCategory
    ) async throws -> [AudioTrack]

    func searchTracks(
        query: String
    ) async throws -> [AudioTrack]
}

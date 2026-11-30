import Foundation

struct LocalAudioRepository: AudioRepositoryProtocol {

    private static let originalTracks: [AudioTrack] = [

        AudioTrack(
            id: "rain-001",
            title: "Gentle Rain",
            category: AudioCategory.rain.rawValue,
            duration: 0,
            audioURL: "rain_sound.wav",
            imageURL: nil,
            isPremium: false,
            shouldLoop: true,
            artist: "Mixkit",
            license: "Pending verification"
        ),

        AudioTrack(
            id: "nature-001",
            title: "Forest Birds",
            category: AudioCategory.nature.rawValue,
            duration: 0,
            audioURL: "forest_birds.wav",
            imageURL: nil,
            isPremium: false,
            shouldLoop: true,
            artist: "Mixkit",
            license: "Pending verification"
        ),

        AudioTrack(
            id: "ambient-001",
            title: "Silent Descent",
            category: AudioCategory.ambient.rawValue,
            duration: 0,
            audioURL: "silent_descent.mp3",
            imageURL: nil,
            isPremium: false,
            shouldLoop: true,
            artist: "Mixkit",
            license: "Pending verification"
        ),

        AudioTrack(
            id: "bell-001",
            title: "Meditation Bell",
            category: AudioCategory.bell.rawValue,
            duration: 0,
            audioURL: "meditation_bell.wav",
            imageURL: nil,
            isPremium: false,
            shouldLoop: true,
            artist: "Mixkit",
            license: "Pending verification"
        )
    ]


    private let tracks: [AudioTrack]

    init() {
        tracks = Self.originalTracks + Self.loadCatalog()
    }

    private static func loadCatalog() -> [AudioTrack] {

        let url = Bundle.main.url(
            forResource: "AudioCatalog",
            withExtension: "json"
        ) ?? Bundle.main.url(
            forResource: "AudioCatalog",
            withExtension: "json",
            subdirectory: "Resources/Audio"
        )

        guard let url else {
            print("AudioCatalog.json not found.")
            return []
        }

        do {
            let data = try Data(contentsOf: url)

            let tracks = try JSONDecoder().decode(
                [AudioTrack].self,
                from: data
            )

            print("Loaded catalog tracks: \(tracks.count)")

            return tracks

        } catch {
            print("Catalog loading failed: \(error)")
            return []
        }
    }

    func fetchTracks() async throws -> [AudioTrack] {
        tracks
    }

    func fetchTrack(id: String) async throws -> AudioTrack? {
        tracks.first { $0.id == id }
    }

    func fetchTracks(
        category: AudioCategory
    ) async throws -> [AudioTrack] {

        tracks.filter {
            $0.category == category.rawValue
        }
    }

    func searchTracks(
        query: String
    ) async throws -> [AudioTrack] {

        let keyword = query.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !keyword.isEmpty else {
            return tracks
        }

        return tracks.filter {
            $0.title.localizedCaseInsensitiveContains(keyword)
            ||
            $0.category.localizedCaseInsensitiveContains(keyword)
        }
    }
}

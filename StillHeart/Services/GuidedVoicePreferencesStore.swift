import Foundation
import Observation

@MainActor
@Observable
final class GuidedVoicePreferencesStore {

    static let shared = GuidedVoicePreferencesStore()

    private let storageKey = "stillheart.guided.voice.preferences"

    var preferences: GuidedVoicePreferences {
        didSet {
            save()
        }
    }

    private init() {
        if let data = UserDefaults.standard.data(
            forKey: storageKey
        ),
        let saved = try? JSONDecoder().decode(
            GuidedVoicePreferences.self,
            from: data
        ) {
            preferences = saved
        } else {
            preferences = .defaults
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(
                data,
                forKey: storageKey
            )
        }
    }

    func reset() {
        preferences = .defaults
    }
}

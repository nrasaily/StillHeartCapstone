import Foundation

enum GuidedVoiceGender: String, Codable, CaseIterable,
    Identifiable, Sendable {

    case system
    case female
    case male

    var id: String {
        rawValue
    }

    var title: String {
        rawValue.capitalized
    }
}

struct GuidedVoicePreferences: Codable, Equatable, Sendable {

    var gender: GuidedVoiceGender = .system
    var voiceIdentifier: String? = nil

    var speakingRate: Float = 0.38
    var pitch: Float = 1.0
    var volume: Float = 1.0

    var automaticLanguageDetection: Bool = true
    var preferredLanguage: String = "en-US"

    var sentencePause: Double = 2.0

    var backgroundMusicEnabled: Bool = false
    var backgroundMusicVolume: Float = 0.15
    var backgroundTrackID: String? = nil

    static let defaults = GuidedVoicePreferences()
}

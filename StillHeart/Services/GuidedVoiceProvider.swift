import Foundation
import AVFoundation

@MainActor
struct GuidedVoiceProvider {

    func availableVoices(
        language: String
    ) -> [AVSpeechSynthesisVoice] {

        let baseLanguage = language
            .split(separator: "-")
            .first?
            .lowercased() ?? language.lowercased()

        return AVSpeechSynthesisVoice.speechVoices()
            .filter {
                $0.language.lowercased() == baseLanguage ||
                $0.language.lowercased()
                    .hasPrefix(baseLanguage + "-")
            }
            .sorted { $0.name < $1.name }
    }

    func selectVoice(
        language: String,
        preferences: GuidedVoicePreferences
    ) -> AVSpeechSynthesisVoice? {

        let voices = availableVoices(language: language)

        if let identifier = preferences.voiceIdentifier,
           let voice = voices.first(where: {
               $0.identifier == identifier
           }) {
            return voice
        }

        switch preferences.gender {

        case .female:
            if let voice = voices.first(where: {
                $0.gender == .female
            }) {
                return voice
            }

        case .male:
            if let voice = voices.first(where: {
                $0.gender == .male
            }) {
                return voice
            }

        case .system:
            break
        }

        return AVSpeechSynthesisVoice(language: language)
            ?? voices.first
    }
}

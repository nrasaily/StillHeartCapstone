import Foundation
import AVFoundation

@MainActor
struct GuidedUtteranceFactory {

    private let voiceProvider = GuidedVoiceProvider()

    func makeUtterance(
        text: String,
        language: String,
        preferences: GuidedVoicePreferences
    ) -> AVSpeechUtterance {

        let utterance = AVSpeechUtterance(string: text)

        utterance.voice = voiceProvider.selectVoice(
            language: language,
            preferences: preferences
        )

        utterance.rate = min(
            max(
                preferences.speakingRate,
                AVSpeechUtteranceMinimumSpeechRate
            ),
            AVSpeechUtteranceMaximumSpeechRate
        )

        utterance.pitchMultiplier = min(
            max(preferences.pitch, 0.5),
            2.0
        )

        utterance.volume = min(
            max(preferences.volume, 0.0),
            1.0
        )

        return utterance
    }
}

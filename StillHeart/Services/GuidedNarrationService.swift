import Foundation
import AVFoundation

@MainActor
final class GuidedNarrationService: NSObject,
    AVSpeechSynthesizerDelegate {

    var onCompletion: (() -> Void)?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        let completedID = ObjectIdentifier(utterance)

        Task { @MainActor [weak self] in
            guard let self,
                  self.finalUtteranceID == completedID else {
                return
            }

            self.finalUtteranceID = nil
            self.backgroundMusic.stop()
            self.onCompletion?()
        }
    }


    private let synthesizer = AVSpeechSynthesizer()
    private let backgroundMusic = GuidedBackgroundMusicService()
    private var finalUtteranceID: ObjectIdentifier?

    private let utteranceFactory = GuidedUtteranceFactory()
    private let languageDetector = GuidedLanguageDetector()
    private let sentenceSplitter = GuidedSentenceSplitter()


    var isSpeaking: Bool {
        synthesizer.isSpeaking
    }

    var isPaused: Bool {
        synthesizer.isPaused
    }

    func speak(
        text: String,
        language: String = "en-US"
    ) {
        guard !text.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {
            return
        }

        stop()

        let preferences = GuidedVoicePreferencesStore
            .shared.preferences

        let resolvedLanguage = preferences.automaticLanguageDetection
            ? languageDetector.detect(
                text: text,
                fallback: language
            )
            : preferences.preferredLanguage

        let sentences = sentenceSplitter.sentences(from: text)

        if preferences.backgroundMusicEnabled {
            backgroundMusic.play(
                volume: preferences.backgroundMusicVolume
            )
        }

        for (index, sentence) in sentences.enumerated() {

            let utterance = utteranceFactory.makeUtterance(
                text: sentence,
                language: resolvedLanguage,
                preferences: preferences
            )

            utterance.preUtteranceDelay = index == 0 ? 1.0 : 0

            utterance.postUtteranceDelay =
                index < sentences.count - 1
                ? max(0, min(preferences.sentencePause, 5))
                : 0

            if index == sentences.count - 1 {
                finalUtteranceID = ObjectIdentifier(utterance)
            }

            synthesizer.speak(utterance)
        }
    }

    func pause() {
        synthesizer.pauseSpeaking(at: .immediate)
        backgroundMusic.pause()
    }

    func resume() {
        synthesizer.continueSpeaking()
        backgroundMusic.resume()
    }

    func stop() {
        finalUtteranceID = nil
        synthesizer.stopSpeaking(at: .immediate)
        backgroundMusic.stop()
    }
}

import Foundation
import Observation

@MainActor
@Observable
final class GuidedNarrationViewModel {

    enum PlaybackState {
        case idle
        case playing
        case paused
    }

    private let service: GuidedNarrationService

    private(set) var state: PlaybackState = .idle

    init(service: GuidedNarrationService) {
        self.service = service

        service.onCompletion = { [weak self] in
            self?.state = .idle
        }
    }

    func play(text: String, language: String = "en-US") {

        guard !text.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {
            return
        }

        service.speak(
            text: text,
            language: language
        )

        state = .playing
    }

    func pause() {
        guard state == .playing else { return }

        service.pause()
        state = .paused
    }

    func resume() {
        guard state == .paused else { return }

        service.resume()
        state = .playing
    }

    func stop() {
        service.stop()
        state = .idle
    }
}

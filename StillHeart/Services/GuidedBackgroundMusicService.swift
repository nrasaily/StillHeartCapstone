import Foundation
import AVFoundation

@MainActor
final class GuidedBackgroundMusicService {

    private var player: AVAudioPlayer?

    func play(volume: Float) {

        stop()

        guard let url = Bundle.main.url(
            forResource: "rain_sound",
            withExtension: "wav"
        ) ?? Bundle.main.url(
            forResource: "rain_sound",
            withExtension: "wav",
            subdirectory: "Resources/Audio"
        ) else {
            print("WARNING: Background audio unavailable.")
            return
        }

        do {
            let newPlayer = try AVAudioPlayer(
                contentsOf: url
            )

            newPlayer.numberOfLoops = -1
            newPlayer.volume = min(max(volume, 0), 1)
            newPlayer.prepareToPlay()

            player = newPlayer

            if newPlayer.play() {
                print("SUCCESS: Background audio started.")
            } else {
                print("FAILED: Background audio playback.")
            }

        } catch {
            print("FAILED: \(error.localizedDescription)")
        }
    }

    func pause() {
        player?.pause()
    }

    func resume() {
        player?.play()
    }

    func stop() {
        player?.stop()
        player = nil
    }
}

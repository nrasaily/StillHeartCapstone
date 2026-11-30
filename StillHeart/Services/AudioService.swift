import Foundation
import AVFoundation

enum AudioServiceError: LocalizedError {

    case fileNotFound(String)
    case playbackFailed
    case noActiveTrack

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let file):
            return "Audio file not found: \(file)"

        case .playbackFailed:
            return "Unable to play audio."

        case .noActiveTrack:
            return "No active audio track."
        }
    }
}

@MainActor
final class AudioService: AudioServiceProtocol {

    private var player: AVAudioPlayer?
    private var volume: Float = 0.7

    private(set) var currentTrack: AudioTrack?

    var isPlaying: Bool {
        player?.isPlaying ?? false
    }

    var currentTime: TimeInterval {
        player?.currentTime ?? 0
    }

    var duration: TimeInterval {
        player?.duration ?? 0
    }

    func play(track: AudioTrack) async throws {

        let path = track.audioURL
        let fileName = (path as NSString).lastPathComponent

        let url = Bundle.main.resourceURL
            .map { $0.appendingPathComponent("Resources/Audio")
                     .appendingPathComponent(path) }
            .flatMap {
                FileManager.default.fileExists(atPath: $0.path)
                    ? $0 : nil
            }
            ?? Bundle.main.url(
                forResource: path,
                withExtension: nil,
                subdirectory: "Audio"
            )
            ?? Bundle.main.url(
                forResource: path,
                withExtension: nil
            )
            ?? Bundle.main.url(
                forResource: fileName,
                withExtension: nil
            )

        guard let url else {
            throw AudioServiceError.fileNotFound(
                track.audioURL
            )
        }

        stop()

        #if os(iOS)
        let session = AVAudioSession.sharedInstance()

        try session.setCategory(
            .playback,
            mode: .default
        )

        try session.setActive(true)
        #endif

        let newPlayer = try AVAudioPlayer(
            contentsOf: url
        )

        newPlayer.numberOfLoops = track.shouldLoop ? -1 : 0
        newPlayer.volume = volume
        newPlayer.prepareToPlay()

        guard newPlayer.play() else {
            throw AudioServiceError.playbackFailed
        }

        player = newPlayer
        currentTrack = track
    }

    func pause() {
        player?.pause()
    }

    func resume() throws {

        guard let player else {
            throw AudioServiceError.noActiveTrack
        }

        #if os(iOS)
        try AVAudioSession.sharedInstance().setActive(true)
        #endif

        guard player.play() else {
            throw AudioServiceError.playbackFailed
        }
    }

    func stop() {
        player?.stop()
        player = nil
        currentTrack = nil
    }

    func seek(to time: TimeInterval) {

        guard let player else {
            return
        }

        player.currentTime = max(
            0,
            min(time, player.duration)
        )
    }

    func fadeOut(duration: TimeInterval) {

        guard let player, player.isPlaying else {
            return
        }

        player.setVolume(
            0,
            fadeDuration: max(0, duration)
        )
    }

    func restoreVolume() {

        player?.setVolume(
            volume,
            fadeDuration: 0
        )
    }

    func setVolume(_ volume: Float) {

        self.volume = max(0, min(volume, 1))
        player?.volume = self.volume
    }
}

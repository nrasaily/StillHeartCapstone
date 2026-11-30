import Foundation

@MainActor
protocol AudioServiceProtocol: AnyObject {

    var isPlaying: Bool { get }

    var currentTrack: AudioTrack? { get }

    var currentTime: TimeInterval { get }

    var duration: TimeInterval { get }

    func play(track: AudioTrack) async throws

    func pause()

    func resume() throws

    func stop()

    func seek(to time: TimeInterval)

    func setVolume(_ volume: Float)

    func fadeOut(duration: TimeInterval)

    func restoreVolume()
}

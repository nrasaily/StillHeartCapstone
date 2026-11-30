import Foundation
import MediaPlayer

@MainActor
final class NowPlayingService {

    private let center = MPNowPlayingInfoCenter.default()

    func update(
        track: AudioTrack,
        isPlaying: Bool
    ) {

        var information: [String: Any] = [:]

        information[MPMediaItemPropertyTitle] = track.title

        information[MPMediaItemPropertyArtist] = track.artist

        information[MPMediaItemPropertyAlbumTitle] = "StillHeart"

        information[MPNowPlayingInfoPropertyPlaybackRate] =
            isPlaying ? 1.0 : 0.0

        center.nowPlayingInfo = information
    }

    func clear() {
        center.nowPlayingInfo = nil
    }
}

//
//  SoundPlayer.swift
//  StillHeart
//
//  Created by Nar Rasaily on 4/29/26.
//
import AVFoundation

class SoundPlayer {
    static var player: AVAudioPlayer?

    static func playSound(fileName: String, fileExtension: String = "mp3") {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: fileExtension) else {
            print("Sound file not found")
            return
        }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1
            player?.play()
        } catch {
            print("Could not play sound: \(error)")
        }
    }

    static func stopSound() {
        player?.stop()
    }
}

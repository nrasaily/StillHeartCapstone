import Foundation

struct AudioTrack: Codable, Identifiable {

    let id: String
    let title: String
    let category: String
    let duration: Double
    let audioURL: String
    let imageURL: String?
    let isPremium: Bool
    let shouldLoop: Bool
    let artist: String
    let license: String
}

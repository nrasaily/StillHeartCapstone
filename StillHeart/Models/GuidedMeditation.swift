import Foundation

struct GuidedMeditation: Codable, Identifiable, Hashable, Sendable {

    let id: String
    let title: String
    let originalTitle: String
    let category: String
    let url: String
    let source: String
    let language: String
    let playbackType: String

    let isPremium: Bool
    let isPublished: Bool
    let licenseVerified: Bool
    let licenseStatus: String

    var duration: Int? = nil
    var description: String? = nil
    var imageName: String? = nil
    var instructor: String? = nil

    var playbackURL: URL? {
        URL(string: url)
    }
}

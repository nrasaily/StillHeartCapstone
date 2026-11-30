//
//  CustomStillnessExercise.swift
//  StillHeart
//
//  SwiftData model for user-created stillness exercises with attachments.
//

import Foundation
import SwiftData

@Model
final class CustomStillnessExercise {
    var id: UUID
    var userId: String
    var title: String
    var instruction: String
    var createdAt: Date

    // Attachments (stored as file URLs in Documents directory)
    var imageURLs: [URL]
    var videoURLs: [URL]
    var audioURLs: [URL]

    // Optional embedded YouTube video ID
    var youtubeVideoID: String?

    init(
        userId: String,
        title: String,
        instruction: String,
        createdAt: Date = Date(),
        imageURLs: [URL] = [],
        videoURLs: [URL] = [],
        audioURLs: [URL] = [],
        youtubeVideoID: String? = nil
    ) {
        self.id = UUID()
        self.userId = userId
        self.title = title
        self.instruction = instruction
        self.createdAt = createdAt
        self.imageURLs = imageURLs
        self.videoURLs = videoURLs
        self.audioURLs = audioURLs
        self.youtubeVideoID = youtubeVideoID
    }
}

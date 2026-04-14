//
//  MoodEntry.swift
//  StillHeart
//
//  SwiftData model for mood tracking.
//

import Foundation
import SwiftData

@Model
final class MoodEntry {
    var id: UUID
    var userId: String
    var date: Date
    var rating: Int   // 1...5
    var note: String?

    init(userId: String, date: Date = Date(), rating: Int, note: String? = nil) {
        self.id = UUID()
        self.userId = userId
        self.date = date
        self.rating = rating
        self.note = note
    }
}
